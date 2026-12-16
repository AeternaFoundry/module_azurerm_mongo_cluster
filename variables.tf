variable "mongo_clusters" {
  description = <<EOT
Map of mongo_clusters, attributes below
Required:
    - location
    - name
    - resource_group_name
Optional:
    - administrator_password
    - administrator_password_key_vault_id (with administrator_password_key_vault_secret_name, reads administrator_password from Key Vault instead)
    - administrator_password_key_vault_secret_name (with administrator_password_key_vault_id, reads administrator_password from Key Vault instead)
    - administrator_username
    - authentication_methods
    - compute_tier
    - cosmos_db_network_bypass_enabled
    - create_mode
    - data_api_mode_enabled
    - high_availability_mode
    - preview_features
    - public_network_access
    - shard_count
    - source_location
    - source_server_id
    - storage_size_in_gb
    - storage_type
    - tags
    - version
    - customer_managed_key (block):
        - key_vault_key_id (required)
        - user_assigned_identity_id (required)
    - identity (block):
        - identity_ids (required)
        - type (required)
    - restore (block):
        - point_in_time_utc (required)
        - source_id (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                                     = string
    name                                         = string
    resource_group_name                          = string
    administrator_password                       = optional(string)
    administrator_password_key_vault_id          = optional(string)
    administrator_password_key_vault_secret_name = optional(string)
    administrator_username                       = optional(string)
    authentication_methods                       = optional(set(string))
    compute_tier                                 = optional(string)
    cosmos_db_network_bypass_enabled             = optional(bool)
    create_mode                                  = optional(string)
    data_api_mode_enabled                        = optional(bool)
    high_availability_mode                       = optional(string)
    preview_features                             = optional(list(string))
    public_network_access                        = optional(string)
    shard_count                                  = optional(number)
    source_location                              = optional(string)
    source_server_id                             = optional(string)
    storage_size_in_gb                           = optional(number)
    storage_type                                 = optional(string)
    tags                                         = optional(map(string))
    version                                      = optional(string)
    customer_managed_key = optional(object({
      key_vault_key_id          = string
      user_assigned_identity_id = string
    }))
    identity = optional(object({
      identity_ids = set(string)
      type         = string
    }))
    restore = optional(object({
      point_in_time_utc = string
      source_id         = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        (v.administrator_password_key_vault_id == null) == (v.administrator_password_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both administrator_password_key_vault_id and administrator_password_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        can(regex("^[a-z\\d]([-a-z\\d]{1,38}[a-z\\d])$", v.name))
      )
    ])
    error_message = "`name` must be between 3 and 40 characters. It can contain only lowercase letters, numbers, and hyphens (-). It must start and end with a lowercase letter or number."
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.administrator_username == null || (length(v.administrator_username) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.create_mode == null || (contains(["Default", "GeoReplica", "PointInTimeRestore"], v.create_mode))
      )
    ])
    error_message = "must be one of: \"Default\", \"GeoReplica\", \"PointInTimeRestore\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.customer_managed_key == null || (can(regex("^(/[^/]+/[^/]+)+$", v.customer_managed_key.user_assigned_identity_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.identity == null || (contains(["UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.identity == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))]))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.preview_features == null || (alltrue([for x in v.preview_features : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.restore == null || (can(regex("^(/[^/]+/[^/]+)+$", v.restore.source_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.shard_count == null || (v.shard_count >= 1)
      )
    ])
    error_message = "must be at least 1"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.source_location == null || (length(v.source_location) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.source_server_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.source_server_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.administrator_password == null || (length(v.administrator_password) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.authentication_methods == null || (alltrue([for x in v.authentication_methods : contains(["MicrosoftEntraID", "NativeAuth"], x)]))
      )
    ])
    error_message = "must be one of: \"MicrosoftEntraID\", \"NativeAuth\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.compute_tier == null || (contains(["Free", "M10", "M20", "M25", "M30", "M40", "M50", "M60", "M80", "M200"], v.compute_tier))
      )
    ])
    error_message = "must be one of: \"Free\", \"M10\", \"M20\", \"M25\", \"M30\", \"M40\", \"M50\", \"M60\", \"M80\", \"M200\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.high_availability_mode == null || (contains(["Disabled", "ZoneRedundantPreferred"], v.high_availability_mode))
      )
    ])
    error_message = "must be one of: \"Disabled\", \"ZoneRedundantPreferred\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.public_network_access == null || (contains(["Disabled", "Enabled"], v.public_network_access))
      )
    ])
    error_message = "must be one of: \"Disabled\", \"Enabled\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.storage_size_in_gb == null || (v.storage_size_in_gb >= 32 && v.storage_size_in_gb <= 32768)
      )
    ])
    error_message = "must be between 32 and 32768"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.storage_type == null || (contains(["PremiumSSD", "PremiumSSDv2"], v.storage_type))
      )
    ])
    error_message = "must be one of: \"PremiumSSD\", \"PremiumSSDv2\""
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  validation {
    condition = alltrue([
      for k, v in var.mongo_clusters : (
        v.version == null || (contains(["5.0", "6.0", "7.0", "8.0"], v.version))
      )
    ])
    error_message = "must be one of: \"5.0\", \"6.0\", \"7.0\", \"8.0\""
  }
  # Note: 6 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

