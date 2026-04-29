# env/prod/backend.tf
terraform {
  backend "azurerm" {
    resource_group_name  = "myapp-bootstrap-rg"
    storage_account_name = "myapptfstateg6ioo6"
    container_name       = "tfstate"
    key                  = "prod/terraform.tfstate" # separate state key from dev
    use_oidc             = true
  }
}
