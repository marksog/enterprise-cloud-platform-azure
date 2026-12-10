output "account_id" {
  description = "Azure resource ID of the AI inference account."
  value       = azurerm_cognitive_account.this.id
}

output "account_name" {
  description = "Name of the AI inference account."
  value       = azurerm_cognitive_account.this.name
}

output "endpoint" {
  description = "Endpoint used by applications for model inference."
  value       = azurerm_cognitive_account.this.endpoint
}

output "location" {
  description = "Azure region of the AI inference account."
  value       = azurerm_cognitive_account.this.location
}

output "resource_group_name" {
  description = "Resource group containing the AI inference account."
  value       = azurerm_cognitive_account.this.resource_group_name
}

output "model_deployments" {
  description = "Integration metadata for configured model deployments."

  value = {
    for name, deployment in azurerm_cognitive_deployment.this :
    name => {
      id            = deployment.id
      name          = deployment.name
      model_name    = var.model_deployments[name].model_name
      model_version = var.model_deployments[name].model_version
      sku_name      = var.model_deployments[name].sku_name
      capacity      = var.model_deployments[name].capacity
    }
  }
}