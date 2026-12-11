provider "azurerm" {
  features {}

  resource_provider_registrations = "none"

  subscription_id = trimprefix(
    data.terraform_remote_state.subscriptions.outputs.platform_shared_services_subscription_id,
    "/subscriptions/"
  )
}