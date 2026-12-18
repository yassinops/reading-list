terraform {
  required_version = ">= 1.5"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}

  # Compute and Network are already registered on the subscription
  resource_provider_registrations = "none"

  # The subscription ID is NOT written here: Terraform reads it from the
  # ARM_SUBSCRIPTION_ID environment variable, so it never goes into Git.
}