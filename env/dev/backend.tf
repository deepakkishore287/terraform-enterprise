# env/dev/backend.tf
#
# Fill in storage_account_name from `terraform output` in bootstrap/.
# Re-initialise after editing: terraform init -reconfigure
#
terraform {
  backend "azurerm" {
    resource_group_name  = "myapp-bootstrap-rg"
    storage_account_name = "myapptfstateg6ioo6" # e.g. myapptfstateabc123
    container_name       = "tfstate"
    key                  = "dev/terraform.tfstate"
    use_oidc             = true # authenticate via GitHub OIDC — no stored credentials
  }
}
