resource "azurerm_resource_group" "res-0" {
  location = "uksouth"
  name     = "zest-rg-hubNet-uksouth"
}
resource "azurerm_web_application_firewall_policy" "res-1" {
  location            = "uksouth"
  name                = "zest-waf-connectivity"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  managed_rules {
    managed_rule_set {
      version = "3.2"
    }
  }
  policy_settings {
    js_challenge_cookie_expiration_in_minutes = 0
    mode                                      = "Detection"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_firewall" "res-2" {
  firewall_policy_id  = azurerm_firewall_policy.res-5.id
  location            = "uksouth"
  name                = "zest-azfw-uksouth"
  resource_group_name = "zest-rg-hubNet-uksouth"
  sku_name            = "AZFW_VNet"
  sku_tier            = "Premium"
  tags = {
    Application = "Shared"
  }
  zones = ["1", "2", "3"]
  ip_configuration {
    name                 = "ipconfig1"
    public_ip_address_id = azurerm_public_ip.res-171.id
    subnet_id            = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworks/zest-hub-uksouth/subnets/AzureFirewallSubnet"
  }
  ip_configuration {
    name                 = "ipconfig3"
    public_ip_address_id = azurerm_public_ip.res-172.id
  }
  depends_on = [
    # One of azurerm_subnet.res-194,azurerm_subnet_nat_gateway_association.res-195 (can't auto-resolve as their ids are identical)
  ]
}
resource "azurerm_bastion_host" "res-3" {
  location            = "uksouth"
  name                = "zest-bastion"
  resource_group_name = "zest-rg-hubNet-uksouth"
  sku                 = "Standard"
  tags = {
    Application = "Shared"
  }
  ip_configuration {
    name                 = "IpConf"
    public_ip_address_id = azurerm_public_ip.res-173.id
    subnet_id            = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworks/zest-hub-uksouth/subnets/AzureBastionSubnet"
  }
  depends_on = [
    # One of azurerm_subnet.res-192,azurerm_subnet_network_security_group_association.res-193 (can't auto-resolve as their ids are identical)
  ]
}
resource "azurerm_virtual_network_gateway_connection" "res-4" {
  dpd_timeout_seconds      = 45
  local_network_gateway_id = azurerm_local_network_gateway.res-10.id
  location                 = "uksouth"
  name                     = "zest-to-NIBBS-connection"
  resource_group_name      = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  type                       = "IPsec"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.res-187.id
  ipsec_policy {
    dh_group         = "DHGroup2"
    ike_encryption   = "AES256"
    ike_integrity    = "SHA256"
    ipsec_encryption = "AES256"
    ipsec_integrity  = "SHA256"
    pfs_group        = "PFS2"
  }
  traffic_selector_policy {
    local_address_cidrs  = ["10.20.100.5/32"]
    remote_address_cidrs = ["196.6.103.10/32"]
  }
  traffic_selector_policy {
    local_address_cidrs  = ["10.20.100.5/32"]
    remote_address_cidrs = ["196.6.103.206/32"]
  }
  traffic_selector_policy {
    local_address_cidrs  = ["10.20.100.5/32"]
    remote_address_cidrs = ["196.6.103.118/32"]
  }
  traffic_selector_policy {
    local_address_cidrs  = ["10.20.100.5/32"]
    remote_address_cidrs = ["196.6.103.88/32"]
  }
}
resource "azurerm_firewall_policy" "res-5" {
  location            = "uksouth"
  name                = "zest-azfwpolicy-uksouth"
  resource_group_name = "zest-rg-hubNet-uksouth"
  sku                 = "Premium"
  tags = {
    Application = "Shared"
  }
  threat_intelligence_mode = "Deny"
  dns {
    proxy_enabled = true
    servers       = ["10.40.3.4", "10.40.3.5"]
  }
  insights {
    default_log_analytics_workspace_id = "/subscriptions/e614990d-86b9-45c2-a6d9-0fcde0c0276c/resourceGroups/zest-rg-logging-uksouth/providers/Microsoft.OperationalInsights/workspaces/zest-log-analytics"
    enabled                            = true
    retention_in_days                  = 30
  }
  intrusion_detection {
    mode = "Deny"
  }
  threat_intelligence_allowlist {
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_firewall_policy_rule_collection_group" "res-6" {
  firewall_policy_id = azurerm_firewall_policy.res-5.id
  name               = "DefaultDnatRuleCollectionGroup"
  priority           = 100
  nat_rule_collection {
    action   = "Dnat"
    name     = "Huawei-Proxy-Rule"
    priority = 400
  }
}
resource "azurerm_firewall_policy_rule_collection_group" "res-7" {
  firewall_policy_id = azurerm_firewall_policy.res-5.id
  name               = "Zest-PaymentGateway-RuleCollectionGroup"
  priority           = 300
  application_rule_collection {
    action   = "Allow"
    name     = "Zest-PaymentGateway-AppCollectionRule"
    priority = 300
    rule {
      destination_fqdn_tags = ["AzureKubernetesService"]
      name                  = "zest-pygwy-aks-app-rule"
      source_addresses      = ["10.240.0.0/22", "10.220.0.0/22"]
      protocols {
        port = 443
        type = "Https"
      }
    }
    rule {
      destination_fqdns = ["docker.io", "*.docker.io", "*.cloudflare.docker.com", "*.communication.azure.com", "*.creditswitch.com", "vend.creditswitch.com", "checkip.amazonaws.com", "api.smileidentity.com", "api.gateway.zestpayment.com", "api.nethone.io", "eu-gateway.mastercard.com", "*.mastercard.com", "*.interswitchng.com", "apps.qa.interswitchng.com", "*.afrigo.com.ng", "*.gateway.zestpayment.com", "*.zestpayment.com", "cgateweb.coralpay.com", "*.coralpay.com", "uksouth.dp.kubernetesconfiguration.azure.com", "*.kubernetesconfiguration.azure.com", "blobfuse2.blob.core.windows.net", "*.blob.core.windows.net", "azureedge.net", "*.azureedge.net", "*.blob.storage.azure.net", "*.agentsvc.azure-automation.net", "*.terminal.africa", "zestpgwayproduksouth.blob.core.windows.net", "zestpgwayproduksouth.dfs.core.windows.net", "*.dfs.core.windows.net", "*.stanbicibtc.com", "dc.services.visualstudio.com", "*.yarnpkg.com", "*.nibss-plc.com.ng", "*.ods.opinsights.azure.com", "delivery.apiideraos.com", "*.delivery.apiideraos.com", "api.marketplace.zestpayment.com", "*.marketplace.zestpayment.com", "quay.io", "*.quay.io", "ucarecdn.com", "delivery-staging.apiideraos.com", "*.fidesicng.com", "pos.fidesicng.com", "*.prod.vggdev.com", "fidesic-nibss.prod.vggdev.com", "mobileapi.zestpayment.com", "b2bapi.v2napi.com", "api.cybersource.com", "b2bportal.v2napi.com", "centinelapi.cardinalcommerce.com", "*.newrelic.com", "collector.eu.newrelic.com", "collector.eu01.nr-data.net", "bam.eu01.nr-data.net", "insights-collector.eu01.nr-data.net", "log-api.eu.newrelic.com", "metric-api.eu.newrelic.com", "trace-api.eu.newrelic.com", "infra-api.eu.newrelic.com", "infra-api.eu01.nr-data.net", "identity-api.eu.newrelic.com", "infrastructure-command-api.eu.newrelic.com", "otlp.eu01.nr-data.net", "zest-cosmosdb-customer-bot-prod-uksouth-01-uksouth.documents.azure.com", "stanbicibtc.my.salesforce.com", "directline.botframework.com", "zest-app-customer-bot-prod-uksouth-01.azurewebsites.net", "graph.microsoft.com", "login.microsoftonline.com", "sigmaprod.sabipay.com", "dispensaryapi.famasi.africa", "zest-cosmosdb-customer-bot-prod-uksouth-01.documents.azure.com", "wakanow-api-digitalbank.azurewebsites.net", "faman-api.lyticaltechserver.com", "mainlandblockparty.com", "paymentalert.wakanow.com", "apk.corretto.aws", "dl-cdn.alpinelinux.org", "fuelingservice.remis.africa"]
      name              = "zest-pygtway-aks-allow"
      source_addresses  = ["10.240.0.0/22", "10.220.0.0/22"]
      protocols {
        port = 443
        type = "Https"
      }
    }
    rule {
      destination_fqdns = ["*dc.services.visualstudio.com", "*.services.visualstudio.com", "*.handler.control.monitor.azure.com", "uksouth.handler.control.monitor.azure.com", "payments.developers.google.com", "*.developers.google.com"]
      name              = "Required_Whitelisted-Domains"
      source_addresses  = ["10.220.0.0/22", "10.220.0.0/16"]
      protocols {
        port = 443
        type = "Https"
      }
    }
    rule {
      destination_fqdns = ["rms.api.feramy.com", "twinty.io", "zeus-acm.palmcash.com", "api.gutouch.net", "webhook.site", "zpass.zenithcustodian.com", "api.pelpay.ng", "lifeassurance.stanbicibtcinsurance.com", "lyticalfaman.azurewebsites.net", "api.prod.sofri-banking-service.sofriwebservices.com", "api.pelpay.africa", "noblemerrycompany.com", "app.trackbudi.com", "prod.trackbudi.com", "to.epump.com.ng", "velox-api.ardovaplc.com", "qa-velox.ardovaplc.com", "api.thinkschoolapps.co.uk"]
      name              = "ZestAPI-Webhooks (Prod)"
      source_addresses  = ["10.220.0.0/22"]
      protocols {
        port = 443
        type = "Https"
      }
    }
    rule {
      destination_fqdns = ["webhook.site"]
      name              = "ZestAPI-Webhooks (Staging)"
      source_addresses  = ["10.240.0.0/22"]
      protocols {
        port = 443
        type = "Https"
      }
    }
    rule {
      destination_fqdns = ["*.zestpayment.com", "*.gateway.zestpayment.com", "api.countrystatecity.in", "www.datocms-assets.com", "www.cms-assets.com", "fonts.googleapis.com", "graphql.datocms.com", "fonts.google.com", "fonts.gstatic.com", "www.youtube.com", "www.google-analytics.com", "zestpayment.us21.list-manage.com", "us21.api.mailchimp.com", "s3.amazonaws.com", "www.googletagmanager.com"]
      name              = "zest-website-aks-allow"
      source_addresses  = ["10.240.0.0/22", "10.220.0.0/22"]
      protocols {
        port = 443
        type = "Https"
      }
    }
    rule {
      destination_fqdns = ["google.com", "checkip.amazonaws.com", "azure.archive.ubuntu.com"]
      name              = "zest-huawei-proxy"
      source_addresses  = ["10.220.4.68"]
      protocols {
        port = 443
        type = "Https"
      }
    }
  }
  network_rule_collection {
    action   = "Allow"
    name     = "Zest-PaymentGateway-NetCollectionRule"
    priority = 200
    rule {
      destination_addresses = ["AzureCloud.uksouth", "AzureCloud.westeurope"]
      destination_ports     = ["1194"]
      name                  = "zest-paymentgateway-apiudp"
      protocols             = ["UDP"]
      source_addresses      = ["10.240.0.0/22", "10.220.0.0/22"]
    }
    rule {
      destination_addresses = ["AzureCloud.uksouth", "AzureCloud.westeurope"]
      destination_ports     = ["9000"]
      name                  = "zest-paymentgateway-apitcp"
      protocols             = ["TCP"]
      source_addresses      = ["10.240.0.0/22", "10.220.0.0/22"]
    }
    rule {
      destination_fqdns = ["ntp.ubuntu.com"]
      destination_ports = ["123"]
      name              = "zest-paymentgateway-time"
      protocols         = ["UDP"]
      source_addresses  = ["10.240.0.0/22", "10.220.0.0/22"]
    }
    rule {
      destination_fqdns = ["mail.digicoreltd.com", "digicoreltd.com"]
      destination_ports = ["465"]
      name              = "zest-paymentgateway-spring.mail.access"
      protocols         = ["TCP"]
      source_addresses  = ["10.220.0.0/22", "10.240.0.0/22"]
    }
    rule {
      destination_addresses = ["10.40.3.4", "10.40.3.5"]
      destination_ports     = ["53"]
      name                  = "zest-paymentgateway-dns"
      protocols             = ["TCP"]
      source_addresses      = ["10.220.0.0/22", "10.240.0.0/22"]
    }
    rule {
      destination_addresses = ["10.220.0.0/22"]
      destination_ports     = ["22", "3306"]
      name                  = "zest-fwr-P2s-to-Prod-Preprod_endpoints"
      protocols             = ["TCP"]
      source_addresses      = ["200.188.0.0/24"]
    }
    rule {
      destination_fqdns = ["cgateweb.coralpay.com", "coralpay.com"]
      destination_ports = ["567"]
      name              = "zest-paymentgateway-coralpay-access"
      protocols         = ["TCP"]
      source_addresses  = ["10.220.0.0/22", "10.240.0.0/22", "10.220.0.0/16"]
    }
    rule {
      destination_addresses = ["10.50.6.0/28"]
      destination_ports     = ["3306"]
      name                  = "Zest-ZestMobileProd-DBVnet"
      protocols             = ["TCP"]
      source_addresses      = ["10.220.0.0/22", "10.220.7.0/24"]
    }
    rule {
      destination_fqdns = ["stanbicibtc.com", "liveapi.stanbicibtc.com"]
      destination_ports = ["9443"]
      name              = "zest-paymentgateway-stanbic-access"
      protocols         = ["TCP"]
      source_addresses  = ["10.220.0.0/22", "10.240.0.0/22", "10.220.0.0/16"]
    }
    rule {
      destination_fqdns = ["zpass.zenithcustodian.com"]
      destination_ports = ["4446"]
      name              = "zest-paymentgateway-zenithpension-access"
      protocols         = ["TCP"]
      source_addresses  = ["10.220.0.0/22", "10.240.0.0/22", "10.220.0.0/16"]
    }
    rule {
      destination_addresses = ["155.93.97.182"]
      destination_ports     = ["5060", "80", "443"]
      name                  = "zest-fwr-P2s-inq"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["200.188.0.0/24"]
    }
    rule {
      destination_addresses = ["10.20.50.4"]
      destination_ports     = ["29003", "14000", "12000", "443"]
      name                  = "zone-allow-dashboard"
      protocols             = ["TCP"]
      source_addresses      = ["200.188.0.0/24"]
    }
    rule {
      destination_fqdns = ["sftp.tict-ng.com"]
      destination_ports = ["22"]
      name              = "zest-tict"
      protocols         = ["TCP"]
      source_addresses  = ["10.220.0.0/22", "10.220.0.0/16"]
    }
  }
}
resource "azurerm_firewall_policy_rule_collection_group" "res-8" {
  firewall_policy_id = azurerm_firewall_policy.res-5.id
  name               = "Zest-Production-firewall-rule-collection"
  priority           = 1000
  application_rule_collection {
    action   = "Allow"
    name     = "zest-production-rule-collection-scope"
    priority = 300
    rule {
      destination_fqdn_tags = ["WindowsUpdate", "WindowsDiagnostics", "MicrosoftActiveProtectionService", "MicrosoftIntune"]
      name                  = "zest-vm-allow-update"
      source_addresses      = ["10.40.1.4", "10.20.100.5", "10.20.2.84"]
      protocols {
        port = 443
        type = "Https"
      }
    }
    rule {
      destination_fqdns = ["*.update.microsoft.com", "*.windowsupdate.microsoft.com", "*.ctldl.windowsupdate.com", "ctldl.windowsupdate.com", "www.msftconnecttest.com", "crl.microsoft.com", "www.microsoft.com", "definitionupdates.microsoft.com", "*.login.microsoftonline.com", "*.login.microsoft.com"]
      name              = "windowsupdate-Microsoft services"
      source_addresses  = ["10.40.1.4", "10.20.100.5"]
      protocols {
        port = 443
        type = "Https"
      }
    }
    rule {
      destination_fqdns = ["www.security.microsoft.com", "*.azure.com", "*.microsoft.com", "admin.microsoft.com", "*.azure.net", "www.portal.azure.com", "microsoft.com"]
      name              = "Microsoft portals"
      source_addresses  = ["10.40.1.4", "10.20.100.5"]
      protocols {
        port = 443
        type = "Https"
      }
    }
    rule {
      destination_fqdn_tags = ["Office365.Common.Allow.Required", "Office365.Common.Default.Required", "Office365.Common.Default.NotRequired"]
      name                  = "Office365 Allowed"
      source_addresses      = ["10.40.1.4", "10.20.100.5"]
      protocols {
        port = 443
        type = "Https"
      }
    }
    rule {
      destination_fqdns = ["*.blob.core.windows.net", "enterpriseregistration.windows.net", "officecdn-microsoft-com.akamaized.net", "*.atp.azure.com", "www.login.microsoftonline.com"]
      name              = "MicrosoftDefender"
      source_addresses  = ["10.40.1.4", "10.20.100.5", "10.20.2.84"]
      protocols {
        port = 443
        type = "Https"
      }
    }
    rule {
      destination_fqdns = ["zest-mysqldb-paymentgateway-preprod-westeurope.mysql.database.azure.com"]
      name              = "zest-pprod-p2s-to-database"
      source_addresses  = ["200.188.0.0/24", "10.20.10.0/24"]
      protocols {
        port = 443
        type = "Https"
      }
    }
    rule {
      destination_fqdns = ["dev.mysql.com", "cdn.mysql.com", "aka.ms"]
      name              = "Zest-msq-rule"
      source_addresses  = ["10.20.100.5"]
      protocols {
        port = 443
        type = "Https"
      }
    }
    rule {
      destination_fqdns = ["objects.githubusercontent.com"]
      name              = "kubelogin-download-release"
      source_addresses  = ["10.20.100.5"]
      protocols {
        port = 443
        type = "Https"
      }
    }
    rule {
      destination_fqdns = ["spsproduks1.vssps.visualstudio.com", "*.visualstudio.com"]
      name              = "Azure DevOps-Allow"
      source_addresses  = ["10.20.100.5"]
      protocols {
        port = 443
        type = "Https"
      }
    }
    rule {
      destination_fqdns = ["*"]
      name              = "Server-update-allow"
      source_addresses  = ["10.20.100.5", "10.20.2.84"]
      protocols {
        port = 443
        type = "Https"
      }
      protocols {
        port = 80
        type = "Http"
      }
    }
    rule {
      destination_fqdns = ["*"]
      name              = "zone-allow"
      source_addresses  = ["10.20.50.4"]
      protocols {
        port = 443
        type = "Https"
      }
      protocols {
        port = 80
        type = "Http"
      }
    }
    rule {
      destination_fqdns = ["172.25.15.11"]
      name              = "mpgs-verve"
      source_addresses  = ["10.220.0.0/22", "10.240.0.0"]
      protocols {
        port = 443
        type = "Https"
      }
      protocols {
        port = 80
        type = "Http"
      }
    }
  }
  network_rule_collection {
    action   = "Allow"
    name     = "Zest-Network-Firewall-Rule-Collection"
    priority = 200
    rule {
      destination_addresses = ["10.240.0.0/16", "172.10.0.0/16", "10.220.0.0/16", "20.90.198.149", "20.108.198.23", "34.252.34.170"]
      destination_ports     = ["443", "3306"]
      name                  = "zest-hub-to-pprod"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["10.20.100.5", "200.188.0.0/24"]
    }
    rule {
      destination_addresses = ["10.40.3.4", "10.40.3.5"]
      destination_ports     = ["88", "389", "636", "9389", "3268", "3269", "53", "445", "464", "137"]
      name                  = "zest-jumpbox-to-dc"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["10.20.100.5"]
    }
    rule {
      destination_addresses = ["10.20.100.5"]
      destination_ports     = ["88", "389", "636", "9389", "3268", "3269", "53", "445", "464", "137"]
      name                  = "zest-dc-to-jumpbox"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["10.40.3.4", "10.40.3.5"]
    }
    rule {
      destination_addresses = ["196.6.103.118", "196.6.103.88", "196.6.103.206"]
      destination_ports     = ["443", "8001", "8086"]
      name                  = "Zest-NIBBS"
      protocols             = ["TCP"]
      source_addresses      = ["10.20.100.5", "10.240.6.4"]
    }
    rule {
      destination_addresses = ["10.20.20.4"]
      destination_ports     = ["443"]
      name                  = "zest-hub-workstation-to-firewall"
      protocols             = ["TCP"]
      source_addresses      = ["10.20.100.5"]
    }
    rule {
      destination_addresses = ["10.20.20.4"]
      destination_ports     = ["443"]
      name                  = "zest-aadds-management-workstation-to-firewall"
      protocols             = ["TCP"]
      source_addresses      = ["10.40.1.4"]
    }
    rule {
      destination_addresses = ["168.63.129.16", "10.20.2.84", "8.8.8.8"]
      destination_ports     = ["53"]
      name                  = "zest-dns-Conditional-forwarder"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["10.20.2.84", "168.63.129.1"]
    }
    rule {
      destination_addresses = ["155.93.97.182"]
      destination_ports     = ["5060", "80", "443"]
      name                  = "zest-inq"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["10.20.20.4"]
    }
    rule {
      destination_addresses = ["10.197.198.0/24", "10.197.199.0/24", "10.3.1.0/24", "52.97.147.178", "52.97.208.18", "153.3.1.0/24"]
      destination_ports     = ["587", "443", "22", "3389", "30304", "30305", "30003", "31000-31050", "80", "8583", "29001-29015", "3834-3841", "4422", "9090", "8140", "9999", "6888", "6885", "5601", "60606", "7050-7054", "4450-4457", "4889", "9541", "9542", "9584", "8051-8054"]
      name                  = "zest-zone-institution"
      protocols             = ["TCP", "UDP", "ICMP"]
      source_addresses      = ["10.20.20.4", "10.20.50.0/29"]
    }
    rule {
      destination_addresses = ["10.20.20.4", "10.20.50.0/29"]
      destination_ports     = ["443", "22", "3389", "30304", "30305", "30003", "31000-31050", "80", "8583", "29001-29015", "3834-3841", "4422", "9090", "8140", "9999", "6888", "6885", "5601", "60606", "7050-7054", "4450-4457", "4889", "9541", "9542", "9584", "8051-8054"]
      name                  = "Institution-zone-zest"
      protocols             = ["TCP", "UDP", "ICMP"]
      source_addresses      = ["10.197.198.0/24", "10.197.199.0/24", "10.3.1.0/24", "153.3.1.0/24"]
    }
    rule {
      destination_addresses = ["10.20.20.4"]
      destination_ports     = ["443"]
      name                  = "zest-zonevm-firewall"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["10.20.50.4"]
    }
    rule {
      destination_addresses = ["196.46.244.193", "172.24.4.21"]
      destination_ports     = ["443", "4443"]
      name                  = "zest-airtel"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["10.20.20.4", "10.20.40.0/29"]
    }
    rule {
      destination_addresses = ["41.203.65.10"]
      destination_ports     = ["443", "8913"]
      name                  = "zest-glo"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["10.20.20.4", "10.220.0.0/22"]
    }
    rule {
      destination_addresses = ["10.20.20.4", "10.220.0.0/22"]
      destination_ports     = ["443", "8913"]
      name                  = "glo-zest"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["41.203.65.10"]
    }
    rule {
      destination_addresses = ["10.20.20.4", "10.20.40.0/29"]
      destination_ports     = ["443", "4443"]
      name                  = "airtel-zest"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["196.46.244.193", "172.24.4.21"]
    }
    rule {
      destination_addresses = ["172.25.15.11/32"]
      destination_ports     = ["443"]
      name                  = "zest-mpgs-verve"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["10.220.0.0/22"]
    }
    rule {
      destination_addresses = ["10.220.0.0/22"]
      destination_ports     = ["443"]
      name                  = "mpgs-verve-zest"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["172.25.15.11/32"]
    }
    rule {
      destination_addresses = ["13.107.246.56", "20.0.97.213"]
      destination_ports     = ["443"]
      name                  = "sdk-allow"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["10.240.0.0/22", "10.220.0.0/22"]
    }
  }
}
resource "azurerm_firewall_policy_rule_collection_group" "res-9" {
  firewall_policy_id = azurerm_firewall_policy.res-5.id
  name               = "Zest-Production-rule-collection"
  priority           = 500
  application_rule_collection {
    action   = "Allow"
    name     = "Zest-aks-application-collection"
    priority = 300
    rule {
      destination_fqdns = ["*.azurewebsites.net", "ln1.sso.azurewebsites.windows.net", "checkip.amazonaws.com", "crl.godaddy.com", "ocsp.godaddy.com"]
      name              = "zest-JumpServer"
      source_addresses  = ["10.20.100.5"]
      protocols {
        port = 443
        type = "Https"
      }
    }
  }
  nat_rule_collection {
    action   = "Dnat"
    name     = "zest-dnat-rule"
    priority = 100
  }
}
resource "azurerm_local_network_gateway" "res-10" {
  address_space       = ["196.6.103.88/32", "196.6.103.206/32", "196.6.103.118/32", "196.6.103.10/32"]
  gateway_address     = "196.6.103.25"
  location            = "uksouth"
  name                = "Zest-NIBBS-local_network_gateway-uksouth"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_nat_gateway" "res-11" {
  location            = "uksouth"
  name                = "zest-NAT-prod-uksouth"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  zones = ["3"]
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_nat_gateway_public_ip_association" "res-12" {
  nat_gateway_id       = azurerm_nat_gateway.res-11.id
  public_ip_address_id = azurerm_public_ip.res-169.id
}
resource "azurerm_network_security_group" "res-13" {
  location            = "uksouth"
  name                = "nsg-AzureBastionSubnet"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_network_security_rule" "res-14" {
  access                      = "Allow"
  destination_address_prefix  = "AzureCloud"
  destination_port_range      = "443"
  direction                   = "Outbound"
  name                        = "AllowAzureCloudOutbound"
  network_security_group_name = "nsg-AzureBastionSubnet"
  priority                    = 110
  protocol                    = "Tcp"
  resource_group_name         = "zest-rg-hubNet-uksouth"
  source_address_prefix       = "*"
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-13
  ]
}
resource "azurerm_network_security_rule" "res-15" {
  access                      = "Allow"
  destination_address_prefix  = "*"
  destination_port_range      = "443"
  direction                   = "Inbound"
  name                        = "AllowAzureLoadBalancerInbound"
  network_security_group_name = "nsg-AzureBastionSubnet"
  priority                    = 140
  protocol                    = "Tcp"
  resource_group_name         = "zest-rg-hubNet-uksouth"
  source_address_prefix       = "AzureLoadBalancer"
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-13
  ]
}
resource "azurerm_network_security_rule" "res-16" {
  access                      = "Allow"
  destination_address_prefix  = "VirtualNetwork"
  destination_port_ranges     = ["5701", "8080"]
  direction                   = "Outbound"
  name                        = "AllowBastionCommunication"
  network_security_group_name = "nsg-AzureBastionSubnet"
  priority                    = 120
  protocol                    = "*"
  resource_group_name         = "zest-rg-hubNet-uksouth"
  source_address_prefix       = "VirtualNetwork"
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-13
  ]
}
resource "azurerm_network_security_rule" "res-17" {
  access                      = "Allow"
  destination_address_prefix  = "VirtualNetwork"
  destination_port_ranges     = ["5701", "8080"]
  direction                   = "Inbound"
  name                        = "AllowBastionHostCommunication"
  network_security_group_name = "nsg-AzureBastionSubnet"
  priority                    = 150
  protocol                    = "Tcp"
  resource_group_name         = "zest-rg-hubNet-uksouth"
  source_address_prefix       = "VirtualNetwork"
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-13
  ]
}
resource "azurerm_network_security_rule" "res-18" {
  access                      = "Allow"
  destination_address_prefix  = "*"
  destination_port_range      = "443"
  direction                   = "Inbound"
  name                        = "AllowGatewayManagerInbound"
  network_security_group_name = "nsg-AzureBastionSubnet"
  priority                    = 130
  protocol                    = "Tcp"
  resource_group_name         = "zest-rg-hubNet-uksouth"
  source_address_prefix       = "GatewayManager"
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-13
  ]
}
resource "azurerm_network_security_rule" "res-19" {
  access                      = "Allow"
  destination_address_prefix  = "Internet"
  destination_port_range      = "80"
  direction                   = "Outbound"
  name                        = "AllowGetSessionInformation"
  network_security_group_name = "nsg-AzureBastionSubnet"
  priority                    = 130
  protocol                    = "*"
  resource_group_name         = "zest-rg-hubNet-uksouth"
  source_address_prefix       = "*"
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-13
  ]
}
resource "azurerm_network_security_rule" "res-20" {
  access                       = "Allow"
  destination_address_prefixes = ["10.20.0.0/26", "20.90.83.36/32"]
  destination_port_range       = "443"
  direction                    = "Inbound"
  name                         = "AllowHttpsInbound"
  network_security_group_name  = "nsg-AzureBastionSubnet"
  priority                     = 120
  protocol                     = "Tcp"
  resource_group_name          = "zest-rg-hubNet-uksouth"
  source_address_prefix        = "Internet"
  source_port_range            = "*"
  depends_on = [
    azurerm_network_security_group.res-13
  ]
}
resource "azurerm_network_security_rule" "res-21" {
  access                      = "Allow"
  destination_address_prefix  = "VirtualNetwork"
  destination_port_ranges     = ["22", "3389"]
  direction                   = "Outbound"
  name                        = "AllowSshRDPOutbound"
  network_security_group_name = "nsg-AzureBastionSubnet"
  priority                    = 100
  protocol                    = "*"
  resource_group_name         = "zest-rg-hubNet-uksouth"
  source_address_prefix       = "*"
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-13
  ]
}
resource "azurerm_private_dns_zone" "res-22" {
  name                = "privatelink.adf.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-23" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.adf.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-22
  ]
}
resource "azurerm_private_dns_zone" "res-24" {
  name                = "privatelink.afs.azure.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-25" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.afs.azure.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-24
  ]
}
resource "azurerm_private_dns_zone" "res-26" {
  name                = "privatelink.agentsvc.azure-automation.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-27" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.agentsvc.azure-automation.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-26
  ]
}
resource "azurerm_private_dns_zone" "res-28" {
  name                = "privatelink.analysis.windows.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-29" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.analysis.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-28
  ]
}
resource "azurerm_private_dns_zone" "res-30" {
  name                = "privatelink.api.azureml.ms"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-31" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.api.azureml.ms"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-30
  ]
}
resource "azurerm_private_dns_zone" "res-32" {
  name                = "privatelink.azconfig.io"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-33" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.azconfig.io"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-32
  ]
}
resource "azurerm_private_dns_zone" "res-34" {
  name                = "privatelink.azure-api.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-35" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.azure-api.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-34
  ]
}
resource "azurerm_private_dns_zone" "res-36" {
  name                = "privatelink.azure-automation.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-37" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.azure-automation.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-36
  ]
}
resource "azurerm_private_dns_zone" "res-38" {
  name                = "privatelink.azure-devices-provisioning.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-39" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.azure-devices-provisioning.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-38
  ]
}
resource "azurerm_private_dns_zone" "res-40" {
  name                = "privatelink.azure-devices.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-41" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.azure-devices.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-40
  ]
}
resource "azurerm_private_dns_zone" "res-42" {
  name                = "privatelink.azurecr.io"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-43" {
  name                  = "hub-to-acr-prod"
  private_dns_zone_name = "privatelink.azurecr.io"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = "/subscriptions/af0bb76d-46c7-4077-ac3a-e5b4e563d82f/resourceGroups/zest-rg-aks-prod-uksouth/providers/Microsoft.Network/virtualNetworks/vnet-zest-pg-prod"
  depends_on = [
    azurerm_private_dns_zone.res-42
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-44" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.azurecr.io"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-42
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-45" {
  name                  = "vnet-dnscr-zpay-prod-uksouth"
  private_dns_zone_name = "privatelink.azurecr.io"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = "/subscriptions/af0bb76d-46c7-4077-ac3a-e5b4e563d82f/resourceGroups/zest-rg-zpay-prod-uksouth/providers/Microsoft.Network/virtualNetworks/vnet-zpay-prod-uksouth"
  depends_on = [
    azurerm_private_dns_zone.res-42
  ]
}
resource "azurerm_private_dns_zone" "res-46" {
  name                = "privatelink.azurehdinsight.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-47" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.azurehdinsight.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-46
  ]
}
resource "azurerm_private_dns_zone" "res-48" {
  name                = "privatelink.azurehealthcareapis.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-49" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.azurehealthcareapis.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-48
  ]
}
resource "azurerm_private_dns_zone" "res-50" {
  name                = "privatelink.azurestaticapps.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-51" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.azurestaticapps.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-50
  ]
}
resource "azurerm_private_dns_zone" "res-52" {
  name                = "privatelink.azuresynapse.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-53" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.azuresynapse.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-52
  ]
}
resource "azurerm_private_dns_zone" "res-54" {
  name                = "privatelink.azurewebsites.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-55" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.azurewebsites.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-54
  ]
}
resource "azurerm_private_dns_zone" "res-56" {
  name                = "privatelink.batch.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-57" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.batch.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-56
  ]
}
resource "azurerm_private_dns_zone" "res-58" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-59" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.blob.core.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-58
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-60" {
  name                  = "link-prodvnet"
  private_dns_zone_name = "privatelink.blob.core.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = "/subscriptions/af0bb76d-46c7-4077-ac3a-e5b4e563d82f/resourceGroups/zest-rg-aks-prod-uksouth/providers/Microsoft.Network/virtualNetworks/vnet-zest-pg-prod"
  depends_on = [
    azurerm_private_dns_zone.res-58
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-61" {
  name                  = "onlinenetwork-vnet-link"
  private_dns_zone_name = "privatelink.blob.core.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = "/subscriptions/4056bace-531c-40d8-a6f4-d246479fc9a9/resourceGroups/zest-rg-website-prod-uksouth/providers/Microsoft.Network/virtualNetworks/zest-onlineNetwork-prod-uksouth"
  depends_on = [
    azurerm_private_dns_zone.res-58
  ]
}
resource "azurerm_private_dns_zone" "res-62" {
  name                = "privatelink.cassandra.cosmos.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-63" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.cassandra.cosmos.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-62
  ]
}
resource "azurerm_private_dns_zone" "res-64" {
  name                = "privatelink.cognitiveservices.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-65" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.cognitiveservices.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-64
  ]
}
resource "azurerm_private_dns_zone" "res-66" {
  name                = "privatelink.database.windows.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-67" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.database.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-66
  ]
}
resource "azurerm_private_dns_zone" "res-68" {
  name                = "privatelink.datafactory.azure.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-69" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.datafactory.azure.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-68
  ]
}
resource "azurerm_private_dns_zone" "res-70" {
  name                = "privatelink.dev.azuresynapse.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-71" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.dev.azuresynapse.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-70
  ]
}
resource "azurerm_private_dns_zone" "res-72" {
  name                = "privatelink.dfs.core.windows.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-73" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.dfs.core.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-72
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-74" {
  name                  = "onlineNetworkProd_Link"
  private_dns_zone_name = "privatelink.dfs.core.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = "/subscriptions/4056bace-531c-40d8-a6f4-d246479fc9a9/resourceGroups/zest-rg-website-prod-uksouth/providers/Microsoft.Network/virtualNetworks/zest-onlineNetwork-prod-uksouth"
  depends_on = [
    azurerm_private_dns_zone.res-72
  ]
}
resource "azurerm_private_dns_zone" "res-75" {
  name                = "privatelink.dicom.azurehealthcareapis.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-76" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.dicom.azurehealthcareapis.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-75
  ]
}
resource "azurerm_private_dns_zone" "res-77" {
  name                = "privatelink.digitaltwins.azure.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-78" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.digitaltwins.azure.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-77
  ]
}
resource "azurerm_private_dns_zone" "res-79" {
  name                = "privatelink.directline.botframework.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-80" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.directline.botframework.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-79
  ]
}
resource "azurerm_private_dns_zone" "res-81" {
  name                = "privatelink.documents.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-82" {
  name                  = "Zest-OnlinNetworkProdVNet-Link"
  private_dns_zone_name = "privatelink.documents.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = "/subscriptions/4056bace-531c-40d8-a6f4-d246479fc9a9/resourceGroups/zest-rg-website-prod-uksouth/providers/Microsoft.Network/virtualNetworks/zest-onlineNetwork-prod-uksouth"
  depends_on = [
    azurerm_private_dns_zone.res-81
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-83" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.documents.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-81
  ]
}
resource "azurerm_private_dns_zone" "res-84" {
  name                = "privatelink.eventgrid.azure.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-85" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.eventgrid.azure.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-84
  ]
}
resource "azurerm_private_dns_zone" "res-86" {
  name                = "privatelink.file.core.windows.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-87" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.file.core.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-86
  ]
}
resource "azurerm_private_dns_zone" "res-88" {
  name                = "privatelink.gremlin.cosmos.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-89" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.gremlin.cosmos.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-88
  ]
}
resource "azurerm_private_dns_zone" "res-90" {
  name                = "privatelink.guestconfiguration.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-91" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.guestconfiguration.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-90
  ]
}
resource "azurerm_private_dns_zone" "res-92" {
  name                = "privatelink.his.arc.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-93" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.his.arc.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-92
  ]
}
resource "azurerm_private_dns_zone" "res-94" {
  name                = "privatelink.kubernetesconfiguration.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-95" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.kubernetesconfiguration.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-94
  ]
}
resource "azurerm_private_dns_zone" "res-96" {
  name                = "privatelink.managedhsm.azure.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-97" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.managedhsm.azure.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-96
  ]
}
resource "azurerm_private_dns_zone" "res-98" {
  name                = "privatelink.mariadb.database.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-99" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.mariadb.database.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-98
  ]
}
resource "azurerm_private_dns_zone" "res-100" {
  name                = "privatelink.media.azure.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-101" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.media.azure.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-100
  ]
}
resource "azurerm_private_dns_zone" "res-102" {
  name                = "privatelink.mongo.cosmos.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-103" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.mongo.cosmos.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-102
  ]
}
resource "azurerm_private_dns_zone" "res-104" {
  name                = "privatelink.monitor.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-105" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.monitor.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-104
  ]
}
resource "azurerm_private_dns_zone" "res-106" {
  name                = "privatelink.mysql.database.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-107" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.mysql.database.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-106
  ]
}
resource "azurerm_private_dns_zone" "res-108" {
  name                = "privatelink.notebooks.azure.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-109" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.notebooks.azure.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-108
  ]
}
resource "azurerm_private_dns_zone" "res-110" {
  name                = "privatelink.ods.opinsights.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-111" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.ods.opinsights.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-110
  ]
}
resource "azurerm_private_dns_zone" "res-112" {
  name                = "privatelink.oms.opinsights.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-113" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.oms.opinsights.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-112
  ]
}
resource "azurerm_private_dns_zone" "res-114" {
  name                = "privatelink.openai.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-115" {
  name                  = "h46u2bepcih6i"
  private_dns_zone_name = "privatelink.openai.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = "/subscriptions/4056bace-531c-40d8-a6f4-d246479fc9a9/resourceGroups/zest-rg-website-prod-uksouth/providers/Microsoft.Network/virtualNetworks/zest-onlineNetwork-prod-uksouth"
  depends_on = [
    azurerm_private_dns_zone.res-114
  ]
}
resource "azurerm_private_dns_zone" "res-116" {
  name                = "privatelink.pbidedicated.windows.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-117" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.pbidedicated.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-116
  ]
}
resource "azurerm_private_dns_zone" "res-118" {
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-119" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.postgres.database.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-118
  ]
}
resource "azurerm_private_dns_zone" "res-120" {
  name                = "privatelink.prod.migration.windowsazure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-121" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.prod.migration.windowsazure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-120
  ]
}
resource "azurerm_private_dns_zone" "res-122" {
  name                = "privatelink.purview.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-123" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.purview.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-122
  ]
}
resource "azurerm_private_dns_zone" "res-124" {
  name                = "privatelink.purviewstudio.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-125" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.purviewstudio.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-124
  ]
}
resource "azurerm_private_dns_zone" "res-126" {
  name                = "privatelink.queue.core.windows.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-127" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.queue.core.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-126
  ]
}
resource "azurerm_private_dns_zone" "res-128" {
  name                = "privatelink.redis.cache.windows.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-129" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.redis.cache.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-128
  ]
}
resource "azurerm_private_dns_zone" "res-130" {
  name                = "privatelink.redisenterprise.cache.azure.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-131" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.redisenterprise.cache.azure.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-130
  ]
}
resource "azurerm_private_dns_zone" "res-132" {
  name                = "privatelink.search.windows.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-133" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.search.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-132
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-134" {
  name                  = "onlineNetwork-VNet-Link"
  private_dns_zone_name = "privatelink.search.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = "/subscriptions/4056bace-531c-40d8-a6f4-d246479fc9a9/resourceGroups/zest-rg-website-prod-uksouth/providers/Microsoft.Network/virtualNetworks/zest-onlineNetwork-prod-uksouth"
  depends_on = [
    azurerm_private_dns_zone.res-132
  ]
}
resource "azurerm_private_dns_zone" "res-135" {
  name                = "privatelink.service.signalr.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-136" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.service.signalr.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-135
  ]
}
resource "azurerm_private_dns_zone" "res-137" {
  name                = "privatelink.servicebus.windows.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-138" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.servicebus.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-137
  ]
}
resource "azurerm_private_dns_zone" "res-139" {
  name                = "privatelink.siterecovery.windowsazure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-140" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.siterecovery.windowsazure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-139
  ]
}
resource "azurerm_private_dns_zone" "res-141" {
  name                = "privatelink.sql.azuresynapse.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-142" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.sql.azuresynapse.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-141
  ]
}
resource "azurerm_private_dns_zone" "res-143" {
  name                = "privatelink.table.core.windows.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-144" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.table.core.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-143
  ]
}
resource "azurerm_private_dns_zone" "res-145" {
  name                = "privatelink.table.cosmos.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-146" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.table.cosmos.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-145
  ]
}
resource "azurerm_private_dns_zone" "res-147" {
  name                = "privatelink.tip1.powerquery.microsoft.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-148" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.tip1.powerquery.microsoft.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-147
  ]
}
resource "azurerm_private_dns_zone" "res-149" {
  name                = "privatelink.token.botframework.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-150" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.token.botframework.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-149
  ]
}
resource "azurerm_private_dns_zone" "res-151" {
  name                = "privatelink.uks.backup.windowsazure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-152" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.uks.backup.windowsazure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-151
  ]
}
resource "azurerm_private_dns_zone" "res-153" {
  name                = "privatelink.uksouth.azmk8s.io"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-154" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.uksouth.azmk8s.io"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-153
  ]
}
resource "azurerm_private_dns_zone" "res-155" {
  name                = "privatelink.uksouth.batch.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-156" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.uksouth.batch.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-155
  ]
}
resource "azurerm_private_dns_zone" "res-157" {
  name                = "privatelink.uksouth.kusto.windows.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-158" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.uksouth.kusto.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-157
  ]
}
resource "azurerm_private_dns_zone" "res-159" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-160" {
  name                  = "hub-to-kv-prod"
  private_dns_zone_name = "privatelink.vaultcore.azure.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = "/subscriptions/af0bb76d-46c7-4077-ac3a-e5b4e563d82f/resourceGroups/zest-rg-aks-prod-uksouth/providers/Microsoft.Network/virtualNetworks/vnet-zest-pg-prod"
  depends_on = [
    azurerm_private_dns_zone.res-159
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-161" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.vaultcore.azure.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-159
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-162" {
  name                  = "vnet-dnscr-zpay-prod-uksouth"
  private_dns_zone_name = "privatelink.vaultcore.azure.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = "/subscriptions/af0bb76d-46c7-4077-ac3a-e5b4e563d82f/resourceGroups/zest-rg-zpay-prod-uksouth/providers/Microsoft.Network/virtualNetworks/vnet-zpay-prod-uksouth"
  depends_on = [
    azurerm_private_dns_zone.res-159
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-163" {
  name                  = "zest-hub-to-identity"
  private_dns_zone_name = "privatelink.vaultcore.azure.net"
  registration_enabled  = true
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = "/subscriptions/dad83dc5-8e8d-4283-b35a-450841af771b/resourceGroups/zest-identity-rg-uksouth/providers/Microsoft.Network/virtualNetworks/zest-identity-vnet-uksouth"
  depends_on = [
    azurerm_private_dns_zone.res-159
  ]
}
resource "azurerm_private_dns_zone" "res-164" {
  name                = "privatelink.web.core.windows.net"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-165" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.web.core.windows.net"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-164
  ]
}
resource "azurerm_private_dns_zone" "res-166" {
  name                = "privatelink.webpubsub.azure.com"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-167" {
  name                  = "link-cqivlsobm4mbk"
  private_dns_zone_name = "privatelink.webpubsub.azure.com"
  resource_group_name   = "zest-rg-hubNet-uksouth"
  virtual_network_id    = azurerm_virtual_network.res-190.id
  depends_on = [
    azurerm_private_dns_zone.res-166
  ]
}
resource "azurerm_private_endpoint" "res-168" {
  custom_network_interface_name = "appgw-connectivity-pe-nic"
  location                      = "uksouth"
  name                          = "appgw-connectivity-pe"
  resource_group_name           = "zest-rg-hubNet-uksouth"
  subnet_id                     = azurerm_subnet.res-202.id
  tags = {
    Application = "Shared"
  }
  private_service_connection {
    is_manual_connection           = false
    name                           = "appgw-connectivity-pe"
    private_connection_resource_id = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-connectivity-rg-uksouth/providers/Microsoft.Network/applicationGateways/zest-appg-connectivity-prod"
    subresource_names              = ["appGwPublicFrontendIpIPv4"]
  }
}
resource "azurerm_public_ip" "res-169" {
  allocation_method   = "Static"
  location            = "uksouth"
  name                = "zest-NAT-pip-prod"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  zones = ["3"]
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_public_ip" "res-170" {
  allocation_method   = "Static"
  location            = "uksouth"
  name                = "zest-Vpn-Gateway-PublicIp"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_public_ip" "res-171" {
  allocation_method   = "Static"
  location            = "uksouth"
  name                = "zest-azfw-uksouth-PublicIp"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  zones = ["1", "2", "3"]
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_public_ip" "res-172" {
  allocation_method   = "Static"
  location            = "uksouth"
  name                = "zest-azfw-uksouth-PublicIp2"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  zones = ["1", "2", "3"]
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_public_ip" "res-173" {
  allocation_method   = "Static"
  location            = "uksouth"
  name                = "zest-bastion-PublicIp"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_route_table" "res-174" {
  location            = "uksouth"
  name                = "TEST"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_route" "res-175" {
  address_prefix      = "0.0.0.0/0"
  name                = "Default-To-Internet"
  next_hop_type       = "Internet"
  resource_group_name = "zest-rg-hubNet-uksouth"
  route_table_name    = "TEST"
  depends_on = [
    azurerm_route_table.res-174
  ]
}
resource "azurerm_route" "res-176" {
  address_prefix         = "196.6.103.247/32"
  name                   = "NIBBS-via-P2S"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-rg-hubNet-uksouth"
  route_table_name       = "TEST"
  depends_on = [
    azurerm_route_table.res-174
  ]
}
resource "azurerm_route_table" "res-177" {
  location            = "uksouth"
  name                = "zest-hub-routetable"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_route" "res-178" {
  address_prefix         = "196.6.103.10/32"
  name                   = "Zest-hub-to-NIBBS-test"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-rg-hubNet-uksouth"
  route_table_name       = "zest-hub-routetable"
  depends_on = [
    azurerm_route_table.res-177
  ]
}
resource "azurerm_route" "res-179" {
  address_prefix      = "40.83.235.53/32"
  name                = "windowsupdate"
  next_hop_type       = "Internet"
  resource_group_name = "zest-rg-hubNet-uksouth"
  route_table_name    = "zest-hub-routetable"
  depends_on = [
    azurerm_route_table.res-177
  ]
}
resource "azurerm_route" "res-180" {
  address_prefix      = "20.118.99.224/32"
  name                = "windowsupdate2"
  next_hop_type       = "Internet"
  resource_group_name = "zest-rg-hubNet-uksouth"
  route_table_name    = "zest-hub-routetable"
  depends_on = [
    azurerm_route_table.res-177
  ]
}
resource "azurerm_route" "res-181" {
  address_prefix         = "10.40.1.0/26"
  name                   = "zesl-routetoidentity"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-rg-hubNet-uksouth"
  route_table_name       = "zest-hub-routetable"
  depends_on = [
    azurerm_route_table.res-177
  ]
}
resource "azurerm_route" "res-182" {
  address_prefix         = "155.93.97.182/32"
  name                   = "zest-hub-inq"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-rg-hubNet-uksouth"
  route_table_name       = "zest-hub-routetable"
  depends_on = [
    azurerm_route_table.res-177
  ]
}
resource "azurerm_route" "res-183" {
  address_prefix         = "0.0.0.0/0"
  name                   = "zest-hub-outbound"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-rg-hubNet-uksouth"
  route_table_name       = "zest-hub-routetable"
  depends_on = [
    azurerm_route_table.res-177
  ]
}
resource "azurerm_route" "res-184" {
  address_prefix         = "172.10.0.0/16"
  name                   = "zest-hub-to-aks"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-rg-hubNet-uksouth"
  route_table_name       = "zest-hub-routetable"
  depends_on = [
    azurerm_route_table.res-177
  ]
}
resource "azurerm_route" "res-185" {
  address_prefix         = "10.240.100.0/24"
  name                   = "zest-hub-to-preprod-podset"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-rg-hubNet-uksouth"
  route_table_name       = "zest-hub-routetable"
  depends_on = [
    azurerm_route_table.res-177
  ]
}
resource "azurerm_route" "res-186" {
  address_prefix         = "10.240.0.0/22"
  name                   = "zest-hub-to-prerod"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-rg-hubNet-uksouth"
  route_table_name       = "zest-hub-routetable"
  depends_on = [
    azurerm_route_table.res-177
  ]
}
resource "azurerm_virtual_network_gateway" "res-187" {
  location            = "uksouth"
  name                = "zest-Vpn-Gateway"
  resource_group_name = "zest-rg-hubNet-uksouth"
  sku                 = "VpnGw3"
  tags = {
    Application = "Shared"
  }
  type = "Vpn"
  custom_route {
    address_prefixes = ["155.93.97.182/32"]
  }
  ip_configuration {
    public_ip_address_id = azurerm_public_ip.res-170.id
    subnet_id            = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworks/zest-hub-uksouth/subnets/GatewaySubnet"
  }
  vpn_client_configuration {
    aad_audience  = "41b23e61-6c1e-4545-b367-cd054e0ed4b4"
    aad_issuer    = "https://sts.windows.net/c484c871-957b-40c4-9ca1-01709e73aea5/"
    aad_tenant    = "https://login.microsoftonline.com/c484c871-957b-40c4-9ca1-01709e73aea5/"
    address_space = ["200.188.0.0/24"]
  }
  depends_on = [
    # One of azurerm_subnet.res-196,azurerm_subnet_route_table_association.res-197 (can't auto-resolve as their ids are identical)
  ]
}
resource "azurerm_virtual_network_gateway_nat_rule" "res-188" {
  ip_configuration_id        = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworkGateways/zest-Vpn-Gateway/ipConfigurations/vnetGatewayConfig"
  name                       = "zest-mpgs-verve"
  resource_group_name        = "zest-rg-hubNet-uksouth"
  type                       = "Dynamic"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.res-187.id
  external_mapping {
    address_space = "192.168.255.1/32"
  }
  internal_mapping {
    address_space = "10.220.0.0/22"
  }
}
resource "azurerm_virtual_network_gateway_nat_rule" "res-189" {
  name                       = "zest-zone-vm"
  resource_group_name        = "zest-rg-hubNet-uksouth"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.res-187.id
  external_mapping {
    address_space = "10.197.199.145/32"
  }
  internal_mapping {
    address_space = "10.20.50.4/32"
  }
}
resource "azurerm_virtual_network" "res-190" {
  address_space       = ["10.20.0.0/16"]
  location            = "uksouth"
  name                = "zest-hub-uksouth"
  resource_group_name = "zest-rg-hubNet-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_subnet" "res-191" {
  address_prefixes     = ["10.20.30.0/24"]
  name                 = "ApplicationGatewaySubnet"
  resource_group_name  = "zest-rg-hubNet-uksouth"
  service_endpoints    = ["Microsoft.Web"]
  virtual_network_name = "zest-hub-uksouth"
  depends_on = [
    azurerm_virtual_network.res-190
  ]
}
resource "azurerm_subnet" "res-192" {
  address_prefixes     = ["10.20.0.0/26"]
  name                 = "AzureBastionSubnet"
  resource_group_name  = "zest-rg-hubNet-uksouth"
  virtual_network_name = "zest-hub-uksouth"
  depends_on = [
    azurerm_virtual_network.res-190
  ]
}
resource "azurerm_subnet_network_security_group_association" "res-193" {
  network_security_group_id = azurerm_network_security_group.res-13.id
  subnet_id                 = azurerm_subnet.res-192.id
}
resource "azurerm_subnet" "res-194" {
  address_prefixes     = ["10.20.20.0/26"]
  name                 = "AzureFirewallSubnet"
  resource_group_name  = "zest-rg-hubNet-uksouth"
  virtual_network_name = "zest-hub-uksouth"
  depends_on = [
    azurerm_virtual_network.res-190
  ]
}
resource "azurerm_subnet_nat_gateway_association" "res-195" {
  nat_gateway_id = azurerm_nat_gateway.res-11.id
  subnet_id      = azurerm_subnet.res-194.id
}
resource "azurerm_subnet" "res-196" {
  address_prefixes     = ["10.20.10.0/24"]
  name                 = "GatewaySubnet"
  resource_group_name  = "zest-rg-hubNet-uksouth"
  service_endpoints    = ["Microsoft.KeyVault", "Microsoft.Web"]
  virtual_network_name = "zest-hub-uksouth"
  depends_on = [
    azurerm_virtual_network.res-190
  ]
}
resource "azurerm_subnet_route_table_association" "res-197" {
  route_table_id = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-connectivity-rg-uksouth/providers/Microsoft.Network/routeTables/zest-hub-vpngateway"
  subnet_id      = azurerm_subnet.res-196.id
}
resource "azurerm_subnet" "res-198" {
  address_prefixes     = ["10.20.11.0/28"]
  name                 = "PrivateLinkIntegration"
  resource_group_name  = "zest-rg-hubNet-uksouth"
  virtual_network_name = "zest-hub-uksouth"
  delegation {
    name = "Microsoft.Web.serverFarms"
    service_delegation {
      actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
      name    = "Microsoft.Web/serverFarms"
    }
  }
  depends_on = [
    azurerm_virtual_network.res-190
  ]
}
resource "azurerm_subnet" "res-199" {
  address_prefixes     = ["10.20.2.0/29"]
  name                 = "SelfHostedAgentSubnet"
  resource_group_name  = "zest-rg-hubNet-uksouth"
  virtual_network_name = "zest-hub-uksouth"
  depends_on = [
    azurerm_virtual_network.res-190
  ]
}
resource "azurerm_subnet" "res-200" {
  address_prefixes     = ["10.20.100.0/26"]
  name                 = "Zest-connectivity-jumpbox-subnet"
  resource_group_name  = "zest-rg-hubNet-uksouth"
  service_endpoints    = ["Microsoft.Web"]
  virtual_network_name = "zest-hub-uksouth"
  depends_on = [
    azurerm_virtual_network.res-190
  ]
}
resource "azurerm_subnet_route_table_association" "res-201" {
  route_table_id = azurerm_route_table.res-177.id
  subnet_id      = azurerm_subnet.res-200.id
}
resource "azurerm_subnet" "res-202" {
  address_prefixes                              = ["10.20.1.0/24"]
  name                                          = "appgw-pe"
  private_link_service_network_policies_enabled = false
  resource_group_name                           = "zest-rg-hubNet-uksouth"
  virtual_network_name                          = "zest-hub-uksouth"
  depends_on = [
    azurerm_virtual_network.res-190
  ]
}
resource "azurerm_subnet" "res-203" {
  address_prefixes     = ["10.20.40.0/29"]
  name                 = "zest-airtel-subnet"
  resource_group_name  = "zest-rg-hubNet-uksouth"
  service_endpoints    = ["Microsoft.Sql"]
  virtual_network_name = "zest-hub-uksouth"
  depends_on = [
    azurerm_virtual_network.res-190
  ]
}
resource "azurerm_subnet" "res-204" {
  address_prefixes     = ["10.20.2.80/29"]
  name                 = "zest-dns-server"
  resource_group_name  = "zest-rg-hubNet-uksouth"
  virtual_network_name = "zest-hub-uksouth"
  depends_on = [
    azurerm_virtual_network.res-190
  ]
}
resource "azurerm_subnet_network_security_group_association" "res-205" {
  network_security_group_id = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-DNS-forwarder/providers/Microsoft.Network/networkSecurityGroups/zest-nsg-dnsforwarder-uksouth"
  subnet_id                 = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworks/zest-hub-uksouth/subnets/zest-dns-server"
  depends_on = [
    azurerm_subnet.res-204
    # One of azurerm_subnet.res-204,azurerm_subnet_route_table_association.res-206 (can't auto-resolve as their ids are identical)
  ]
}
resource "azurerm_subnet_route_table_association" "res-206" {
  route_table_id = azurerm_route_table.res-177.id
  subnet_id      = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworks/zest-hub-uksouth/subnets/zest-dns-server"
  depends_on = [
    azurerm_subnet.res-204
    # One of azurerm_subnet.res-204,azurerm_subnet_network_security_group_association.res-205 (can't auto-resolve as their ids are identical)
  ]
}
resource "azurerm_subnet" "res-207" {
  address_prefixes     = ["10.20.50.0/29"]
  name                 = "zest-zone-subnet"
  resource_group_name  = "zest-rg-hubNet-uksouth"
  service_endpoints    = ["Microsoft.Sql"]
  virtual_network_name = "zest-hub-uksouth"
  depends_on = [
    azurerm_virtual_network.res-190
  ]
}
resource "azurerm_subnet_route_table_association" "res-208" {
  route_table_id = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-connectivity-rg-uksouth/providers/Microsoft.Network/routeTables/zest-zone"
  subnet_id      = azurerm_subnet.res-207.id
}
resource "azurerm_virtual_network_peering" "res-209" {
  allow_forwarded_traffic   = true
  allow_gateway_transit     = true
  name                      = "hub-vnet-to-marketplace-prod-vnet"
  remote_virtual_network_id = "/subscriptions/af0bb76d-46c7-4077-ac3a-e5b4e563d82f/resourceGroups/zest-rg-mktp-prod-uksouth/providers/Microsoft.Network/virtualNetworks/zest-vnet-mktplace-prod-uksouth"
  resource_group_name       = "zest-rg-hubNet-uksouth"
  virtual_network_name      = "zest-hub-uksouth"
  depends_on = [
    azurerm_virtual_network.res-190
  ]
}
resource "azurerm_virtual_network_peering" "res-210" {
  allow_forwarded_traffic   = true
  allow_gateway_transit     = true
  name                      = "peer-hub-to-aks-pg-prod"
  remote_virtual_network_id = "/subscriptions/af0bb76d-46c7-4077-ac3a-e5b4e563d82f/resourceGroups/zest-rg-aks-prod-uksouth/providers/Microsoft.Network/virtualNetworks/vnet-zest-pg-prod"
  resource_group_name       = "zest-rg-hubNet-uksouth"
  virtual_network_name      = "zest-hub-uksouth"
  depends_on = [
    azurerm_virtual_network.res-190
  ]
}
resource "azurerm_virtual_network_peering" "res-211" {
  allow_forwarded_traffic   = true
  allow_gateway_transit     = true
  name                      = "peering-from-hub-vnet-to-zpay-vnet"
  remote_virtual_network_id = "/subscriptions/af0bb76d-46c7-4077-ac3a-e5b4e563d82f/resourceGroups/zest-rg-zpay-prod-uksouth/providers/Microsoft.Network/virtualNetworks/vnet-zpay-prod-uksouth"
  resource_group_name       = "zest-rg-hubNet-uksouth"
  virtual_network_name      = "zest-hub-uksouth"
  depends_on = [
    azurerm_virtual_network.res-190
  ]
}
resource "azurerm_virtual_network_peering" "res-212" {
  allow_forwarded_traffic   = true
  allow_gateway_transit     = true
  name                      = "zest-peered-hub-to-identity"
  remote_virtual_network_id = "/subscriptions/dad83dc5-8e8d-4283-b35a-450841af771b/resourceGroups/zest-identity-rg-uksouth/providers/Microsoft.Network/virtualNetworks/zest-identity-vnet-uksouth"
  resource_group_name       = "zest-rg-hubNet-uksouth"
  virtual_network_name      = "zest-hub-uksouth"
  depends_on = [
    azurerm_virtual_network.res-190
  ]
}
resource "azurerm_storage_account" "res-213" {
  account_kind                    = "Storage"
  account_replication_type        = "LRS"
  account_tier                    = "Standard"
  allow_nested_items_to_be_public = false
  location                        = "uksouth"
  name                            = "nsgconnectivitytest"
  resource_group_name             = "zest-rg-hubNet-uksouth"
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_storage_container" "res-215" {
  name               = "glo"
  storage_account_id = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Storage/storageAccounts/nsgconnectivitytest"
  depends_on = [
    # One of azurerm_storage_account.res-213,azurerm_storage_account_queue_properties.res-218 (can't auto-resolve as their ids are identical)
  ]
}
resource "azurerm_storage_container" "res-216" {
  name               = "zone"
  storage_account_id = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Storage/storageAccounts/nsgconnectivitytest"
  depends_on = [
    # One of azurerm_storage_account.res-213,azurerm_storage_account_queue_properties.res-218 (can't auto-resolve as their ids are identical)
  ]
}
resource "azurerm_storage_account_queue_properties" "res-218" {
  storage_account_id = azurerm_storage_account.res-213.id
  hour_metrics {
    include_apis          = true
    retention_policy_days = 7
    version               = "1.0"
  }
  logging {
    delete  = false
    read    = false
    version = "1.0"
    write   = false
  }
  minute_metrics {
    version = "1.0"
  }
}
resource "azurerm_monitor_action_group" "res-220" {
  name                = "Zest-Connectivity-IDS_IPS-ActionGroup"
  resource_group_name = "zest-rg-hubNet-uksouth"
  short_name          = "Zest-Connect"
  tags = {
    Application = "Shared"
    Environment = "Production-Connectivity"
    name        = "IDSIPS"
  }
  email_receiver {
    email_address = "cybersecurity@zestpayment.com"
    name          = "zest hub firewall IDS-IPS_-EmailAction-"
  }
  depends_on = [
    azurerm_resource_group.res-0
  ]
}
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "res-221" {
  description          = "zest-hub-Critical-firewall-IDSIPS"
  display_name         = "zest-hub-Critical-firewall-IDSIPS"
  evaluation_frequency = "PT5M"
  location             = "uksouth"
  name                 = "zest-hub-Critical-firewall-IDSIPS"
  resource_group_name  = "zest-rg-hubNet-uksouth"
  scopes               = [azurerm_firewall.res-2.id]
  severity             = 0
  tags = {
    Application = "Shared"
  }
  target_resource_types = ["Microsoft.Network/azureFirewalls"]
  window_duration       = "PT5M"
  action {
    action_groups = ["/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourcegroups/zest-rg-hubnet-uksouth/providers/microsoft.insights/actiongroups/zest-connectivity-ids_ips-actiongroup"]
  }
  criteria {
    operator                = "GreaterThan"
    query                   = "AzureDiagnostics\n| where ResourceType == \"AZUREFIREWALLS\"\n| where OperationName == \"AzureFirewallIDSLog\"\n\n"
    threshold               = 0
    time_aggregation_method = "Count"
    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }
}
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "res-222" {
  description          = "zest-hub-Error-firewall-IDSIPS"
  display_name         = "zest-hub-Error-firewall-IDSIPS"
  evaluation_frequency = "PT5M"
  location             = "uksouth"
  name                 = "zest-hub-Error-firewall-IDSIPS"
  resource_group_name  = "zest-rg-hubNet-uksouth"
  scopes               = [azurerm_firewall.res-2.id]
  severity             = 1
  tags = {
    Application = "Shared"
  }
  target_resource_types = ["Microsoft.Network/azureFirewalls"]
  window_duration       = "PT5M"
  action {
    action_groups = ["/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourcegroups/zest-rg-hubnet-uksouth/providers/microsoft.insights/actiongroups/zest-connectivity-ids_ips-actiongroup"]
  }
  criteria {
    operator                = "GreaterThan"
    query                   = "AzureDiagnostics\n| where ResourceType == \"AZUREFIREWALLS\"\n| where OperationName == \"AzureFirewallIDSLog\"\n\n"
    threshold               = 0
    time_aggregation_method = "Count"
    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }
}
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "res-223" {
  description          = "zest-hub-firewall-IDSIPS"
  display_name         = "zest-hub-firewall-IDSIPS"
  evaluation_frequency = "PT5M"
  location             = "uksouth"
  name                 = "zest-hub-firewall-IDSIPS"
  resource_group_name  = "zest-rg-hubNet-uksouth"
  scopes               = [azurerm_firewall.res-2.id]
  severity             = 2
  tags = {
    Application = "Shared"
    name        = "firewall-ids-ips-alertrule"
  }
  target_resource_types = ["Microsoft.Network/azureFirewalls"]
  window_duration       = "PT5M"
  action {
    action_groups = ["/subscriptions/6F618054-1B40-45BA-A085-4AAF9C0D8337/resourceGroups/zest-rg-hubNet-uksouth/providers/microsoft.insights/actionGroups/Zest-Connectivity-IDS_IPS-ActionGroup"]
  }
  criteria {
    operator                = "GreaterThan"
    query                   = "AzureDiagnostics\n| where ResourceType == \"AZUREFIREWALLS\"\n| where OperationName == \"AzureFirewallIDSLog\"\n"
    threshold               = 3
    time_aggregation_method = "Count"
    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }
}
resource "azurerm_private_dns_a_record" "res-234" {
  name                = "crzestpgprodtyafo6nz4nxey"
  records             = ["10.220.4.6"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  tags = {
    creator = "created by private endpoint pl-acr-zest-pg-prod with resource guid 58cff892-2449-42e4-b24b-19bee8a65513"
  }
  ttl       = 10
  zone_name = "privatelink.azurecr.io"
  depends_on = [
    azurerm_private_dns_zone.res-42
  ]
}
resource "azurerm_private_dns_a_record" "res-235" {
  name                = "crzestpgprodtyafo6nz4nxey.uksouth.data"
  records             = ["10.220.4.5"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  tags = {
    creator = "created by private endpoint pl-acr-zest-pg-prod with resource guid 58cff892-2449-42e4-b24b-19bee8a65513"
  }
  ttl       = 10
  zone_name = "privatelink.azurecr.io"
  depends_on = [
    azurerm_private_dns_zone.res-42
  ]
}
resource "azurerm_private_dns_a_record" "res-236" {
  name                = "crzpayproduksouth6of3fyscazpcq"
  records             = ["10.50.4.198"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  ttl                 = 10
  zone_name           = "privatelink.azurecr.io"
  depends_on = [
    azurerm_private_dns_zone.res-42
  ]
}
resource "azurerm_private_dns_a_record" "res-237" {
  name                = "crzpayproduksouth6of3fyscazpcq.uksouth.data"
  records             = ["10.50.4.197"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  ttl                 = 10
  zone_name           = "privatelink.azurecr.io"
  depends_on = [
    azurerm_private_dns_zone.res-42
  ]
}
resource "azurerm_private_dns_a_record" "res-245" {
  name                = "storepgatewayproduksouth"
  records             = ["10.220.4.7"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  tags = {
    creator = "created by private endpoint storepgatewayproduksouthblobPrmPlink with resource guid a15e5542-d26a-486e-b592-3c2154566963"
  }
  ttl       = 10
  zone_name = "privatelink.blob.core.windows.net"
  depends_on = [
    azurerm_private_dns_zone.res-58
  ]
}
resource "azurerm_private_dns_a_record" "res-246" {
  name                = "zeststorecusbotproduks01"
  records             = ["10.60.1.7"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  tags = {
    creator = "created by private endpoint zest-bot-blob-prod-privateendpoint with resource guid fc13fceb-d5ab-498b-9c94-e4c24916f8cf"
  }
  ttl       = 10
  zone_name = "privatelink.blob.core.windows.net"
  depends_on = [
    azurerm_private_dns_zone.res-58
  ]
}
resource "azurerm_private_dns_a_record" "res-253" {
  name                = "storepgatewayproduksouth"
  records             = ["10.220.4.8"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  tags = {
    creator = "created by private endpoint storepgatewayproduksouthdfsPrimPlink with resource guid 5eb3e239-f1df-4c68-9142-c36b07eb065e"
  }
  ttl       = 10
  zone_name = "privatelink.dfs.core.windows.net"
  depends_on = [
    azurerm_private_dns_zone.res-72
  ]
}
resource "azurerm_private_dns_a_record" "res-254" {
  name                = "zeststorecusbotproduks01"
  records             = ["10.60.1.8"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  tags = {
    creator = "created by private endpoint zest-bot-dfs-prod-privateendpoint with resource guid 795bece7-11e3-414b-9168-599ad11f8c6b"
  }
  ttl       = 10
  zone_name = "privatelink.dfs.core.windows.net"
  depends_on = [
    azurerm_private_dns_zone.res-72
  ]
}
resource "azurerm_private_dns_a_record" "res-259" {
  name                = "zest-cosmosdb-customer-bot-prod-uksouth-01"
  records             = ["10.60.1.4"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  tags = {
    creator = "created by private endpoint zest-bot-cosmosdb-prod-priavetendpoint with resource guid f1622ca6-a929-4c25-9429-61aad6a31759"
  }
  ttl       = 10
  zone_name = "privatelink.documents.azure.com"
  depends_on = [
    azurerm_private_dns_zone.res-81
  ]
}
resource "azurerm_private_dns_a_record" "res-260" {
  name                = "zest-cosmosdb-customer-bot-prod-uksouth-01-uksouth"
  records             = ["10.60.1.5"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  tags = {
    creator = "created by private endpoint zest-bot-cosmosdb-prod-priavetendpoint with resource guid f1622ca6-a929-4c25-9429-61aad6a31759"
  }
  ttl       = 10
  zone_name = "privatelink.documents.azure.com"
  depends_on = [
    azurerm_private_dns_zone.res-81
  ]
}
resource "azurerm_private_dns_a_record" "res-273" {
  name                = "zest-db-mktp-prod-uksouth"
  records             = ["10.135.2.5"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  ttl                 = 30
  zone_name           = "privatelink.mysql.database.azure.com"
  depends_on = [
    azurerm_private_dns_zone.res-106
  ]
}
resource "azurerm_private_dns_a_record" "res-274" {
  name                = "zest-mysql-zpay-preprod-westeurope"
  records             = ["10.240.4.7"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  ttl                 = 30
  zone_name           = "privatelink.mysql.database.azure.com"
  depends_on = [
    azurerm_private_dns_zone.res-106
  ]
}
resource "azurerm_private_dns_a_record" "res-275" {
  name                = "zest-mysqldb-paymentgateway-prod-uksouth"
  records             = ["10.220.6.5"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  ttl                 = 30
  zone_name           = "privatelink.mysql.database.azure.com"
  depends_on = [
    azurerm_private_dns_zone.res-106
  ]
}
resource "azurerm_private_dns_a_record" "res-276" {
  name                = "zest-mysqldb-zpay-prod-uksouth"
  records             = ["10.50.6.5"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  ttl                 = 30
  zone_name           = "privatelink.mysql.database.azure.com"
  depends_on = [
    azurerm_private_dns_zone.res-106
  ]
}
resource "azurerm_private_dns_a_record" "res-277" {
  name                = "zest-payment-gateway-bk"
  records             = ["10.220.6.6"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  ttl                 = 30
  zone_name           = "privatelink.mysql.database.azure.com"
  depends_on = [
    azurerm_private_dns_zone.res-106
  ]
}
resource "azurerm_private_dns_a_record" "res-278" {
  name                = "zest-payment-gateway-prod"
  records             = ["10.220.6.6"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  ttl                 = 30
  zone_name           = "privatelink.mysql.database.azure.com"
  depends_on = [
    azurerm_private_dns_zone.res-106
  ]
}
resource "azurerm_private_dns_a_record" "res-279" {
  name                = "zest-prod-paymentgateway-rds"
  records             = ["192.168.0.4"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  ttl                 = 30
  zone_name           = "privatelink.mysql.database.azure.com"
  depends_on = [
    azurerm_private_dns_zone.res-106
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-281" {
  name                  = "agjfkt7tjveza"
  private_dns_zone_name = "privatelink.mysql.database.azure.com"
  resource_group_name   = "zest-rg-hubnet-uksouth"
  virtual_network_id    = "/subscriptions/af0bb76d-46c7-4077-ac3a-e5b4e563d82f/resourceGroups/zest-rg-zpay-prod-uksouth/providers/Microsoft.Network/virtualNetworks/vnet-zpay-prod-uksouth"
  depends_on = [
    azurerm_private_dns_zone.res-106
  ]
}
resource "azurerm_private_dns_zone_virtual_network_link" "res-282" {
  name                  = "x5lxw4i6l4ry2"
  private_dns_zone_name = "privatelink.mysql.database.azure.com"
  resource_group_name   = "zest-rg-hubnet-uksouth"
  virtual_network_id    = "/subscriptions/af0bb76d-46c7-4077-ac3a-e5b4e563d82f/resourceGroups/zest-rg-aks-prod-uksouth/providers/Microsoft.Network/virtualNetworks/vnet-zest-pg-prod"
  depends_on = [
    azurerm_private_dns_zone.res-106
  ]
}
resource "azurerm_private_dns_a_record" "res-286" {
  name                = "zest-openai-custbot-prod-uksouth-01"
  records             = ["10.60.1.9"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  tags = {
    creator = "created by private endpoint zest-bot-openai-prod-privateendpoint with resource guid a6da4c14-78bb-48e7-a20a-ea04c3323161"
  }
  ttl       = 10
  zone_name = "privatelink.openai.azure.com"
  depends_on = [
    azurerm_private_dns_zone.res-114
  ]
}
resource "azurerm_private_dns_a_record" "res-296" {
  name                = "zest-aisearch-customer-bot-prod-uksouth-01"
  records             = ["10.60.1.6"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  tags = {
    creator = "created by private endpoint zest-bot-aisearch-prod-privateendpoint with resource guid 6f509aec-ce42-4052-87ff-27e86e2e6959"
  }
  ttl       = 10
  zone_name = "privatelink.search.windows.net"
  depends_on = [
    azurerm_private_dns_zone.res-132
  ]
}
resource "azurerm_private_dns_a_record" "res-310" {
  name                = "kv-zestpgprodtyafo6nz4nx"
  records             = ["10.220.4.4"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  tags = {
    creator = "created by private endpoint pl-akv-zest-pg-prod with resource guid a414a7a1-f5a0-4e17-9c2f-b6888ca0338b"
  }
  ttl       = 10
  zone_name = "privatelink.vaultcore.azure.net"
  depends_on = [
    azurerm_private_dns_zone.res-159
  ]
}
resource "azurerm_private_dns_a_record" "res-311" {
  name                = "kv-zpayproduksouth6of3fy"
  records             = ["10.50.4.196"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  ttl                 = 10
  zone_name           = "privatelink.vaultcore.azure.net"
  depends_on = [
    azurerm_private_dns_zone.res-159
  ]
}
resource "azurerm_private_dns_a_record" "res-312" {
  name                = "n8o-151yfo965wq"
  records             = ["10.40.3.4"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  ttl                 = 10
  zone_name           = "privatelink.vaultcore.azure.net"
  depends_on = [
    azurerm_private_dns_zone.res-159
  ]
}
resource "azurerm_private_dns_a_record" "res-313" {
  name                = "w740zmp9rqaesaf"
  records             = ["10.40.3.5"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  ttl                 = 10
  zone_name           = "privatelink.vaultcore.azure.net"
  depends_on = [
    azurerm_private_dns_zone.res-159
  ]
}
resource "azurerm_private_dns_a_record" "res-314" {
  name                = "zest-dc-managem"
  records             = ["10.40.1.4"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  ttl                 = 10
  zone_name           = "privatelink.vaultcore.azure.net"
  depends_on = [
    azurerm_private_dns_zone.res-159
  ]
}
resource "azurerm_private_dns_a_record" "res-315" {
  name                = "zest-kv-identity-uksouth"
  records             = ["10.40.2.4"]
  resource_group_name = "zest-rg-hubnet-uksouth"
  tags = {
    creator = "created by private endpoint zest-kv-identity-private_endpoint-uksouth with resource guid 90a7701f-b63a-4cce-ac6d-1f68824121e1"
  }
  ttl       = 10
  zone_name = "privatelink.vaultcore.azure.net"
  depends_on = [
    azurerm_private_dns_zone.res-159
  ]
}
