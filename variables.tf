variable "account_id" {
  description = "Cloudflare account ID"
  type        = string
}

variable "destinations" {
  description = "List of destination URIs to protect (e.g. [\"app.example.com/admin\", \"app.example.com/admin/*\"])"
  type        = list(string)
}

# Validations here read other variables, which needs Terraform 1.9 or later; terraform.tf requires 1.16.
variable "github_client_id" {
  default     = null
  description = "GitHub OAuth app client ID. Required unless identity_provider_id is set."
  type        = string

  validation {
    condition     = var.identity_provider_id != null || try(length(var.github_client_id) > 0, false)
    error_message = "github_client_id is required when identity_provider_id is not set."
  }
}

variable "github_client_secret" {
  default     = null
  description = "GitHub OAuth app client secret. Required unless identity_provider_id is set."
  sensitive   = true
  type        = string

  validation {
    condition     = var.identity_provider_id != null || try(length(var.github_client_secret) > 0, false)
    error_message = "github_client_secret is required when identity_provider_id is not set."
  }
}

variable "github_owner" {
  description = "GitHub organization name for membership checks"
  type        = string
}

variable "identity_provider_id" {
  default     = null
  description = "ID of an existing GitHub identity provider to reuse. When null, the module creates one from github_client_id and github_client_secret."
  type        = string

  validation {
    condition     = var.identity_provider_id == null || try(length(var.identity_provider_id) > 0, false)
    error_message = "identity_provider_id must not be empty; leave it null to create an identity provider."
  }
}

variable "name" {
  description = "Display name for the Access application, its policy and the identity provider it creates"
  type        = string
}

variable "session_duration" {
  default     = "24h"
  description = "Session duration for the Access application"
  type        = string
}
