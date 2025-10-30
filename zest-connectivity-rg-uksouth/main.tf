resource "azurerm_managed_disk" "res-0" {
  create_option          = "FromImage"
  hyper_v_generation     = "V2"
  image_reference_id     = "/Subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/Providers/Microsoft.Compute/Locations/uksouth/Publishers/RedHat/ArtifactTypes/VMImage/Offers/RHEL/Skus/93-gen2/Versions/9.3.2024040517"
  location               = "uksouth"
  name                   = "zest-vm-zone-prod_OsDisk_1_16c573395d984da78ece35c90bfcb9fb"
  os_type                = "Linux"
  resource_group_name    = "ZEST-CONNECTIVITY-RG-UKSOUTH"
  storage_account_type   = "Premium_LRS"
  trusted_launch_enabled = true
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_managed_disk" "res-1" {
  create_option        = "FromImage"
  hyper_v_generation   = "V2"
  image_reference_id   = "/Subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/Providers/Microsoft.Compute/Locations/uksouth/Publishers/MicrosoftWindowsServer/ArtifactTypes/VMImage/Offers/WindowsServer/Skus/2022-datacenter-azure-edition/Versions/20348.1547.230207"
  location             = "uksouth"
  name                 = "zestAccessVm_os_disk"
  os_type              = "Windows"
  resource_group_name  = "ZEST-CONNECTIVITY-RG-UKSOUTH"
  storage_account_type = "Premium_LRS"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_virtual_machine_extension" "res-2" {
  auto_upgrade_minor_version = true
  name                       = "MDE.Linux"
  publisher                  = "Microsoft.Azure.AzureDefenderForServers"
  settings = jsonencode({
    autoUpdate        = true
    azureResourceId   = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/ZEST-CONNECTIVITY-RG-UKSOUTH/providers/Microsoft.Compute/virtualMachines/zest-vm-selfhostedagent-prod-uksouth"
    forceReOnboarding = false
    vNextEnabled      = false
  })
  tags = {
    Application = "Shared"
  }
  type                 = "MDE.Linux"
  type_handler_version = "1.0"
  virtual_machine_id   = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/ZEST-CONNECTIVITY-RG-UKSOUTH/providers/Microsoft.Compute/virtualMachines/zest-vm-selfhostedagent-prod-uksouth"
  depends_on = [
    azurerm_linux_virtual_machine.res-13
  ]
}
resource "azurerm_virtual_machine_extension" "res-3" {
  auto_upgrade_minor_version = true
  name                       = "MDE.Linux"
  publisher                  = "Microsoft.Azure.AzureDefenderForServers"
  settings = jsonencode({
    autoUpdate        = true
    azureResourceId   = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/ZEST-CONNECTIVITY-RG-UKSOUTH/providers/Microsoft.Compute/virtualMachines/zest-zone-prod"
    forceReOnboarding = false
    vNextEnabled      = false
  })
  type                 = "MDE.Linux"
  type_handler_version = "1.0"
  virtual_machine_id   = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/ZEST-CONNECTIVITY-RG-UKSOUTH/providers/Microsoft.Compute/virtualMachines/zest-zone-prod"
  depends_on = [
    azurerm_virtual_machine.res-20
  ]
}
resource "azurerm_resource_group" "res-4" {
  location = "uksouth"
  name     = "zest-connectivity-rg-uksouth"
}
resource "azurerm_managed_disk" "res-5" {
  create_option        = "Empty"
  location             = "uksouth"
  name                 = "self-hosted-agent-data-disk-01"
  resource_group_name  = "zest-connectivity-rg-uksouth"
  storage_account_type = "Premium_LRS"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_managed_disk" "res-6" {
  create_option        = "Empty"
  location             = "uksouth"
  name                 = "zest-var-lib-containers"
  resource_group_name  = "zest-connectivity-rg-uksouth"
  storage_account_type = "Premium_LRS"
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_managed_disk" "res-7" {
  create_option        = "Empty"
  location             = "uksouth"
  name                 = "zest-var-lib-kubelet"
  resource_group_name  = "zest-connectivity-rg-uksouth"
  storage_account_type = "Premium_LRS"
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_managed_disk" "res-8" {
  create_option        = "Empty"
  location             = "uksouth"
  name                 = "zest-var-lib-zonev2"
  resource_group_name  = "zest-connectivity-rg-uksouth"
  storage_account_type = "Premium_LRS"
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_managed_disk" "res-9" {
  create_option        = "Import"
  location             = "uksouth"
  name                 = "zestzoneprod-datadisk-000-20250417-131711"
  resource_group_name  = "zest-connectivity-rg-uksouth"
  storage_account_id   = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-DNS-forwarder/providers/Microsoft.Storage/storageAccounts/zestdnsforwarderdiag"
  storage_account_type = "Premium_LRS"
  tags = {
    RSVaultBackup = "af865311-0bff-4f46-8610-afe656e04526"
  }
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_managed_disk" "res-10" {
  create_option        = "Import"
  location             = "uksouth"
  name                 = "zestzoneprod-datadisk-001-20250417-131711"
  resource_group_name  = "zest-connectivity-rg-uksouth"
  storage_account_id   = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-DNS-forwarder/providers/Microsoft.Storage/storageAccounts/zestdnsforwarderdiag"
  storage_account_type = "Premium_LRS"
  tags = {
    RSVaultBackup = "af865311-0bff-4f46-8610-afe656e04526"
  }
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_managed_disk" "res-11" {
  create_option        = "Import"
  location             = "uksouth"
  name                 = "zestzoneprod-datadisk-002-20250417-131711"
  resource_group_name  = "zest-connectivity-rg-uksouth"
  storage_account_id   = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-DNS-forwarder/providers/Microsoft.Storage/storageAccounts/zestdnsforwarderdiag"
  storage_account_type = "Premium_LRS"
  tags = {
    RSVaultBackup = "af865311-0bff-4f46-8610-afe656e04526"
  }
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_snapshot" "res-12" {
  create_option       = "Copy"
  incremental_enabled = true
  location            = "uksouth"
  name                = "vm-zone-prod-disk-backup"
  resource_group_name = "zest-connectivity-rg-uksouth"
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_linux_virtual_machine" "res-13" {
  admin_password                                         = "ignored-as-imported"
  admin_username                                         = "LordGhandaf"
  bypass_platform_safety_checks_on_user_schedule_enabled = true
  disable_password_authentication                        = false
  encryption_at_host_enabled                             = true
  location                                               = "uksouth"
  name                                                   = "zest-vm-selfhostedagent-prod-uksouth"
  network_interface_ids                                  = [azurerm_network_interface.res-37.id]
  patch_assessment_mode                                  = "AutomaticByPlatform"
  patch_mode                                             = "AutomaticByPlatform"
  resource_group_name                                    = "zest-connectivity-rg-uksouth"
  secure_boot_enabled                                    = true
  size                                                   = "Standard_D2s_v3"
  tags = {
    Application = "Shared"
  }
  vtpm_enabled = true
  boot_diagnostics {
  }
  identity {
    type = "SystemAssigned"
  }
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }
  source_image_reference {
    offer     = "UbuntuServer"
    publisher = "Canonical"
    sku       = "18_04-lts-gen2"
    version   = "latest"
  }
}
resource "azurerm_virtual_machine_data_disk_attachment" "res-14" {
  caching            = "ReadWrite"
  lun                = 0
  managed_disk_id    = azurerm_managed_disk.res-5.id
  virtual_machine_id = azurerm_linux_virtual_machine.res-13.id
}
resource "azurerm_virtual_machine_extension" "res-15" {
  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = true
  name                       = "AzureMonitorLinuxAgent"
  publisher                  = "Microsoft.Azure.Monitor"
  settings = jsonencode({
    authentication = {
      managedIdentity = {
        identifier-name  = "mi_res_id"
        identifier-value = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/built-in-identity-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/built-in-identity-uksouth"
      }
    }
  })
  tags = {
    Application = "Shared"
  }
  type                 = "AzureMonitorLinuxAgent"
  type_handler_version = "1.15"
  virtual_machine_id   = azurerm_linux_virtual_machine.res-13.id
}
resource "azurerm_virtual_machine_extension" "res-16" {
  auto_upgrade_minor_version = true
  name                       = "AzurePolicyforLinux"
  publisher                  = "Microsoft.GuestConfiguration"
  settings                   = jsonencode({})
  type                       = "ConfigurationforLinux"
  type_handler_version       = "1.0"
  virtual_machine_id         = azurerm_linux_virtual_machine.res-13.id
}
resource "azurerm_virtual_machine_extension" "res-17" {
  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = true
  name                       = "AzureSecurityLinuxAgent"
  publisher                  = "Microsoft.Azure.Security.Monitoring"
  settings                   = jsonencode({})
  tags = {
    Application = "Shared"
  }
  type                 = "AzureSecurityLinuxAgent"
  type_handler_version = "2.0"
  virtual_machine_id   = azurerm_linux_virtual_machine.res-13.id
}
resource "azurerm_virtual_machine_extension" "res-18" {
  auto_upgrade_minor_version = true
  name                       = "ChangeTracking-Linux"
  publisher                  = "Microsoft.Azure.ChangeTrackingAndInventory"
  settings                   = jsonencode({})
  tags = {
    Application = "Shared"
  }
  type                 = "ChangeTracking-Linux"
  type_handler_version = "2.0"
  virtual_machine_id   = azurerm_linux_virtual_machine.res-13.id
}
resource "azurerm_virtual_machine_extension" "res-19" {
  auto_upgrade_minor_version = true
  name                       = "enablevmAccess"
  publisher                  = "Microsoft.OSTCExtensions"
  type                       = "VMAccessForLinux"
  type_handler_version       = "1.5"
  virtual_machine_id         = azurerm_linux_virtual_machine.res-13.id
}
resource "azurerm_virtual_machine" "res-20" {
  location                     = "uksouth"
  name                         = "zest-zone-prod"
  network_interface_ids        = [azurerm_network_interface.res-39.id]
  primary_network_interface_id = azurerm_network_interface.res-39.id
  resource_group_name          = "zest-connectivity-rg-uksouth"
  vm_size                      = "Standard_D16ds_v5"
  identity {
    type = "SystemAssigned"
  }
  storage_os_disk {
    create_option = "Attach"
    name          = "zestzoneprod-osdisk-20250417-131711"
  }
}
resource "azurerm_maintenance_configuration" "res-21" {
  in_guest_user_patch_mode = "User"
  location                 = "uksouth"
  name                     = "zest-selfhosted-update"
  resource_group_name      = "zest-connectivity-rg-uksouth"
  scope                    = "InGuestPatch"
  install_patches {
    reboot = "IfRequired"
    linux {
      classifications_to_include = ["Critical", "Security", "Other"]
    }
    windows {
      classifications_to_include = ["Critical", "Security", "UpdateRollup", "FeaturePack", "ServicePack", "Definition", "Tools", "Updates"]
    }
  }
  window {
    duration        = "03:55"
    recur_every     = "1Day"
    start_date_time = "2024-08-08 02:00"
    time_zone       = "W. Central Africa Standard Time"
  }
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_user_assigned_identity" "res-22" {
  location            = "uksouth"
  name                = "zest-appg-connectivity-prod"
  resource_group_name = "zest-connectivity-rg-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_virtual_network_gateway_connection" "res-23" {
  dpd_timeout_seconds        = 45
  local_network_gateway_id   = azurerm_local_network_gateway.res-30.id
  location                   = "uksouth"
  name                       = "azure-huawei"
  resource_group_name        = "zest-connectivity-rg-uksouth"
  type                       = "IPsec"
  virtual_network_gateway_id = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworkGateways/zest-Vpn-Gateway"
  ipsec_policy {
    dh_group         = "DHGroup14"
    ike_encryption   = "AES256"
    ike_integrity    = "SHA256"
    ipsec_encryption = "AES256"
    ipsec_integrity  = "SHA256"
    pfs_group        = "PFS2"
  }
}
resource "azurerm_virtual_network_gateway_connection" "res-24" {
  dpd_timeout_seconds        = 10
  egress_nat_rule_ids        = ["/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworkGateways/zest-Vpn-Gateway/natRules/zest-mpgs-verve"]
  local_network_gateway_id   = azurerm_local_network_gateway.res-33.id
  location                   = "uksouth"
  name                       = "mpgs-verve-safetoken"
  resource_group_name        = "zest-connectivity-rg-uksouth"
  type                       = "IPsec"
  virtual_network_gateway_id = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworkGateways/zest-Vpn-Gateway"
  ipsec_policy {
    dh_group         = "DHGroup14"
    ike_encryption   = "AES256"
    ike_integrity    = "SHA256"
    ipsec_encryption = "AES256"
    ipsec_integrity  = "SHA256"
    pfs_group        = "None"
  }
}
resource "azurerm_virtual_network_gateway_connection" "res-25" {
  dpd_timeout_seconds        = 45
  local_network_gateway_id   = azurerm_local_network_gateway.res-31.id
  location                   = "uksouth"
  name                       = "zest-airtel-prod"
  resource_group_name        = "zest-connectivity-rg-uksouth"
  type                       = "IPsec"
  virtual_network_gateway_id = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworkGateways/zest-Vpn-Gateway"
  ipsec_policy {
    dh_group         = "DHGroup2"
    ike_encryption   = "AES256"
    ike_integrity    = "SHA1"
    ipsec_encryption = "AES256"
    ipsec_integrity  = "SHA1"
    pfs_group        = "None"
  }
}
resource "azurerm_virtual_network_gateway_connection" "res-26" {
  dpd_timeout_seconds        = 45
  local_network_gateway_id   = azurerm_local_network_gateway.res-32.id
  location                   = "uksouth"
  name                       = "zest-glo-prod"
  resource_group_name        = "zest-connectivity-rg-uksouth"
  type                       = "IPsec"
  virtual_network_gateway_id = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworkGateways/zest-Vpn-Gateway"
  ipsec_policy {
    dh_group         = "DHGroup14"
    ike_encryption   = "AES128"
    ike_integrity    = "SHA256"
    ipsec_encryption = "AES256"
    ipsec_integrity  = "SHA256"
    pfs_group        = "None"
  }
}
resource "azurerm_virtual_network_gateway_connection" "res-27" {
  dpd_timeout_seconds        = 10
  egress_nat_rule_ids        = ["/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworkGateways/zest-Vpn-Gateway/natRules/zest-zone-vm"]
  local_network_gateway_id   = azurerm_local_network_gateway.res-34.id
  location                   = "uksouth"
  name                       = "zest-zone-21ctl"
  resource_group_name        = "zest-connectivity-rg-uksouth"
  type                       = "IPsec"
  virtual_network_gateway_id = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworkGateways/zest-Vpn-Gateway"
}
resource "azurerm_virtual_network_gateway_connection" "res-28" {
  dpd_timeout_seconds        = 10
  local_network_gateway_id   = azurerm_local_network_gateway.res-35.id
  location                   = "uksouth"
  name                       = "zest-zone-azure"
  resource_group_name        = "zest-connectivity-rg-uksouth"
  type                       = "IPsec"
  virtual_network_gateway_id = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworkGateways/zest-Vpn-Gateway"
}
resource "azurerm_virtual_network_gateway_connection" "res-29" {
  dpd_timeout_seconds        = 10
  egress_nat_rule_ids        = ["/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworkGateways/zest-Vpn-Gateway/natRules/zest-zone-vm"]
  local_network_gateway_id   = azurerm_local_network_gateway.res-36.id
  location                   = "uksouth"
  name                       = "zest-zone-mainone"
  resource_group_name        = "zest-connectivity-rg-uksouth"
  type                       = "IPsec"
  virtual_network_gateway_id = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworkGateways/zest-Vpn-Gateway"
}
resource "azurerm_local_network_gateway" "res-30" {
  address_space       = ["172.16.0.0/24"]
  gateway_address     = "203.123.85.94"
  location            = "uksouth"
  name                = "huawei-migration"
  resource_group_name = "zest-connectivity-rg-uksouth"
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_local_network_gateway" "res-31" {
  address_space       = ["172.24.4.21/32"]
  gateway_address     = "196.46.244.193"
  location            = "uksouth"
  name                = "zest-airtel-prod"
  resource_group_name = "zest-connectivity-rg-uksouth"
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_local_network_gateway" "res-32" {
  address_space       = ["41.203.65.11/32", "41.203.65.10/32"]
  gateway_address     = "41.203.67.11"
  location            = "uksouth"
  name                = "zest-glo-prod"
  resource_group_name = "zest-connectivity-rg-uksouth"
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_local_network_gateway" "res-33" {
  address_space       = ["172.25.15.11/32", "169.254.65.162/32", "172.25.255.254/32"]
  gateway_address     = "41.223.145.225"
  location            = "uksouth"
  name                = "zest-mpgs-verve-prod"
  resource_group_name = "zest-connectivity-rg-uksouth"
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_local_network_gateway" "res-34" {
  address_space       = ["10.197.198.0/24", "10.197.199.0/24"]
  gateway_address     = "80.248.14.67"
  location            = "uksouth"
  name                = "zest-zone-21ctl-prod"
  resource_group_name = "zest-connectivity-rg-uksouth"
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_local_network_gateway" "res-35" {
  address_space       = ["10.3.1.0/24", "153.3.1.0/24"]
  gateway_address     = "52.191.112.129"
  location            = "uksouth"
  name                = "zest-zone-azure-prod"
  resource_group_name = "zest-connectivity-rg-uksouth"
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_local_network_gateway" "res-36" {
  address_space       = ["10.197.198.0/24", "10.197.199.0/24"]
  gateway_address     = "154.113.19.218"
  location            = "uksouth"
  name                = "zest-zone-mainone-prod"
  resource_group_name = "zest-connectivity-rg-uksouth"
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_network_interface" "res-37" {
  accelerated_networking_enabled = true
  location                       = "uksouth"
  name                           = "zest-vm-selfhostedagent-prod-uksouth185"
  resource_group_name            = "zest-connectivity-rg-uksouth"
  tags = {
    Application = "Shared"
  }
  ip_configuration {
    name                          = "ipconfig1"
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworks/zest-hub-uksouth/subnets/SelfHostedAgentSubnet"
  }
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_network_interface_security_group_association" "res-38" {
  network_interface_id      = azurerm_network_interface.res-37.id
  network_security_group_id = azurerm_network_security_group.res-44.id
}
resource "azurerm_network_interface" "res-39" {
  accelerated_networking_enabled = true
  location                       = "uksouth"
  name                           = "zest-vm-zone-prod771"
  resource_group_name            = "zest-connectivity-rg-uksouth"
  ip_configuration {
    name                          = "ipconfig1"
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworks/zest-hub-uksouth/subnets/zest-zone-subnet"
  }
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_network_interface_security_group_association" "res-40" {
  network_interface_id      = azurerm_network_interface.res-39.id
  network_security_group_id = azurerm_network_security_group.res-47.id
}
resource "azurerm_network_interface" "res-41" {
  location            = "uksouth"
  name                = "zest-zone-prod-nic-caacc4ddc16c4647aa7a5d64e8c1b985"
  resource_group_name = "zest-connectivity-rg-uksouth"
  ip_configuration {
    name                          = "c2a9fa085cd348c496a0225449bd550e"
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworks/zest-hub-uksouth/subnets/zest-zone-subnet"
  }
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_network_interface" "res-42" {
  location            = "uksouth"
  name                = "zestJumpboxNic"
  resource_group_name = "zest-connectivity-rg-uksouth"
  tags = {
    Application = "Shared"
  }
  ip_configuration {
    name                          = "zestjumpboxnicConf"
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworks/zest-hub-uksouth/subnets/Zest-connectivity-jumpbox-subnet"
  }
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_network_security_group" "res-43" {
  location            = "uksouth"
  name                = "Zestaccessvm-nsg"
  resource_group_name = "zest-connectivity-rg-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_network_security_group" "res-44" {
  location            = "uksouth"
  name                = "zest-vm-selfhostedagent-prod-uksouth-nsg"
  resource_group_name = "zest-connectivity-rg-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_network_security_rule" "res-45" {
  access                      = "Allow"
  destination_address_prefix  = "*"
  destination_port_range      = "443"
  direction                   = "Inbound"
  name                        = "HTTPS"
  network_security_group_name = "zest-vm-selfhostedagent-prod-uksouth-nsg"
  priority                    = 320
  protocol                    = "Tcp"
  resource_group_name         = "zest-connectivity-rg-uksouth"
  source_address_prefix       = "*"
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-44
  ]
}
resource "azurerm_network_security_rule" "res-46" {
  access                      = "Allow"
  destination_address_prefix  = "*"
  destination_port_range      = "22"
  direction                   = "Inbound"
  name                        = "SSH"
  network_security_group_name = "zest-vm-selfhostedagent-prod-uksouth-nsg"
  priority                    = 300
  protocol                    = "Tcp"
  resource_group_name         = "zest-connectivity-rg-uksouth"
  source_address_prefix       = "*"
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-44
  ]
}
resource "azurerm_network_security_group" "res-47" {
  location            = "uksouth"
  name                = "zest-vm-zone-prod-nsg"
  resource_group_name = "zest-connectivity-rg-uksouth"
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_network_security_rule" "res-48" {
  access                      = "Allow"
  destination_address_prefix  = "*"
  destination_port_range      = "443"
  direction                   = "Inbound"
  name                        = "HTTPS"
  network_security_group_name = "zest-vm-zone-prod-nsg"
  priority                    = 300
  protocol                    = "Tcp"
  resource_group_name         = "zest-connectivity-rg-uksouth"
  source_address_prefix       = "*"
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-47
  ]
}
resource "azurerm_network_security_rule" "res-49" {
  access                      = "Allow"
  destination_address_prefix  = "*"
  destination_port_ranges     = ["22", "29001-29015", "30003", "30304", "30305", "31000-31050", "3389", "3834-3841", "4422", "443", "4450-4457", "4889", "5601", "60606", "6885", "6888", "7050-7054", "80", "8051-8054", "8140", "8583", "9090", "9541", "9542", "9584", "9999"]
  direction                   = "Inbound"
  name                        = "allow-zone-incoming"
  network_security_group_name = "zest-vm-zone-prod-nsg"
  priority                    = 200
  protocol                    = "Tcp"
  resource_group_name         = "zest-connectivity-rg-uksouth"
  source_address_prefixes     = ["10.197.198.0/24", "10.197.199.0/24", "10.3.1.0/24", "153.3.1.0/24"]
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-47
  ]
}
resource "azurerm_network_security_rule" "res-50" {
  access                       = "Allow"
  destination_address_prefixes = ["10.197.198.0/24", "10.197.199.0/24", "10.3.1.0/24", "153.3.1.0/24"]
  destination_port_ranges      = ["22", "29001-29015", "30003", "30304", "30305", "31000-31050", "3389", "3834-3841", "4422", "443", "4450-4457", "4889", "5601", "60606", "6885", "6888", "7050-7054", "80", "8051-8054", "8140", "8583", "9090", "9541", "9542", "9584", "9999"]
  direction                    = "Outbound"
  name                         = "allow-zone-outgoing"
  network_security_group_name  = "zest-vm-zone-prod-nsg"
  priority                     = 320
  protocol                     = "*"
  resource_group_name          = "zest-connectivity-rg-uksouth"
  source_address_prefix        = "10.20.50.4/32"
  source_port_range            = "*"
  depends_on = [
    azurerm_network_security_group.res-47
  ]
}
resource "azurerm_network_security_rule" "res-51" {
  access                      = "Allow"
  destination_address_prefix  = "*"
  destination_port_ranges     = ["12000", "443"]
  direction                   = "Inbound"
  name                        = "allow-zonevm-to-cluster"
  network_security_group_name = "zest-vm-zone-prod-nsg"
  priority                    = 330
  protocol                    = "*"
  resource_group_name         = "zest-connectivity-rg-uksouth"
  source_address_prefix       = "10.220.0.0/22"
  source_port_ranges          = ["12000", "443"]
  depends_on = [
    azurerm_network_security_group.res-47
  ]
}
resource "azurerm_private_endpoint" "res-52" {
  custom_network_interface_name = "zest-db-zone-prod-nic"
  location                      = "uksouth"
  name                          = "zest-db-zone-prod"
  resource_group_name           = "zest-connectivity-rg-uksouth"
  subnet_id                     = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubNet-uksouth/providers/Microsoft.Network/virtualNetworks/zest-hub-uksouth/subnets/zest-zone-subnet"
  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = ["/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-rg-hubnet-uksouth/providers/Microsoft.Network/privateDnsZones/privatelink.database.windows.net"]
  }
  private_service_connection {
    is_manual_connection           = false
    name                           = "zest-db-zone-prod"
    private_connection_resource_id = "/subscriptions/6f618054-1b40-45ba-a085-4aaf9c0d8337/resourceGroups/zest-connectivity-rg-uksouth/providers/Microsoft.Sql/servers/zest-prod-zone"
    subresource_names              = ["sqlServer"]
  }
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_public_ip" "res-54" {
  allocation_method   = "Static"
  location            = "uksouth"
  name                = "zest-pip-agw-connectivity-prod"
  resource_group_name = "zest-connectivity-rg-uksouth"
  tags = {
    Application = "Shared"
  }
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_route_table" "res-55" {
  location            = "uksouth"
  name                = "zest-hub-vpngateway"
  resource_group_name = "zest-connectivity-rg-uksouth"
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_route" "res-56" {
  address_prefix         = "172.24.4.21/32"
  name                   = "zest-airtel-prod"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-connectivity-rg-uksouth"
  route_table_name       = "zest-hub-vpngateway"
  depends_on = [
    azurerm_route_table.res-55
  ]
}
resource "azurerm_route" "res-57" {
  address_prefix         = "41.203.65.10/32"
  name                   = "zest-glo-prod"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-connectivity-rg-uksouth"
  route_table_name       = "zest-hub-vpngateway"
  depends_on = [
    azurerm_route_table.res-55
  ]
}
resource "azurerm_route" "res-58" {
  address_prefix         = "155.93.97.182/32"
  name                   = "zest-inq"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-connectivity-rg-uksouth"
  route_table_name       = "zest-hub-vpngateway"
  depends_on = [
    azurerm_route_table.res-55
  ]
}
resource "azurerm_route" "res-59" {
  address_prefix         = "172.25.15.11/32"
  name                   = "zest-mpgs-verve"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-connectivity-rg-uksouth"
  route_table_name       = "zest-hub-vpngateway"
  depends_on = [
    azurerm_route_table.res-55
  ]
}
resource "azurerm_route" "res-60" {
  address_prefix         = "10.20.50.0/29"
  name                   = "zest-zone-vm"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-connectivity-rg-uksouth"
  route_table_name       = "zest-hub-vpngateway"
  depends_on = [
    azurerm_route_table.res-55
  ]
}
resource "azurerm_route" "res-61" {
  address_prefix         = "10.197.198.0/24"
  name                   = "zest-zone-vm-1"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-connectivity-rg-uksouth"
  route_table_name       = "zest-hub-vpngateway"
  depends_on = [
    azurerm_route_table.res-55
  ]
}
resource "azurerm_route" "res-62" {
  address_prefix         = "10.197.199.0/24"
  name                   = "zest-zone-vm-2"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-connectivity-rg-uksouth"
  route_table_name       = "zest-hub-vpngateway"
  depends_on = [
    azurerm_route_table.res-55
  ]
}
resource "azurerm_route" "res-63" {
  address_prefix         = "10.3.1.0/24"
  name                   = "zest-zone-vm-3"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-connectivity-rg-uksouth"
  route_table_name       = "zest-hub-vpngateway"
  depends_on = [
    azurerm_route_table.res-55
  ]
}
resource "azurerm_route_table" "res-64" {
  location            = "uksouth"
  name                = "zest-mpgs-verve"
  resource_group_name = "zest-connectivity-rg-uksouth"
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_route" "res-65" {
  address_prefix      = "172.25.15.11/32"
  name                = "zest-mpgs-verve"
  next_hop_type       = "VirtualNetworkGateway"
  resource_group_name = "zest-connectivity-rg-uksouth"
  route_table_name    = "zest-mpgs-verve"
  depends_on = [
    azurerm_route_table.res-64
  ]
}
resource "azurerm_route_table" "res-66" {
  location            = "uksouth"
  name                = "zest-zone"
  resource_group_name = "zest-connectivity-rg-uksouth"
  depends_on = [
    azurerm_resource_group.res-4
  ]
}
resource "azurerm_route" "res-67" {
  address_prefix         = "153.3.1.0/24"
  name                   = "zest-zone-encryption-domain"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-connectivity-rg-uksouth"
  route_table_name       = "zest-zone"
  depends_on = [
    azurerm_route_table.res-66
  ]
}
resource "azurerm_route" "res-68" {
  address_prefix         = "0.0.0.0/0"
  name                   = "zest-zone-outbound"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-connectivity-rg-uksouth"
  route_table_name       = "zest-zone"
  depends_on = [
    azurerm_route_table.res-66
  ]
}
resource "azurerm_route" "res-69" {
  address_prefix         = "10.197.198.0/24"
  name                   = "zest-zone-vm-1"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-connectivity-rg-uksouth"
  route_table_name       = "zest-zone"
  depends_on = [
    azurerm_route_table.res-66
  ]
}
resource "azurerm_route" "res-70" {
  address_prefix         = "10.197.199.0/24"
  name                   = "zest-zone-vm-2"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-connectivity-rg-uksouth"
  route_table_name       = "zest-zone"
  depends_on = [
    azurerm_route_table.res-66
  ]
}
resource "azurerm_route" "res-71" {
  address_prefix         = "10.3.1.0/24"
  name                   = "zest-zone-vm-3"
  next_hop_in_ip_address = "10.20.20.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = "zest-connectivity-rg-uksouth"
  route_table_name       = "zest-zone"
  depends_on = [
    azurerm_route_table.res-66
  ]
}
