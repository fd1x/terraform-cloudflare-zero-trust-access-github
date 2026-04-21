variable "account_id" {
  description = "Cloudflare account ID"
  type        = string
}

variable "destinations" {
  description = "List of destination URIs to protect (e.g. [\"app.example.com/admin\", \"app.example.com/admin/*\"])"
  type        = list(string)
}

variable "github_client_id" {
  description = "GitHub OAuth app client ID"
  type        = string
}

variable "github_client_secret" {
  description = "GitHub OAuth app client secret"
  sensitive   = true
  type        = string
}

variable "github_owner" {
  description = "GitHub organization name for membership checks"
  type        = string
}

variable "name" {
  description = "Display name for the Access application and identity provider"
  type        = string
}

variable "session_duration" {
  default     = "24h"
  description = "Session duration for the Access application"
  type        = string
}
