output "application_aud" {
  description = "AUD tag of the Access application (for policy enforcement headers)"
  value       = cloudflare_zero_trust_access_application.main.aud
}

output "application_id" {
  description = "ID of the Access application"
  value       = cloudflare_zero_trust_access_application.main.id
}

output "identity_provider_id" {
  description = "ID of the GitHub identity provider the application uses, created or given"
  value       = local.identity_provider_id
}

output "policy_id" {
  description = "ID of the Access policy"
  value       = cloudflare_zero_trust_access_policy.main.id
}
