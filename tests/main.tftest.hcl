# Runs against a mocked provider: no Cloudflare credentials, nothing is created.

mock_provider "cloudflare" {
  mock_resource "cloudflare_zero_trust_access_identity_provider" {
    defaults = {
      id = "created-idp"
    }
  }
}

variables {
  account_id           = "test-account"
  destinations         = ["app.example.com/admin", "app.example.com/admin/*"]
  github_client_id     = "test-client-id"
  github_client_secret = "test-client-secret"
  github_owner         = "example-org"
  name                 = "Example Admin"
}

run "creates_identity_provider_by_default" {
  assert {
    condition     = length(cloudflare_zero_trust_access_identity_provider.main) == 1
    error_message = "The module should create an identity provider when identity_provider_id is null."
  }

  assert {
    condition     = toset(cloudflare_zero_trust_access_application.main.allowed_idps) == toset(["created-idp"])
    error_message = "The application should allow only the created identity provider."
  }

  assert {
    condition     = output.identity_provider_id == "created-idp"
    error_message = "identity_provider_id should report the created provider."
  }
}

run "reuses_given_identity_provider" {
  variables {
    github_client_id     = null
    github_client_secret = null
    identity_provider_id = "existing-idp"
  }

  assert {
    condition     = length(cloudflare_zero_trust_access_identity_provider.main) == 0
    error_message = "The module should not create an identity provider when one is given."
  }

  assert {
    condition     = toset(cloudflare_zero_trust_access_application.main.allowed_idps) == toset(["existing-idp"])
    error_message = "The application should allow the given identity provider."
  }

  assert {
    condition     = one([for rule in cloudflare_zero_trust_access_policy.main.include : rule.github_organization.identity_provider_id]) == "existing-idp"
    error_message = "The policy should check membership through the given identity provider."
  }

  assert {
    condition     = output.identity_provider_id == "existing-idp"
    error_message = "identity_provider_id should report the given provider."
  }
}

run "names_policy_after_application" {
  command = plan

  assert {
    condition     = cloudflare_zero_trust_access_policy.main.name == "Example Admin: allow GitHub org members"
    error_message = "The policy name should start with var.name."
  }

  assert {
    condition     = length(cloudflare_zero_trust_access_application.main.destinations) == 2
    error_message = "Every destination should become a public destination."
  }
}

run "requires_client_credentials_without_identity_provider" {
  command = plan

  variables {
    github_client_id     = null
    github_client_secret = null
  }

  expect_failures = [
    var.github_client_id,
    var.github_client_secret,
  ]
}

run "rejects_empty_identity_provider_id" {
  command = plan

  variables {
    identity_provider_id = ""
  }

  expect_failures = [
    var.identity_provider_id,
  ]
}

run "example_basic_plans" {
  command = plan

  module {
    source = "./examples/basic"
  }

  variables {
    account_id           = "test-account"
    github_client_id     = "test-client-id"
    github_client_secret = "test-client-secret"
  }
}
