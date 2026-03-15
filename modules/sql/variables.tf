# =============================================================================
# Azure SQL Server & Database - Enterprise Module Variables
# Spec: name, resource_group_name, location, administrator_login, administrator_login_password (required)
# Security: minimum_tls_version, firewall_rules, azuread_administrator (optional)
# =============================================================================

variable "sql_servers" {
  description = "Map of SQL Server configurations; each can contain databases. Keys are logical names."
  type = map(object({
    # Required
    name                = string
    resource_group_name = string
    location            = string
    version             = optional(string, "12.0")
    administrator_login = string
    administrator_login_password = string # sensitive; use TF_VAR or KV

    # Optional - Security
    minimum_tls_version = optional(string, "1.2")
    public_network_access_enabled = optional(bool, false)

    # Optional - Azure AD admin
    azuread_administrator = optional(object({
      login_username = string
      object_id      = string
      tenant_id      = optional(string)
    }), null)

    # Optional - Firewall (restrict to VNet/subnet; avoid 0.0.0.0/0 in prod)
    firewall_rules = optional(map(object({
      name             = string
      start_ip_address = string
      end_ip_address   = string
    })), {})

    # Optional - Databases
    databases = optional(map(object({
      name         = string
      collation    = optional(string, "SQL_Latin1_General_CP1_CI_AS")
      license_type = optional(string, "LicenseIncluded")
      max_size_gb  = optional(number, 2)
      sku_name     = optional(string, "S0")
      short_term_retention_days = optional(number, 7)
      long_term_retention_policy = optional(object({
        weekly_retention  = optional(string)
        monthly_retention = optional(string)
        yearly_retention  = optional(string)
        week_of_year     = optional(number)
      }), null)
      tags = optional(map(string), {})
    })), {})

    # Optional - Tagging
    tags = optional(map(string), {})
  }))
}

variable "common_tags" {
  description = "Common tags merged with each resource's tags."
  type        = map(string)
  default     = {}
}
