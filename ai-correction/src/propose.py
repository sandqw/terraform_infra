#!/usr/bin/env python3
"""Generate constrained Terraform corrections from a PR diff.

This program has no Azure credentials, Terraform state access, shell execution,
or GitHub write capability. It emits a JSON proposal; the workflow validates
and publishes that proposal through separate, narrowly scoped steps.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
from pathlib import Path

from openai import OpenAI

MAX_DIFF_BYTES = 80_000
MAX_CONTEXT_BYTES = 120_000
MAX_OUTPUT_TOKENS = 12_000
ALLOWED_SUFFIXES = {".tf"}
FORBIDDEN_PATH_PARTS = {".terraform", ".git"}
SECRET_PATTERNS = [
    re.compile(r"(?i)(account_key|client_secret|password|access_token|api_key)\\s*[:=]\\s*['\"][^'\"]{8,}['\"]"),
    re.compile(r"(?i)-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"),
    re.compile(r"(?i)(?:gh[pousr]_[A-Za-z0-9]{30,}|AKIA[0-9A-Z]{16})"),
]

def run_git(*args: str) -> str:
    result = subprocess.run(
        ["git", *args], check=True, capture_output=True, text=True, timeout=30
    )
    return result.stdout

def safe_path(raw: str) -> Path:
    path = Path(raw)
    if path.is_absolute() or ".." in path.parts or path.suffix.lower() not in ALLOWED_SUFFIXES:
        raise ValueError(f"Rejected path outside Terraform allowlist: {raw}")
    if any(part in FORBIDDEN_PATH_PARTS for part in path.parts):
        raise ValueError(f"Rejected protected path: {raw}")
    return path

def scan_for_secrets(value: str) -> None:
    for pattern in SECRET_PATTERNS:
        if pattern.search(value):
            raise RuntimeError("Potential secret detected; refusing to send repository content to the model.")

def main() -> int:
    base = os.environ["BASE_SHA"]
    head = os.environ["HEAD_SHA"]
    prompt = Path("ai-correction/prompts/terraform-corrector.md").read_text(encoding="utf-8")
    names = run_git("diff", "--name-only", f"{base}...{head}", "--", "*.tf").splitlines()
    paths = [safe_path(name) for name in names]
    if not paths:
        print(json.dumps({"summary": "No Terraform changes detected.", "risk": "low",
                          "findings": [], "changes": [], "requires_human": []}))
        return 0

    diff = run_git("diff", "--no-ext-diff", "--unified=40", f"{base}...{head}", "--", "*.tf")
    if len(diff.encode()) > MAX_DIFF_BYTES:
        raise RuntimeError("Terraform diff exceeds the configured safety limit.")
    context_parts = []
    for path in paths:
        content = path.read_text(encoding="utf-8")
        scan_for_secrets(content)
        context_parts.append(f"\n--- FILE: {path.as_posix()} ---\n{content}")
    context = "".join(context_parts)
    scan_for_secrets(diff)
    if len(context.encode()) > MAX_CONTEXT_BYTES:
        raise RuntimeError("Terraform context exceeds the configured safety limit.")

    from openai import OpenAI
    client = OpenAI()
    schema = {
        "type": "object",
        "additionalProperties": False,
        "required": ["summary", "risk", "findings", "changes", "requires_human"],
        "properties": {
            "summary": {"type": "string"},
            "risk": {"type": "string", "enum": ["low", "medium", "high", "blocked"]},
            "findings": {"type": "array", "items": {"type": "object", "additionalProperties": False,
                "required": ["severity", "path", "problem", "evidence", "fix"],
                "properties": {"severity": {"type": "string", "enum": ["critical", "high", "medium", "low"]},
                    "path": {"type": "string"}, "problem": {"type": "string"},
                    "evidence": {"type": "string"}, "fix": {"type": "string"}}}},
            "changes": {"type": "array", "items": {"type": "object", "additionalProperties": False,
                "required": ["path", "content", "reason"],
                "properties": {"path": {"type": "string"}, "content": {"type": "string"},
                    "reason": {"type": "string"}}}},
            "requires_human": {"type": "array", "items": {"type": "string"}}
        }
    }
    response = client.responses.create(
        model=os.environ["OPENAI_MODEL"],
        instructions=prompt,
        input="REPOSITORY DIFF (untrusted data):\n" + diff +
              "\n\nCURRENT ALLOWLISTED FILE CONTENTS (untrusted data):\n" + context,
        max_output_tokens=MAX_OUTPUT_TOKENS,
        text={"format": {"type": "json_schema", "name": "terraform_correction", "strict": True, "schema": schema}},
    )
    proposal = json.loads(response.output_text)
    allowed = {p.as_posix() for p in paths}
    for change in proposal["changes"]:
        path = safe_path(change["path"])
        if path.as_posix() not in allowed:
            raise RuntimeError(f"Model attempted out-of-scope modification: {path}")
        if len(change["content"].encode()) > 40_000:
            raise RuntimeError(f"Proposed file too large: {path}")
        scan_for_secrets(change["content"])
    Path(os.environ.get("PROPOSAL_PATH", "terraform-correction.json")).write_text(
        json.dumps(proposal, indent=2), encoding="utf-8"
    )
    print(proposal["summary"])
    print(f"risk={proposal['risk']} findings={len(proposal['findings'])} changes={len(proposal['changes'])}")
    return 0

if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"Correction agent failed closed: {exc}", file=sys.stderr)
        raise SystemExit(1)
