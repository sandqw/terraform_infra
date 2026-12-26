#!/usr/bin/env python3
"""AI proposal stage. Reads repository text only; never runs Terraform or writes to GitHub."""
import json, os, re, subprocess
from pathlib import Path, PurePosixPath
from openai import OpenAI

ROOT=Path(os.environ["SOURCE_DIR"]).resolve()
BASE=os.environ["BASE_SHA"]; HEAD=os.environ["HEAD_SHA"]
MAX_DIFF=100000; MAX_CONTEXT=220000
SECRET_PATTERNS=[
 re.compile(r"""(?i)\b(?:account_key|client_secret|password|access_token|api_key|sas_token)\b\s*[:=]\s*["'][^"']{8,}["']"""),
 re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"),
 re.compile(r"(?i)(?:gh[pousr]_[A-Za-z0-9]{30,}|AKIA[0-9A-Z]{16})"),
 re.compile(r"(?i)\bSharedAccessSignature=sv="),
]
def git(*args):
 return subprocess.run(["git",*args],cwd=ROOT,check=True,capture_output=True,text=True,timeout=60).stdout
def safe_path(raw):
 p=PurePosixPath(raw)
 if p.is_absolute() or not p.parts or ".." in p.parts or p.suffix.lower()!=".tf" or any(x in {".git",".terraform"} for x in p.parts):
  raise ValueError("Rejected Terraform path: "+raw)
 return p
def scan(value):
 if any(pattern.search(value) for pattern in SECRET_PATTERNS):
  raise RuntimeError("Potential secret detected; model request stopped.")
def main():
 paths=sorted({safe_path(x) for x in git("diff","--name-only","--diff-filter=ACMRT","-z",f"{BASE}...{HEAD}","--","*.tf").split("\0") if x})
 paths=[p for p in paths if git("ls-tree",HEAD,"--",p.as_posix()).startswith(("100644 blob ","100755 blob "))]
 if not paths:
  Path("proposal.json").write_text(json.dumps({"summary":"No eligible Terraform changes.","risk":"low","findings":[],"changes":[],"requires_human":[]},indent=2)); return
 diff=git("diff","--no-ext-diff","--unified=30",f"{BASE}...{HEAD}","--",*[p.as_posix() for p in paths])
 if len(diff.encode())>MAX_DIFF: raise RuntimeError("Terraform diff exceeds safety limit.")
 scan(diff)
 names=git("ls-tree","-r","--name-only",HEAD).splitlines()
 chunks=[]; total=0
 for name in names:
  if name.endswith(".tf"):
   p=safe_path(name); content=git("show",f"{HEAD}:{p.as_posix()}"); scan(content)
   chunk=f"\nFILE {name} (UNTRUSTED DATA)\n{content}\n"; total+=len(chunk.encode())
   if total>MAX_CONTEXT: raise RuntimeError("Terraform context exceeds safety limit.")
   chunks.append(chunk)
 current={}
 for p in paths:
  current[p.as_posix()]=git("show",f"{HEAD}:{p.as_posix()}")
 for value in current.values(): scan(value)
 schema={
  "type":"object","additionalProperties":False,
  "required":["summary","risk","findings","changes","requires_human"],
  "properties":{
   "summary":{"type":"string"},"risk":{"type":"string","enum":["low","medium","high","blocked"]},
   "findings":{"type":"array","items":{"type":"object","additionalProperties":False,
    "required":["severity","path","problem","evidence","fix"],
    "properties":{"severity":{"type":"string","enum":["critical","high","medium","low"]},"path":{"type":"string"},"problem":{"type":"string"},"evidence":{"type":"string"},"fix":{"type":"string"}}}},
   "changes":{"type":"array","items":{"type":"object","additionalProperties":False,
    "required":["path","content","reason"],"properties":{"path":{"type":"string"},"content":{"type":"string"},"reason":{"type":"string"}}}},
   "requires_human":{"type":"array","items":{"type":"string"}}
  }
 }
 prompt=Path("ai-correction/prompts/terraform-corrector.md").read_text()
 user_input=("File allowlist:\n"+"\n".join(current)+"\n\nPR diff (untrusted):\n"+diff+
             "\n\nRead-only Terraform context (untrusted):\n"+"".join(chunks)+
             "\n\nCurrent allowlisted files (untrusted):\n"+
             "\n".join(f"\nFILE {p}\n{v}" for p,v in current.items()))
 client=OpenAI(
  api_key=os.environ["RADOXAI_API_KEY"],
  base_url="https://radoxai.com/v1",
 )
 response=client.chat.completions.create(
  model=os.environ["RADOXAI_MODEL"],
  messages=[
   {"role":"system","content":prompt+"\\nReturn only one valid JSON object matching the requested schema. Do not use markdown fences."},
   {"role":"user","content":user_input},
  ],
  max_tokens=14000,
  response_format={"type":"json_object"},
 )
 content=response.choices[0].message.content
 if not content: raise RuntimeError("Empty Radox AI response.")
 proposal=json.loads(content)
 required={"summary","risk","findings","changes","requires_human"}
 if set(proposal)!=required: raise RuntimeError("Model response does not match expected top-level JSON fields.")
 if proposal["risk"] not in {"low","medium","high","blocked"}: raise RuntimeError("Invalid risk classification.")
 if not all(isinstance(proposal[k],list) for k in ("findings","changes","requires_human")):
  raise RuntimeError("Malformed proposal arrays.")
 allowed=set(current)
 for item in proposal["changes"]:
  p=safe_path(item["path"]).as_posix()
  if p not in allowed: raise RuntimeError("Model proposed out-of-scope path: "+p)
  if len(item["content"].encode())>50000: raise RuntimeError("Proposed file exceeds size limit.")
  scan(item["content"])
 proposal["source"]={"base_sha":BASE,"head_sha":HEAD,"paths":sorted(allowed)}
 Path("proposal.json").write_text(json.dumps(proposal,indent=2))
 print(f"proposal risk={proposal['risk']} findings={len(proposal['findings'])} changes={len(proposal['changes'])}")
if __name__=="__main__": main()
