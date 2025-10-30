resource "azurerm_resource_group" "res-0" {
  location = "uksouth"
  name     = "zest-rg-paymentgateway-prod"
}
resource "azurerm_network_security_group" "res-1" {
  location            = "westeurope"
  name                = "zest-ngnixaas-pg-prod-WE-vnet-nsg"
  resource_group_name = "zest-rg-paymentgateway-prod"
  tags = {
    Application     = "Payment Gateway"
    fastpathenabled = "true"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_public_ip" "res-2" {
  allocation_method   = "Static"
  location            = "westeurope"
  name                = "zest-ngnixaas-pg-prod-WE-ip"
  resource_group_name = "zest-rg-paymentgateway-prod"
  tags = {
    Application     = "Payment Gateway"
    fastpathenabled = "true"
  }
  zones = ["1", "2", "3"]
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_static_web_app" "res-3" {
  location            = "westeurope"
  name                = "payment-pages-client-ui-prod"
  repository_branch   = "prod"
  repository_url      = "https://dev.azure.com/ZestPaymentsLimited/Payment Gateway/_git/payment_pages_client_UI"
  resource_group_name = "zest-rg-paymentgateway-prod"
  sku_size            = "Standard"
  sku_tier            = "Standard"
  tags = {
    Application = "Payment Gateway"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_static_web_app_custom_domain" "res-5" {
  domain_name       = "paymentpages.gateway.zestpayment.com"
  static_web_app_id = azurerm_static_web_app.res-3.id
  validation_type   = ""
}
