# GitHub Copilot Instructions

This repository is a Terraform workspace in the [@gridwatch](https://github.com/gridwatch) infrastructure fleet. `AGENTS.md` in the repository root carries the full conventions and is authoritative wherever it is more specific than this file.

## Centrally managed files

`.github/workflows/`, `.github/dependabot.yml`, `.github/linters/`, `.gitattributes`, `.gitignore`, `.terraform-docs.yml`, `.tflint.hcl` and `LICENSE` are rendered from templates in the `infrastructure-github` repository and pushed by Terraform. Some repos also receive `.markdownlint.yml`.
Editing them here is reverted on the next apply. Propose the change against the template instead, and say so when reviewing a pull request that touches one.

## Terraform conventions

- **Provider version constraints use `>=`, never `~>`** — a major-version range with a patch floor, for example `>= 4.71.0, < 5.0.0`.
- **Never pin a beta, alpha or release-candidate provider version.** Work around the bug on a stable release.
- The Terraform version pin lives in `terraform.tf` `required_version` only. Don't restate it in `README.md` or `AGENTS.md` — those drift on every bump.
- **Singleton naming**: when a module holds only one resource of a type, name it `main`. Use descriptive identifiers only when there are several.
- **Field ordering is alphabetical** inside `resource`, `data` and `variable` blocks, with `lifecycle`, `depends_on` and `provisioner` last. Variable fields order as `default`, `description`, `nullable`, `sensitive`, `type`, `validation`.
- **Every `resource` and `data` block carries a `# see` comment** linking to its Terraform Registry documentation page.
- `azurerm_role_assignment` always sets `principal_type`. Without it Azure re-resolves the principal and the apply hangs on RBAC propagation.
- The `azurerm` provider has no `default_tags` — that is AWS-only. Azure workspaces carry `TerraformOrganization` and `TerraformWorkspace` in the default value of their tags variable.
- Release tags and container image tags are **date-based**, `vYYYYMMDD-N`. Never semantic versions such as `v1.2.3`.

## Naming

Always write **HCP Terraform**. Never `TFC`, `TFE` or `Terraform Cloud`. The `tfe_*` provider and resource names are HashiCorp's and stay as they are; only locally chosen identifiers follow this rule.

## Running Terraform

Terraform runs through Taskfile targets (`task plan`, `task apply`, `task terraform-docs`), never bare `terraform` or `terraform-docs` — the tasks resolve 1Password-backed credentials and pass each repo's own linter and docs configuration.

VCS-connected workspaces reject CLI applies. A "manual apply" means confirming the VCS run in the HCP Terraform UI or API; `var.tfe_workspace_auto_apply` defaults to `false` so runs wait for that confirmation.

## Secrets

Local credentials live in `terraform.tfvars` (gitignored) or `secrets.op.env` (1Password CLI). Never commit a resolved secret.
**Every 1Password reference in `secrets.op.env` must be single-quoted, not double-quoted** — the resolver `eval`s the injected output, so double quotes let shell expansion mangle or execute a secret value.

## GitHub Actions

- Use `actions/checkout@v6` or later. Never `actions/checkout@v4`.
- Pin every action to an exact version, with a `# see <releases URL>` comment above the pin.

## Documentation

- Diagrams are **Mermaid** only. No ASCII box drawing.
- Markdown is linted with `markdownlint` at a 320-character line limit — don't hard-wrap prose at 80.
- `CLAUDE.md` is a thin entry point: a title line and `@AGENTS.md`, nothing else. Conventions belong in `AGENTS.md`.
