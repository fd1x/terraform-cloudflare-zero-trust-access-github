# terraform-cloudflare-zero-trust-access-github

> Terraform module for Cloudflare Zero Trust Access with GitHub organization membership as the identity provider.

## Table of Contents

<!-- TOC -->
- [terraform-cloudflare-zero-trust-access-github](#terraform-cloudflare-zero-trust-access-github)
  - [Table of Contents](#table-of-contents)
  - [Requirements](#requirements)
    - [Development requirements](#development-requirements)
  - [Usage](#usage)
    - [Inputs](#inputs)
    - [Outputs](#outputs)
  - [Notes](#notes)
    - [Overview](#overview)
  - [Author Information](#author-information)
  - [License](#license)
<!-- TOC -->

## Requirements

- [Terraform](https://developer.hashicorp.com/terraform/install), at the version `required_version` in [`terraform.tf`](terraform.tf) allows.
- Cloudflare provider `v5.28.1` or [newer](https://registry.terraform.io/providers/cloudflare/cloudflare/latest), below `v6.0.0`.
- A GitHub OAuth app, whose client ID and secret the module takes for the identity provider, unless `identity_provider_id` names an existing GitHub identity provider; see [Notes](#notes).

### Development requirements

- Task `v3.55.0` or [newer](https://taskfile.dev/docs/installation).
- [Terraform](https://developer.hashicorp.com/terraform/install), at the version in [`terraform.tf`](terraform.tf).
- tflint `v0.66.0` or [newer](https://github.com/terraform-linters/tflint), for `task lint`.
- Go `v1.27.0` or [newer](https://go.dev/dl/), for `task lint`.
- markdownlint-cli `v0.50.1` or [newer](https://github.com/igorshubovych/markdownlint-cli), for `task lint`.
- yamllint `v1.38.0` or [newer](https://github.com/adrienverge/yamllint), for `task lint`.
- terraform-docs `v0.25.1` or [newer](https://terraform-docs.io/user-guide/installation/), for `task terraform-docs`.
- Podman `v6.2.1` or [newer](https://podman.io/docs/installation), for `task checkov`.

## Usage

```hcl
module "access" {
  source  = "fd1x/zero-trust-access-github/cloudflare"
  version = "1.1.0"

  account_id           = var.cloudflare_account_id
  github_client_id     = var.github_app_client_id
  github_client_secret = var.github_app_client_secret
  github_owner         = "example-org"
  name                 = "My Admin Panel"

  destinations = [
    "app.example.com/admin",
    "app.example.com/admin/*",
  ]
}
```

An application can reuse a GitHub identity provider that already exists, rather than create its own:

```hcl
module "access_reports" {
  source  = "fd1x/zero-trust-access-github/cloudflare"
  version = "1.1.0"

  account_id           = var.cloudflare_account_id
  github_owner         = "example-org"
  identity_provider_id = var.github_identity_provider_id
  name                 = "Reports"

  destinations = ["reports.example.com"]
}
```

Whether to create a provider is decided at plan time, so `identity_provider_id` must be known then: a variable, or an output of another configuration. The output of a module instance created in the same apply is unknown at plan time and fails with `Invalid count argument`.
Setting `identity_provider_id` on an instance that created its own provider destroys that provider, so move any application still using it first.

A runnable configuration is in [`examples/basic`](examples/basic).

<!-- BEGIN_TF_DOCS -->
### Inputs

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| account_id | Cloudflare account ID | `string` | yes |
| destinations | List of destination URIs to protect (e.g. ["app.example.com/admin", "app.example.com/admin/*"]) | `list(string)` | yes |
| github_owner | GitHub organization name for membership checks | `string` | yes |
| name | Display name for the Access application, its policy and the identity provider it creates | `string` | yes |
| github_client_id | GitHub OAuth app client ID. Required unless identity_provider_id is set. | `string` | no |
| github_client_secret | GitHub OAuth app client secret. Required unless identity_provider_id is set. | `string` | no |
| identity_provider_id | ID of an existing GitHub identity provider to reuse. When null, the module creates one from github_client_id and github_client_secret. | `string` | no |
| session_duration | Session duration for the Access application | `string` | no |

### Outputs

| Name | Description |
|------|-------------|
| application_aud | AUD tag of the Access application (for policy enforcement headers) |
| application_id | ID of the Access application |
| identity_provider_id | ID of the GitHub identity provider the application uses, created or given |
| policy_id | ID of the Access policy |
<!-- END_TF_DOCS -->

## Notes

Creates a GitHub OAuth identity provider (unless `identity_provider_id` names an existing one), an allow-policy gated on org membership, and a self-hosted Access application protecting the given URIs.

### Overview

```mermaid
graph LR
    A["Module inputs"]:::src --> B["terraform-cloudflare-<br/>zero-trust-access-github"]:::ws
    B --> C["Access application"]:::res
    B -.-> D["GitHub identity<br/>provider (optional)"]:::res
    B --> E["Access policy"]:::res

    classDef src fill:#1E3050,stroke:#8A9BB4,stroke-width:1px,color:#E8EEF7
    classDef ws fill:#1D6EF5,stroke:#7BA9FF,stroke-width:1px,color:#E8EEF7
    classDef res fill:#0F1A2E,stroke:#1F3352,stroke-width:1px,color:#C5D1E2
```

## Author Information

This module is maintained by the contributors listed on [GitHub](https://github.com/fd1x/terraform-cloudflare-zero-trust-access-github/graphs/contributors).

## License

Licensed under the Apache License, Version 2.0 (the "License").

You may obtain a copy of the License at [apache.org/licenses/LICENSE-2.0](https://www.apache.org/licenses/LICENSE-2.0).

Unless required by applicable law or agreed to in writing, software distributed under the License is distributed on an _"AS IS"_ basis, without WARRANTIES or conditions of any kind, either express or implied.

See the [License](LICENSE) for the specific language governing permissions and limitations under the License.

<!-- fd1x README format v1.6 -->
