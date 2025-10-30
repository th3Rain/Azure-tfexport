resource "azurerm_resource_group" "res-0" {
  location = "uksouth"
  name     = "zest-communication-service-rg"
}
resource "azurerm_communication_service" "res-1" {
  name                = "zest-noreply-comm-service"
  resource_group_name = "zest-communication-service-rg"
  tags = {
    Application = "Communication Services"
    Environment = "Production (Create resource)"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_communication_service" "res-2" {
  name                = "zest-onboarding-comm-service"
  resource_group_name = "zest-communication-service-rg"
  tags = {
    Application = "Communication Services"
    Environment = "Production (Create resource)"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_communication_service" "res-3" {
  name                = "zest-support-comm-service"
  resource_group_name = "zest-communication-service-rg"
  tags = {
    Application = "Communication Services"
    Environment = "Production (Create resource)"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_communication_service" "res-4" {
  name                = "zest-transaction-comm-service"
  resource_group_name = "zest-communication-service-rg"
  tags = {
    Application = "Communication Services"
    Environment = "Production (Create resource)"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_email_communication_service" "res-5" {
  data_location       = "United States"
  name                = "zest-noreply-email-service"
  resource_group_name = "zest-communication-service-rg"
  tags = {
    Application = "Communication Services"
    Environment = "Production"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_email_communication_service_domain" "res-6" {
  domain_management = "CustomerManaged"
  email_service_id  = azurerm_email_communication_service.res-5.id
  name              = "zestpayment.com"
  tags = {
    Application = "Communication Services"
  }
  user_engagement_tracking_enabled = true
}
resource "azurerm_email_communication_service" "res-7" {
  data_location       = "United States"
  name                = "zest-onboarding-email-service"
  resource_group_name = "zest-communication-service-rg"
  tags = {
    Application = "Communication Services"
    Environment = "Production"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_email_communication_service_domain" "res-8" {
  domain_management = "CustomerManaged"
  email_service_id  = azurerm_email_communication_service.res-7.id
  name              = "zestpayment.com"
  tags = {
    Application = "Communication Services"
  }
  user_engagement_tracking_enabled = true
}
resource "azurerm_email_communication_service" "res-9" {
  data_location       = "United States"
  name                = "zest-support-email-service"
  resource_group_name = "zest-communication-service-rg"
  tags = {
    Application = "Communication Services"
    Environment = "Production"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_email_communication_service_domain" "res-10" {
  domain_management = "CustomerManaged"
  email_service_id  = azurerm_email_communication_service.res-9.id
  name              = "zestpayment.com"
  tags = {
    Application = "Communication Services"
  }
  user_engagement_tracking_enabled = true
}
resource "azurerm_email_communication_service" "res-11" {
  data_location       = "United States"
  name                = "zest-transaction-email-service"
  resource_group_name = "zest-communication-service-rg"
  tags = {
    Application = "Communication Services"
    Environment = "Production"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_email_communication_service_domain" "res-12" {
  domain_management = "CustomerManaged"
  email_service_id  = azurerm_email_communication_service.res-11.id
  name              = "zestpayment.com"
  tags = {
    Application = "Communication Services"
  }
  user_engagement_tracking_enabled = true
}
resource "azurerm_notification_hub_namespace" "res-13" {
  location            = "uksouth"
  name                = "zest-mobile"
  resource_group_name = "zest-communication-service-rg"
  sku_name            = "Free"
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
