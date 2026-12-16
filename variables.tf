variable "cognitive_account_rai_policies" {
  description = <<EOT
Map of cognitive_account_rai_policies, attributes below
Required:
    - base_policy_name
    - cognitive_account_id
    - name
    - content_filter (block):
        - block_enabled (required)
        - filter_enabled (required)
        - name (required)
        - severity_threshold (optional)
        - source (required)
Optional:
    - mode
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    base_policy_name     = string
    cognitive_account_id = string
    name                 = string
    mode                 = optional(string)
    tags                 = optional(map(string))
    content_filter = list(object({
      block_enabled      = bool
      filter_enabled     = bool
      name               = string
      severity_threshold = optional(string)
      source             = string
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
      for k, v in var.cognitive_account_rai_policies : (
        length(v.content_filter) >= 1
      )
    ])
    error_message = "Each content_filter list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_rai_policies : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_rai_policies : (
        can(regex("^(/[^/]+/[^/]+)+$", v.cognitive_account_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_rai_policies : (
        length(v.base_policy_name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_rai_policies : (
        alltrue([for item in v.content_filter : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_rai_policies : (
        alltrue([for item in v.content_filter : (contains(["Completion", "PostRun", "PostToolCall", "PreRun", "PreToolCall", "Prompt"], item.source))])
      )
    ])
    error_message = "must be one of: \"Completion\", \"PostRun\", \"PostToolCall\", \"PreRun\", \"PreToolCall\", \"Prompt\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_rai_policies : (
        alltrue([for item in v.content_filter : (item.severity_threshold == null || (contains(["High", "Low", "Medium"], item.severity_threshold)))])
      )
    ])
    error_message = "must be one of: \"High\", \"Low\", \"Medium\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_rai_policies : (
        v.mode == null || (contains(["Asynchronous_filter", "Blocking", "Default", "Deferred"], v.mode))
      )
    ])
    error_message = "must be one of: \"Asynchronous_filter\", \"Blocking\", \"Default\", \"Deferred\""
  }
  validation {
    condition = alltrue([
      for k, v in var.cognitive_account_rai_policies : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

