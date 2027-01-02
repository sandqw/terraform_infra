    echo "PRESERVED: $LEGACY (keep until both stack-specific destroy workflows exist)"
  fi
fi

# Add a small index documenting the supported flat workflow layout.
mkdir -p docs
cat > docs/WORKFLOW-CATALOG.md <<'CATALOG'
# Terraform workflow catalog

GitHub Actions discovers workflow YAML files directly inside `.github/workflows/`.
Subfolders under `.github/workflows/` are not supported for workflow discovery.

## Networking

- `.github/workflows/networking-deploy.yml`
- `.github/workflows/networking-destroy.yml` (create/maintain this as the networking-only destroy workflow)

## Platform Services

- `.github/workflows/platform-services-deploy.yml`
- `.github/workflows/platform-services-destroy.yml`

## Planned stacks

- `aks-deploy.yml` / `aks-destroy.yml`
- `management-vm-deploy.yml` / `management-vm-destroy.yml`

Keep each workflow's path filters scoped to its Terraform root, modules it uses, and its own workflow file. If a shared module is used by multiple roots, include that shared module path in each dependent workflow.
CATALOG

echo
echo "Workflow rename/archive complete. No YAML contents were modified."
echo "Review the resulting file list and create networking-destroy.yml separately."
echo
git status --short

