provider "azurerm" {
  features {
  }
  use_msi                         = false
  use_cli                         = true
  use_oidc                        = false
  resource_provider_registrations = "none"
  subscription_id                 = "6f618054-1b40-45ba-a085-4aaf9c0d8337"
  environment                     = "public"
}
