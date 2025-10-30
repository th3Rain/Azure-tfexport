provider "azurerm" {
  features {
  }
  resource_provider_registrations = "none"
  subscription_id                 = "af0bb76d-46c7-4077-ac3a-e5b4e563d82f"
  environment                     = "public"
  use_msi                         = false
  use_cli                         = true
  use_oidc                        = false
}
