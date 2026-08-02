# terraform-cloudflare-zero-trust-access-github

Terraform module for Cloudflare Zero Trust Access with GitHub organization membership as the identity provider.

Creates a GitHub OAuth identity provider, an allow-policy gated on org membership, and a self-hosted Access application protecting the given URIs.

## Overview

```mermaid
graph LR
    A["Module inputs"]:::src --> B["terraform-cloudflare-<br/>zero-trust-access-github"]:::ws
    B --> C["Access application"]:::res
    B --> D["GitHub identity<br/>provider"]:::res
    B --> E["Access policy"]:::res

    classDef src fill:#1E3050,stroke:#8A9BB4,stroke-width:1px,color:#E8EEF7
    classDef ws fill:#1D6EF5,stroke:#7BA9FF,stroke-width:1px,color:#E8EEF7
    classDef res fill:#0F1A2E,stroke:#1F3352,stroke-width:1px,color:#C5D1E2
```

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
### Inputs

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| account_id | Cloudflare account ID | `string` | yes |
| destinations | List of destination URIs to protect (e.g. ["app.example.com/admin", "app.example.com/admin/*"]) | `list(string)` | yes |
| github_client_id | GitHub OAuth app client ID | `string` | yes |
| github_client_secret | GitHub OAuth app client secret | `string` | yes |
| github_owner | GitHub organization name for membership checks | `string` | yes |
| name | Display name for the Access application and identity provider | `string` | yes |
| session_duration | Session duration for the Access application | `string` | no |

### Outputs

| Name | Description |
|------|-------------|
| application_aud | AUD tag of the Access application (for policy enforcement headers) |
| application_id | ID of the Access application |
| identity_provider_id | ID of the GitHub identity provider |
| policy_id | ID of the Access policy |
<!-- END_TF_DOCS -->
