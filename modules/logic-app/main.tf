resource "azurerm_logic_app_standard" "logic_app" {
  for_each = var.logic_apps

  name                       = each.value.name
  resource_group_name        = each.value.resource_group_name
  location                   = each.value.location
  app_service_plan_id        = each.value.app_service_plan_id
  storage_account_name       = each.value.storage_account_name
  storage_account_access_key = each.value.storage_account_access_key

  tags = merge(var.common_tags, each.value.tags)
}
