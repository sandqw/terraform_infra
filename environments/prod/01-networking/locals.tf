locals {
  common_tags = {
    environment = "prod"
    project     = "private-aks-platform"
    managed_by  = "terraform"
    workload    = "aks"
  }

  subnets = {
    aks_nodes = {
      name             = "snet-aks-nodes"
      address_prefixes = ["10.42.2.0/23"]
    }

    private_endpoints = {
      name             = "snet-private-endpoints"
      address_prefixes = ["10.42.5.0/24"]
    }

    management = {
      name             = "snet-management"
      address_prefixes = ["10.42.6.0/24"]
    }

    aks_pods = {
      name             = "snet-aks-pods"
      address_prefixes = ["10.42.128.0/17"]
    }
  }
}

locals {
  network_security_groups = {
    aks_nodes = {
      name       = "nsg-aks-nodes"
      subnet_key = "aks_nodes"
    }

    management = {
      name       = "nsg-management"
      subnet_key = "management"
    }

    private_endpoints = {
      name       = "nsg-private-endpoints"
      subnet_key = "private_endpoints"
    }
  }
}
