terraform {
  required_providers {
    # see https://registry.terraform.io/providers/cloudflare/cloudflare/5.25.0/docs
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 5.25.0, < 6.0.0"
    }
  }

  required_version = ">= 1.16.0, < 2.0.0"
}
