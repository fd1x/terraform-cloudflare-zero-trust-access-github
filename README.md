# terraform-cloudflare-zero-trust-access-github

Terraform module for Cloudflare Zero Trust Access with GitHub organization membership as the identity provider.

Creates a GitHub OAuth identity provider, an allow-policy gated on org membership, and a self-hosted Access application protecting the given URIs.

## Usage

```hcl
module "access" {
  source  = "app.terraform.io/gridwatch/zero-trust-access-github/cloudflare"
  version = "1.0.0"

  account_id           = var.cloudflare_account_id
  github_client_id     = var.github_app_client_id
  github_client_secret = var.github_app_client_secret
  github_owner         = "gridwatch"
  name                 = "My Admin Panel"

  destinations = [
    "app.example.com/admin",
    "app.example.com/admin/*",
  ]
}
```

<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
