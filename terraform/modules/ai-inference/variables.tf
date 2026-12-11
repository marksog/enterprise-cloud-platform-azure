# ============================================================
# RESOURCE CONFIGURATION
# ============================================================

variable "name" {
  description = "Globally unique name of the Azure OpenAI account."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group hosting the AI account."
  type        = string
}

variable "location" {
  description = "Azure region in which the AI account is deployed."
  type        = string
}

# ============================================================
# NETWORK SECURITY
# ============================================================

variable "public_network_access_enabled" {
  description = "Whether public network access is enabled."
  type        = bool
  default     = false
}

# ============================================================
# MODEL DEPLOYMENTS
# ============================================================

variable "model_deployments" {
  description = "Map of model deployments to provision."

  type = map(object({
    model_name    = string
    model_version = string
    sku_name      = string
    capacity      = number
  }))

  validation {
    condition = alltrue([
      for deployment in values(var.model_deployments) :
      deployment.capacity > 0 &&
      floor(deployment.capacity) == deployment.capacity
    ])

    error_message = "Model deployment capacity must be a positive integer."
  }
}

# ============================================================
# RESOURCE GOVERNANCE
# ============================================================

variable "tags" {
  description = "Tags applied to the AI account."
  type        = map(string)
  default     = {}
}

# ============================================================
# IDENTITY AND ACCESS MANAGEMENT
# ============================================================

variable "inference_principals" {
  description = "Named Entra principals authorized to perform model inference."

  type    = map(string)
  default = {}
}

variable "allowed_ip_addresses" {
  description = "Public IPv4 addresses or CIDR ranges permitted to access the AI account."
  type        = set(string)
  default     = []
}