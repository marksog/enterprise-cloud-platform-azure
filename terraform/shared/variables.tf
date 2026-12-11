# ============================================================
# SHARED SERVICES CONFIGURATION
# ============================================================

variable "resource_group_name" {
  description = "Existing resource group for shared platform services."
  type        = string
  default     = "sog-platform-shared-services-rg"
}

# ============================================================
# AI INFERENCE CONFIGURATION
# ============================================================

variable "ai_account_name" {
  description = "Globally unique Azure OpenAI account name."
  type        = string
  default     = "sog-platform-ai"
}

variable "ai_public_network_access_enabled" {
  description = "Enable public network access for AI inference."
  type        = bool
  default     = false
}

variable "ai_model_deployments" {
  description = "Model deployments managed by the shared AI platform."

  type = map(object({
    model_name    = string
    model_version = string
    sku_name      = string
    capacity      = number
  }))
}

variable "ai_inference_principals" {
  description = "Named Entra principals authorized to perform inference."
  type        = map(string)
  default     = {}
}

# ============================================================
# GOVERNANCE
# ============================================================

variable "tags" {
  description = "Additional resource governance tags."
  type        = map(string)
  default     = {}
}

variable "ai_allowed_ip_addresses" {
  description = "Approved public IP addresses for AI inference access."
  type        = set(string)
  default     = []
}