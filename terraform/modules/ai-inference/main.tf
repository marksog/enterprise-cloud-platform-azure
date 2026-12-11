# ============================================================
# AZURE OPENAI ACCOUNT
# ============================================================

resource "azurerm_cognitive_account" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name

  kind     = "OpenAI"
  sku_name = "S0"

  custom_subdomain_name = var.name

  # Require Microsoft Entra ID authentication.
  local_auth_enabled = false

  outbound_network_access_restricted = true

  identity { type = "SystemAssigned" }

  # Disable public network access by default.
  public_network_access_enabled = var.public_network_access_enabled

  network_acls {
    default_action = "Deny"
    ip_rules       = var.allowed_ip_addresses
  }

  tags = var.tags
}

# ============================================================
# MODEL DEPLOYMENTS
# ============================================================

resource "azurerm_cognitive_deployment" "this" {
  for_each = var.model_deployments

  name                 = each.key
  cognitive_account_id = azurerm_cognitive_account.this.id

  model {
    format  = "OpenAI"
    name    = each.value.model_name
    version = each.value.model_version
  }

  sku {
    name     = each.value.sku_name
    capacity = each.value.capacity
  }
}