# Protects app.example.com/admin with GitHub organization membership.
# The Cloudflare provider reads its API token from CLOUDFLARE_API_TOKEN.

terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 5.28.1, < 6.0.0"
    }
  }

  required_version = ">= 1.16.0, < 2.0.0"
}

provider "cloudflare" {}

variable "account_id" {
  description = "Cloudflare account ID"
  type        = string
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

module "access" {
  source = "../.."

  account_id           = var.account_id
  github_client_id     = var.github_client_id
  github_client_secret = var.github_client_secret
  github_owner         = "example-org"
  name                 = "Example Admin"

  destinations = [
    "app.example.com/admin",
    "app.example.com/admin/*",
  ]
}

output "application_aud" {
  description = "AUD tag of the Access application"
  value       = module.access.application_aud
}
