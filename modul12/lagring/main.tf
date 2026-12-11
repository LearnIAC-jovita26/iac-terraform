terraform {
  required_version = ">= 1.16.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.4"
    }
  }

  # Empty on purpose. Values come from backend.hcl, key is set per stack and environment:
  #   terraform init "-backend-config=backend.hcl" "-backend-config=key=modul12/dev/lagring.tfstate"
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
}

locals {
  name_prefix = "${var.kortnavn}-${var.project}"

  common_tags = {
    owner      = var.kortnavn
    course     = "iac"
    module     = "modul12-lagring"
    managed_by = "pipeline"
  }
}

# Read the outputs of the network stack (producer) from its state
data "terraform_remote_state" "nettverk" {
  backend = "azurerm"
  config = {
    resource_group_name  = "rg-demo-backend-jovita26"
    storage_account_name = "stdemojovita26"
    container_name       = "tfstate"
    key                  = "modul12/${var.miljo}/nettverk.tfstate"
    use_azuread_auth     = true
  }
}

resource "azurerm_resource_group" "lagring" {
  name     = "${local.name_prefix}-lagring-rg"
  location = var.location
  tags     = local.common_tags
}

output "subnett_id_fra_nettverk" {
  description = "Subnet ID read from the network stack"
  value       = data.terraform_remote_state.nettverk.outputs.subnet_id
}

resource "azurerm_storage_account" "bestillinger" {
  # Storage account names: 3-24 characters, lowercase letters and digits only
  name                = "${replace(local.name_prefix, "-", "")}st"
  resource_group_name = azurerm_resource_group.lagring.name
  location            = azurerm_resource_group.lagring.location
  tags                = local.common_tags

  account_tier             = "Standard"
  account_replication_type = "LRS"

  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
}

resource "azurerm_storage_container" "bestillinger" {
  name                  = "bestillinger"
  storage_account_id    = azurerm_storage_account.bestillinger.id
  container_access_type = "private"
}
