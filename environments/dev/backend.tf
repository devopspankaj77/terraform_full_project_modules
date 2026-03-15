# =============================================================================
# Remote backend for Terraform state (uncomment and set for team/CI use)
# =============================================================================
# terraform {
#   backend "azurerm" {
#     resource_group_name  = "rg-tfstate-dev"
#     storage_account_name = "tfstate<unique>"
#     container_name       = "tfstate"
#     key                  = "dev.terraform.tfstate"
#     use_azuread          = true
#   }
# }
