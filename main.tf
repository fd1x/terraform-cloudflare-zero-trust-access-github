locals {
  identity_provider_id = var.identity_provider_id != null ? var.identity_provider_id : cloudflare_zero_trust_access_identity_provider.main[0].id
}

# see https://registry.terraform.io/providers/cloudflare/cloudflare/5.28.1/docs/resources/zero_trust_access_identity_provider
resource "cloudflare_zero_trust_access_identity_provider" "main" {
  count = var.identity_provider_id == null ? 1 : 0

  account_id = var.account_id
  name       = var.name
  type       = "github"

  config = {
    client_id     = var.github_client_id
    client_secret = var.github_client_secret
  }
}

moved {
  from = cloudflare_zero_trust_access_identity_provider.main
  to   = cloudflare_zero_trust_access_identity_provider.main[0]
}

# see https://registry.terraform.io/providers/cloudflare/cloudflare/5.28.1/docs/resources/zero_trust_access_policy
resource "cloudflare_zero_trust_access_policy" "main" {
  account_id = var.account_id
  decision   = "allow"
  name       = "${var.name}: allow GitHub org members"

  include = [
    {
      github_organization = {
        identity_provider_id = local.identity_provider_id
        name                 = var.github_owner
      }
    }
  ]
}

# see https://registry.terraform.io/providers/cloudflare/cloudflare/5.28.1/docs/resources/zero_trust_access_application
resource "cloudflare_zero_trust_access_application" "main" {
  account_id                = var.account_id
  allowed_idps              = [local.identity_provider_id]
  auto_redirect_to_identity = true
  name                      = var.name
  session_duration          = var.session_duration
  type                      = "self_hosted"

  destinations = [for uri in var.destinations : { type = "public", uri = uri }]

  policies = [
    {
      id         = cloudflare_zero_trust_access_policy.main.id
      precedence = 1
    }
  ]
}
