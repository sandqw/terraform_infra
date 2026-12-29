# Azure Enterprise Private AKS Platform

Region: Central India

VNet: vnet-aks-prod
VNet CIDR: 10.42.0.0/16

Resource Group: rg-aks-prod-centralindia

Architecture:
- Private AKS
- Azure CNI
- Private ACR
- Private Key Vault
- Private Storage
- 
  Private DNS
  
  Linux management VM
  
- Terraform IaC
- Azure DevOps OIDC (planned)

IMPORTANT:
The modules are initial scaffolding and require architecture-specific
validation and integration before deployment.

Do not apply unreviewed modules.
