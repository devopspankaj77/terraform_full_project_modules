resource "azurerm_linux_function_app" "func_linux" {
  for_each = { for k, v in var.function_apps : k => v if try(v.os_type, "Linux") == "Linux" }

  name                       = each.value.name
  resource_group_name        = each.value.resource_group_name
  location                    = each.value.location
  storage_account_name       = each.value.storage_account_name
  storage_account_access_key = each.value.storage_account_access_key
  service_plan_id             = each.value.app_service_plan_id

  site_config {
    application_stack {
      node_version = try(each.value.node_version, "18")
    }
    ftps_state          = each.value.ftps_state
    minimum_tls_version = each.value.minimum_tls_version
  }

  app_settings = merge(each.value.app_settings, {
    "FUNCTIONS_WORKER_RUNTIME" = "node"
  })

  identity {
    type         = each.value.identity_type
    identity_ids = each.value.identity_type == "UserAssigned" || each.value.identity_type == "SystemAssigned,UserAssigned" ? each.value.identity_ids : null
  }

  tags = merge(var.common_tags, each.value.tags)
}

resource "azurerm_windows_function_app" "func_windows" {
  for_each = { for k, v in var.function_apps : k => v if try(v.os_type, "Linux") == "Windows" }

  name                       = each.value.name
  resource_group_name        = each.value.resource_group_name
  location                    = each.value.location
  storage_account_name       = each.value.storage_account_name
  storage_account_access_key = each.value.storage_account_access_key
  service_plan_id             = each.value.app_service_plan_id

  site_config {
    application_stack {
      node_version = try(each.value.node_version, "18")
    }
    ftps_state          = each.value.ftps_state
    minimum_tls_version = each.value.minimum_tls_version
  }

  app_settings = merge(each.value.app_settings, {
    "FUNCTIONS_WORKER_RUNTIME" = "node"
  })

  identity {
    type         = each.value.identity_type
    identity_ids = each.value.identity_type == "UserAssigned" || each.value.identity_type == "SystemAssigned,UserAssigned" ? each.value.identity_ids : null
  }

  tags = merge(var.common_tags, each.value.tags)
}
