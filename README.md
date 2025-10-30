# Zest Terraform Exports

Lightweight documentation for the Terraform export workspace containing multiple Azure resource groups and exported resource mappings.

## Overview

This repo contains Terraform exports (main.tf, resource mapping JSON, and tfstate) for multiple resource groups used by Zest (connectivity, hub network, AKS, payment gateway, communication services). Use this README as a quick navigator and runbook for common operations.

## Top-level layout (key files)

- `zest-connectivity-rg-uksouth/main.tf`
- `zest-connectivity-rg-uksouth/aztfexportResourceMapping.json`
- `zest-connectivity-rg-uksouth/terraform.tfstate`
- `zest-rg-hubNet-uksouth/main.tf`
- `zest-rg-hubNet-uksouth/aztfexportResourceMapping.json`
- `zest-rg-hubNet-uksouth/terraform.tfstate`
- `zest-communication-service-rg/main.tf`
- `zest-communication-service-rg/aztfexportResourceMapping.json`
- `zest-communication-service-rg/terraform.tfstate`
- `zest-rg-aks-prod-uksouth/aztfexportResourceMapping.json`
- `zest-rg-paymentgateway-prod/aztfexportResourceMapping.json`

## Key resources (examples and where defined)

- Network interface: `azurerm_network_interface.res-42` (in `zest-connectivity-rg-uksouth/main.tf`)
- VPN connection: `azurerm_virtual_network_gateway_connection.res-28` (in `zest-connectivity-rg-uksouth/main.tf`)
- Private endpoint: `azurerm_private_endpoint.res-52` (in `zest-connectivity-rg-uksouth/main.tf`)
- Network security group: `azurerm_network_security_group.res-44` (in `zest-connectivity-rg-uksouth/main.tf`)
- Private DNS zone: `azurerm_private_dns_zone.res-81` (in `zest-rg-hubNet-uksouth/main.tf`)
- VNet peering: `azurerm_virtual_network_peering.res-211` (in `zest-rg-hubNet-uksouth/main.tf`)
- Email communication service: `azurerm_email_communication_service.res-11` (in `zest-communication-service-rg/main.tf`)
- Email domain: `azurerm_email_communication_service_domain.res-10` (in `zest-communication-service-rg/main.tf`)

## Common workflows

1. Open the TF file for the resource group you want to inspect:
   - Example: open `zest-connectivity-rg-uksouth/main.tf`

2. Validate / format files locally:
```
terraform fmt -recursive
terraform validate
```

3. Typical Terraform lifecycle (run in the directory containing the .tf you intend to use):
```
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

4. Inspect exported mappings and skipped resources:
   - Resource mappings: `zest-connectivity-rg-uksouth/aztfexportResourceMapping.json`
   - Skipped list: `zest-rg-hubNet-uksouth/aztfexportSkippedResources.txt` (and similar files per RG)

## Notes / cautions

- These files are generated exports (look for `aztfexport*` files). Confirm any manual edits before applying.
- State files are present for inspection: `zest-connectivity-rg-uksouth/terraform.tfstate` and `zest-rg-hubNet-uksouth/terraform.tfstate`. Do not use them as a source of truth for production changes without validation.
- Skipped resources are listed in `aztfexportSkippedResources.txt` per RG — review when re-importing resources.

## Troubleshooting

- If state/resources mismatch: run `terraform plan` and review drift; compare the mapping JSON (`aztfexportResourceMapping.json`) to the resources in the corresponding `main.tf`.
- For missing references or dependencies, search the repo for the resource name (e.g., `res-52`) or open the mapping JSON entries.

## Quick links to examples in this repo

- `azurerm_network_interface.res-42` — NIC definition (`zest-connectivity-rg-uksouth/main.tf`)
- `azurerm_virtual_network_gateway_connection.res-28` — VPN connection (`zest-connectivity-rg-uksouth/main.tf`)
- `azurerm_private_endpoint.res-52` — Private endpoint (`zest-connectivity-rg-uksouth/main.tf`)
- `azurerm_private_dns_zone.res-81` — Private DNS zone (`zest-rg-hubNet-uksouth/main.tf`)
- `azurerm_email_communication_service.res-11` — Email service (`zest-communication-service-rg/main.tf`)

## Contact / ownership

Repository is an exported snapshot of Terraform resources. For changes coordinate with the infra owner before applying.
