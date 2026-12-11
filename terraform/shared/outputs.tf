output "ai_account_id" {
  description = "Azure resource ID of the shared AI inference account."
  value       = module.ai_inference.account_id
}

output "ai_account_name" {
  description = "Name of the shared AI inference account."
  value       = module.ai_inference.account_name
}

output "ai_endpoint" {
  description = "Endpoint used by authorized AI consumers."
  value       = module.ai_inference.endpoint
}

output "ai_location" {
  description = "Azure region hosting the shared AI account."
  value       = module.ai_inference.location
}

output "ai_model_deployments" {
  description = "Integration metadata for shared model deployments."
  value       = module.ai_inference.model_deployments
}