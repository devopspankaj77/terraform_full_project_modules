# =============================================================================
# Prod Environment - Sample-ready tfvars (apply without errors)
# Naming: jsr-<nnn>-Azure-<INT|CLT>-<ResourceType>-<Workload>
# VMs use vnet_key/subnet_key; Web Apps use app_service_plan_key. No placeholder IDs.
# Sample VM passwords allow apply to succeed; in production use TF_VAR_* or Key Vault.
# Restrict RDP/SSH via jump_rdp_source_cidr / jump_ssh_source_cidr.
# =============================================================================

# -----------------------------------------------------------------------------
# Company-mandatory tags
# -----------------------------------------------------------------------------
created_by       = "Pankaj"
created_date     = "2026-03-15"
environment     = "prod"
requester        = "Application Team"
ticket_reference = "INC-12345"
project_name     = "Banking-App"

name_prefix   = "jsr-002"
project_type  = "INT"
workload      = "Bank-Prod"
location      = "centralindia"

# Prod: set via pipeline or env - no 0.0.0.0/0 for RDP/SSH
# jump_rdp_source_cidr = "10.x.x.x/32"
# jump_ssh_source_cidr = "10.x.x.x/32"

# =============================================================================
# RESOURCE GROUPS (all arguments; lock enabled in prod)
# =============================================================================
resource_groups = {
  main = {
    name        = "jsr-002-Azure-INT-RG-Bank-Prod"
    location    = "centralindia"
    managed_by  = null
    create_lock = true
    lock_level  = "CanNotDelete"
    lock_name   = "rg-lock"
    tags        = {}
  }
}

# =============================================================================
# VIRTUAL NETWORKS (all arguments)
# =============================================================================
vnets = {
  main = {
    name                         = "jsr-002-Azure-INT-VNet-Bank-Prod"
    resource_group_name           = "jsr-002-Azure-INT-RG-Bank-Prod"
    location                     = "centralindia"
    address_space                 = ["10.0.0.0/16"]
    dns_servers                   = []
    create_nsg                    = true
    nsg_per_subnet                = false
    create_private_endpoint_subnet = true
    private_endpoint_subnet_prefix = "10.0.254.0/24"
    subnets = {
      web = {
        name                   = "snet-web"
        address_prefixes       = ["10.0.1.0/24"]
        allow_private_endpoint  = false
        service_endpoints       = []
        delegation             = null
      }
      app = {
        name             = "snet-app"
        address_prefixes  = ["10.0.2.0/24"]
        allow_private_endpoint = false
        service_endpoints = []
        delegation       = null
      }
      data = {
        name             = "snet-data"
        address_prefixes  = ["10.0.3.0/24"]
        allow_private_endpoint = false
        service_endpoints = []
        delegation       = null
      }
      bastion = {
        name                   = "AzureBastionSubnet"
        address_prefixes       = ["10.0.5.0/26"]
        allow_private_endpoint = false
        service_endpoints     = []
        delegation            = null
      }
    }
    nsg_rules = {
      allow_ssh = {
        name                        = "AllowSSH"
        priority                    = 100
        direction                   = "Inbound"
        access                      = "Allow"
        protocol                    = "Tcp"
        source_port_range           = "*"
        destination_port_range      = "22"
        source_address_prefix       = "VirtualNetwork"
        destination_address_prefix  = "*"
        source_address_prefixes     = []
        destination_address_prefixes = []
        description                 = "Allow SSH from VNet"
      }
      allow_rdp = {
        name                        = "AllowRDP"
        priority                    = 110
        direction                   = "Inbound"
        access                      = "Allow"
        protocol                    = "Tcp"
        source_port_range           = "*"
        destination_port_range      = "3389"
        source_address_prefix       = "VirtualNetwork"
        destination_address_prefix  = "*"
        source_address_prefixes     = []
        destination_address_prefixes = []
        description                 = "Allow RDP from VNet"
      }
    }
    tags = {}
  }
}

# =============================================================================
# PUBLIC IPs (all arguments)
# =============================================================================
public_ips = {
  bastion = {
    name                    = "jsr-002-Azure-INT-PIP-Bastion-Prod"
    resource_group_name     = "jsr-002-Azure-INT-RG-Bank-Prod"
    location                = "centralindia"
    allocation_method       = "Static"
    sku                     = "Standard"
    sku_tier                = "Regional"
    zones                   = []
    ip_version              = "IPv4"
    domain_name_label       = null
    domain_name_label_scope = null
    ddos_protection_mode    = "VirtualNetworkInherited"
    ddos_protection_plan_id = null
    edge_zone               = null
    idle_timeout_in_minutes = 4
    ip_tags                 = {}
    public_ip_prefix_id     = null
    reverse_fqdn            = null
    tags                    = {}
  }
}

# =============================================================================
# STORAGE ACCOUNTS (all arguments; prod: versioning, lock)
# =============================================================================
storage_accounts = {
  main = {
    name                                 = "jsr002azureintstobankprod"
    resource_group_name                  = "jsr-002-Azure-INT-RG-Bank-Prod"
    location                             = "centralindia"
    account_tier                         = "Standard"
    account_replication_type             = "LRS"
    account_kind                         = "StorageV2"
    access_tier                          = "Hot"
    enable_https_traffic_only            = true
    min_tls_version                      = "TLS1_2"
    allow_nested_items_to_be_public      = false
    public_network_access_enabled       = false
    shared_access_key_enabled            = true
    network_rules                        = null
    blob_soft_delete_retention_days      = 7
    container_soft_delete_retention_days = 7
    enable_blob_versioning               = true
    last_access_time_enabled             = false
    create_delete_lock                   = true
    lock_level                           = "CanNotDelete"
    containers = {
      data = { name = "data", access_type = "private", metadata = {} }
    }
    tags = {}
  }
}

# =============================================================================
# KEY VAULTS (all arguments; prod: lock)
# =============================================================================
key_vaults = {
  main = {
    name                          = "jsr-002-kv-bankprod"
    resource_group_name           = "jsr-002-Azure-INT-RG-Bank-Prod"
    location                      = "centralindia"
    sku_name                      = "standard"
    enabled_for_disk_encryption   = false
    enabled_for_deployment       = false
    enabled_for_template_deployment = false
    enable_rbac_authorization    = true
    soft_delete_retention_days   = 90
    purge_protection_enabled     = true
    public_network_access_enabled = false
    network_acls = {
      default_action             = "Deny"
      bypass                     = "AzureServices"
      ip_rules                   = []
      virtual_network_subnet_ids = []
    }
    create_delete_lock = true
    lock_level         = "CanNotDelete"
    tags = {}
  }
}

key_vault_secrets = {}

# =============================================================================
# SQL SERVERS (use TF_VAR or Key Vault for admin password in prod)
# =============================================================================
sql_servers = {
  main = {
    name                           = "jsr-002-azure-int-sql-bank-prod"
    resource_group_name            = "jsr-002-Azure-INT-RG-Bank-Prod"
    location                       = "centralindia"
    version                        = "12.0"
    administrator_login            = "sqladmin"
    administrator_login_password   = "SampleProdSqlPass123!@#"
    minimum_tls_version            = "1.2"
    public_network_access_enabled  = false
    azuread_administrator          = null
    firewall_rules                 = {}
    databases = {
      appdb = {
        name                     = "appdb"
        collation                = "SQL_Latin1_General_CP1_CI_AS"
        license_type             = "LicenseIncluded"
        max_size_gb              = 50
        sku_name                 = "S0"
        short_term_retention_days = 35
        long_term_retention_policy = null
        tags                     = {}
      }
    }
    tags = {}
  }
}

# # =============================================================================
# # PRIVATE DNS ZONES (vnet_links use vnet_key; root resolves to vnet_id) note: will run in second apply after vnet module  
# # =============================================================================
# private_dns_zones = {
#   blob = {
#     name                = "privatelink.blob.core.windows.net"
#     resource_group_name  = "jsr-002-Azure-INT-RG-Bank-Prod"
#     vnet_links = {
#       main = { vnet_key = "main", registration_enabled = false }
#     }
#     tags = {}
#   }
#   vault = {
#     name                = "privatelink.vaultcore.azure.net"
#     resource_group_name  = "jsr-002-Azure-INT-RG-Bank-Prod"
#     vnet_links = {
#       main = { vnet_key = "main", registration_enabled = false }
#     }
#     tags = {}
#   }
# }

# =============================================================================
# PRIVATE ENDPOINTS (vnet_key + target_type + target_key; root resolves)
# =============================================================================
private_endpoints = {
  storage_blob = {
    name                        = "jsr-002-pe-storage-blob-prod"
    resource_group_name          = "jsr-002-Azure-INT-RG-Bank-Prod"
    location                     = "centralindia"
    vnet_key                    = "main"
    target_type                  = "storage_account"
    target_key                   = "main"
    subresource_names            = ["blob"]
    private_dns_zone_id         = null
    private_dns_zone_group_name  = "default"
    tags                         = {}
  }
  keyvault = {
    name                        = "jsr-002-pe-kv-prod"
    resource_group_name         = "jsr-002-Azure-INT-RG-Bank-Prod"
    location                    = "centralindia"
    vnet_key                   = "main"
    target_type                 = "key_vault"
    target_key                  = "main"
    subresource_names           = ["vault"]
    private_dns_zone_id        = null
    private_dns_zone_group_name = "default"
    tags                        = {}
  }
}

# =============================================================================
# CONTAINER REGISTRIES (all arguments)
# =============================================================================
registries = {
  main = {
    name                         = "jsr002azureintacrbankprod"
    resource_group_name          = "jsr-002-Azure-INT-RG-Bank-Prod"
    location                     = "centralindia"
    sku                          = "Standard"
    admin_enabled                = false
    public_network_access_enabled = true
    quarantine_policy_enabled    = false
    anonymous_pull_enabled        = false
    data_endpoint_enabled         = false
    network_rule_bypass_option   = "AzureServices"
    network_rule_set             = null
    encryption                   = null
    tags                         = {}
  }
}

# =============================================================================
# BASTION HOSTS (vnet_key + subnet_key + public_ip_key; root resolves)
# =============================================================================
bastion_hosts = {
  main = {
    name                   = "jsr-002-Azure-INT-Bastion-Bank-Prod"
    resource_group_name     = "jsr-002-Azure-INT-RG-Bank-Prod"
    location                = "centralindia"
    vnet_key                = "main"
    subnet_key              = "bastion"
    public_ip_key           = "bastion"
    copy_paste_enabled      = true
    file_copy_enabled       = false
    ip_connect_enabled      = true
    scale_units             = 2
    shareable_link_enabled  = false
    tunneling_enabled       = false
    tags                    = {}
  }
}

# =============================================================================
# NAT GATEWAYS (all arguments)
# =============================================================================
nat_gateways = {
  main = {
    name                    = "jsr-002-Azure-INT-NAT-Bank-Prod"
    resource_group_name     = "jsr-002-Azure-INT-RG-Bank-Prod"
    location                = "centralindia"
    idle_timeout_in_minutes = 4
    sku_name                = "Standard"
    zones                   = []
    tags                    = {}
  }
}

user_assigned_identities = {
  app = {
    name                = "jsr-002-Azure-INT-UAI-Bank-Prod"
    resource_group_name = "jsr-002-Azure-INT-RG-Bank-Prod"
    location            = "centralindia"
    tags                = {}
  }
}

# =============================================================================
# MYSQL FLEXIBLE SERVERS (use TF_VAR or Key Vault for administrator_password in prod)
# =============================================================================
mysql_servers = {
  main = {
    name                          = "jsr-002-azure-int-mysql-bank-prod"
    resource_group_name           = "jsr-002-Azure-INT-RG-Bank-Prod"
    location                      = "centralindia"
    administrator_login           = "mysqladmin"
    administrator_password        = "SampleProdMysqlPass123!@#"
    sku_name                      = "GP_Standard_D2ds_v4"
    version                       = "8.0.21"
    storage_gb                    = 128
    zone                          = null
    backup_retention_days          = 35
    geo_redundant_backup_enabled  = true
    public_network_access_enabled = false
    delegated_subnet_id           = null
    private_dns_zone_id           = null
    firewall_rules                = {}
    tags                          = {}
  }
}

# =============================================================================
# REDIS (all arguments; prod: no public access when using PE)
# =============================================================================
redis_caches = {
  main = {
    name                         = "jsr-002-azure-int-redis-bank-prod"
    resource_group_name          = "jsr-002-Azure-INT-RG-Bank-Prod"
    location                     = "centralindia"
    sku_name                     = "Standard"
    family                       = "C"
    capacity                     = 1
    enable_non_ssl_port          = false
    minimum_tls_version          = "1.2"
    public_network_access_enabled = false
    redis_configuration          = {}
    subnet_id                    = null
    private_static_ip_address    = null
    zones                        = []
    tags                         = {}
  }
}

# =============================================================================
# LOG ANALYTICS (all arguments; prod: 90-day retention)
# =============================================================================
log_analytics_workspaces = {
  main = {
    name                = "jsr-002-Azure-INT-LAW-Bank-Prod"
    resource_group_name = "jsr-002-Azure-INT-RG-Bank-Prod"
    location            = "centralindia"
    sku                 = "PerGB2018"
    retention_in_days   = 90
    daily_quota_gb     = null
    tags                = {}
  }
}

# =============================================================================
# APPLICATION INSIGHTS (all arguments)
# =============================================================================
app_insights = {
  main = {
    name                = "jsr-002-Azure-INT-AppInsights-Bank-Prod"
    resource_group_name = "jsr-002-Azure-INT-RG-Bank-Prod"
    location            = "centralindia"
    application_type    = "web"
    workspace_id        = null
    retention_in_days   = 90
    sampling_percentage = null
    tags                = {}
  }
}

# =============================================================================
# APP SERVICE PLANS (all arguments; prod: P1v2)
# =============================================================================
app_service_plans = {
  main = {
    name                = "jsr-002-Azure-INT-ASP-Bank-Prod"
    resource_group_name = "jsr-002-Azure-INT-RG-Bank-Prod"
    location            = "centralindia"
    os_type             = "Linux"
    sku_name            = "P1v2"
    tags                = {}
  }
}

# =============================================================================
# WEB APPS - app_service_plan_key resolved in app-service module
# =============================================================================
web_apps = {
  sample = {
    name                 = "jsr-002-Azure-INT-WebApp-Bank-Prod"
    resource_group_name  = "jsr-002-Azure-INT-RG-Bank-Prod"
    location             = "centralindia"
    app_service_plan_key = "main"
    os_type              = "Linux"
    https_only           = true
    ftps_state           = "Disabled"
    minimum_tls_version  = "1.2"
    always_on            = true
    app_settings         = { "WEBSITE_RUN_FROM_PACKAGE" = "" }
    connection_string    = []
    identity_type        = "SystemAssigned"
    identity_ids         = []
    tags                 = {}
  }
}

# =============================================================================
# FUNCTION APPS (storage_account_key + app_service_plan_key; root resolves)
# =============================================================================
function_apps = {
  sample = {
    name                 = "jsr-002-azure-int-func-bank-prod"
    resource_group_name  = "jsr-002-Azure-INT-RG-Bank-Prod"
    location             = "centralindia"
    storage_account_key  = "main"
    app_service_plan_key = "main"
    os_type              = "Linux"
    version              = "~4"
    https_only           = true
    ftps_state           = "Disabled"
    minimum_tls_version  = "1.2"
    app_settings         = {}
    identity_type        = "SystemAssigned"
    identity_ids         = []
    tags                 = {}
  }
}

# =============================================================================
# LOGIC APPS (storage_account_key + app_service_plan_key; root resolves)
# =============================================================================
logic_apps = {
  sample = {
    name                 = "jsr-002-azure-int-logic-bank-prod"
    resource_group_name   = "jsr-002-Azure-INT-RG-Bank-Prod"
    location              = "centralindia"
    storage_account_key   = "main"
    app_service_plan_key  = "main"
    tags                  = {}
  }
}

# =============================================================================
# API MANAGEMENT (all arguments; prod: Standard_1)
# =============================================================================
api_managements = {
  main = {
    name                         = "jsr-002-Azure-INT-APIM-Bank-Prod"
    resource_group_name          = "jsr-002-Azure-INT-RG-Bank-Prod"
    location                     = "centralindia"
    publisher_name               = "Banking Team"
    publisher_email              = "team@company.com"
    sku_name                     = "Standard_1"
    subnet_id                    = null
    public_network_access_enabled = true
    identity_type                = "SystemAssigned"
    identity_ids                 = []
    tags                         = {}
  }
}

# =============================================================================
# AKS CLUSTERS (default_node_pool.vnet_key + subnet_key; root resolves vnet_subnet_id)
# =============================================================================
aks_clusters = {
  main = {
    name                 = "jsr-002-azure-int-aks-bank-prod"
    resource_group_name   = "jsr-002-Azure-INT-RG-Bank-Prod"
    location              = "centralindia"
    dns_prefix            = "jsr002aks"
    default_node_pool = {
      name                 = "default"
      vm_size              = "Standard_D2s_v3"
      node_count           = 2
      enable_auto_scaling  = true
      min_count            = 2
      max_count            = 5
      vnet_key             = "main"
      subnet_key           = "app"
    }
    identity_type          = "SystemAssigned"
    identity_ids           = []
    enable_azure_rbac      = true
    admin_group_object_ids = []
    network_profile = {
      network_plugin     = "azure"
      network_policy    = "azure"
      load_balancer_sku = "standard"
    }
    tags = {}
  }
}

# =============================================================================
# RECOVERY SERVICES VAULT (all arguments; prod: lock)
# =============================================================================
recovery_services_vaults = {
  main = {
    name                = "jsr-002-Azure-INT-RSV-Bank-Prod"
    resource_group_name = "jsr-002-Azure-INT-RG-Bank-Prod"
    location            = "centralindia"
    sku                 = "Standard"
    soft_delete_enabled = true
    create_lock         = true
    lock_level          = "CanNotDelete"
    tags                = {}
  }
}

# =============================================================================
# LINUX VMs - vnet_key + subnet_key resolve to subnet_id in root.
# Use TF_VAR or Key Vault for password in prod; sample uses password auth for apply to succeed.
# =============================================================================
vms = {
  sample = {
    name                 = "jsr-002-Azure-LIN-INT-VM-Bank-Prod"
    resource_group_name  = "jsr-002-Azure-INT-RG-Bank-Prod"
    location             = "centralindia"
    size                 = "Standard_B2s"
    vnet_key             = "main"
    subnet_key           = "app"
    admin_username       = "azureuser"
    admin_password      = "SampleProdPass123!@#"
    disable_password_authentication = false
    admin_ssh_key        = []
    create_public_ip       = false
    private_ip_address     = null
    nsg_id                 = null
    accelerated_networking = false
    os_disk = {
      caching                   = "ReadWrite"
      storage_account_type      = "Premium_LRS"
      disk_size_gb              = null
      write_accelerator_enabled = false
    }
    source_image_reference = {
      publisher = "Canonical"
      offer     = "0001-com-ubuntu-server-jammy"
      sku       = "22_04-lts"
      version   = "latest"
    }
    encryption_at_host_enabled = true
    secure_boot_enabled       = true
    vtpm_enabled              = true
    boot_diagnostics          = {}
    identity_type             = "SystemAssigned"
    identity_ids              = []
    availability_zone         = null
    availability_set_id       = null
    enable_aad_login_extension = true
    custom_data               = null
    computer_name             = null
    tags                      = {}
  }
}

# =============================================================================
# WINDOWS VMs - vnet_key + subnet_key resolve in root.
# In prod prefer TF_VAR for admin_password; sample value allows apply to succeed.
# =============================================================================
windows_vms = {
  sample = {
    name                 = "jsr-002-Azure-WIN-INT-VM-Bank-Prod"
    resource_group_name  = "jsr-002-Azure-INT-RG-Bank-Prod"
    location             = "centralindia"
    size                 = "Standard_B2s"
    vnet_key             = "main"
    subnet_key           = "app"
    admin_username      = "azureuser"
    admin_password      = "SampleProdPass123!@#"
    create_public_ip     = false
    private_ip_address   = null
    nsg_id               = null
    accelerated_networking = false
    os_disk = {
      name                   = null
      caching                = "ReadWrite"
      storage_account_type   = "Premium_LRS"
      disk_size_gb           = null
      write_accelerator_enabled = false
    }
    source_image_reference = {
      publisher = "MicrosoftWindowsServer"
      offer     = "WindowsServer"
      sku       = "2022-datacenter-azure-edition"
      version   = "latest"
    }
    encryption_at_host_enabled = true
    secure_boot_enabled        = true
    vtpm_enabled               = true
    boot_diagnostics           = {}
    identity_type              = "SystemAssigned"
    identity_ids               = []
    availability_zone          = null
    availability_set_id       = null
    enable_automatic_updates   = true
    patch_mode                 = "AutomaticByOS"
    hotpatching_enabled        = false
    timezone                   = "UTC"
    license_type               = "None"
    winrm_listeners            = []
    enable_aad_login_extension = true
    custom_data                = null
    computer_name              = null
    tags                       = {}
  }
}

additional_tags = {}
