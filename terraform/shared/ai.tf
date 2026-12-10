module "ai_inference" {
  source = "../modules/ai-inference"

  name                = var.ai_account_name
  resource_group_name = data.azurerm_resource_group.shared.name
  location            = data.azurerm_resource_group.shared.location

  public_network_access_enabled = var.ai_public_network_access_enabled

  model_deployments    = var.ai_model_deployments
  inference_principals = var.ai_inference_principals
  allowed_ip_addresses = var.ai_allowed_ip_addresses

  tags = local.common_tags
}