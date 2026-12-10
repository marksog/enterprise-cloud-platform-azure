# ============================================================
# SUBSCRIPTION DISCOVERY
# ============================================================

data "terraform_remote_state" "subscriptions" {
  backend = "azurerm"

  config = {
    resource_group_name  = "sog-platform-bootstrap-rg"
    storage_account_name = "sogtfstate001"
    container_name       = "tfstate"
    key                  = "subscriptions.tfstate"

    use_azuread_auth = true
  }
}

# ============================================================
# EXISTING SHARED SERVICES RESOURCE GROUP
# ============================================================

data "azurerm_resource_group" "shared" {
  name = var.resource_group_name
}

# ============================================================
# CURRENT AUTHENTICATION CONTEXT
# ============================================================

data "azurerm_client_config" "current" {}