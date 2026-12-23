variable "name" {
  type        = string
  description = "Secret store name. By default, the store role can read AWS Secrets Manager secrets whose names start with this value."
}

variable "additional_secret_arns" {
  type        = list(string)
  default     = []
  description = "Additional AWS Secrets Manager secret ARNs the store role can read. Wildcards require a literal prefix in the secret name portion."
  nullable    = false

  validation {
    condition = alltrue([
      for arn in var.additional_secret_arns :
      can(regex("^arn:[a-z0-9-]+:secretsmanager:[a-z0-9-]+:[0-9]{12}:secret:[A-Za-z0-9/_+=.@-][A-Za-z0-9/_+=.@*?-]*$", arn))
    ])
    error_message = "Each additional secret ARN must specify Secrets Manager, a Region, a 12-digit AWS account ID, and a secret name that starts with a literal character before any wildcard."
  }
}

variable "controller_role_arn" {
  type        = string
  description = "ARN of the external-secrets controller's base IAM role. The store role trusts this principal so the controller can assume it (role chaining via spec.provider.aws.role). No static credentials are used."
}

variable "kind" {
  type        = string
  default     = "SecretStore"
  description = "SecretStore (namespaced) or ClusterSecretStore (cluster-wide)."

  validation {
    condition     = contains(["SecretStore", "ClusterSecretStore"], var.kind)
    error_message = "kind must be SecretStore or ClusterSecretStore."
  }
}

variable "namespace" {
  type        = string
  default     = "kube-system"
  description = "Namespace for a SecretStore (ignored for ClusterSecretStore)."
}

variable "region" {
  type        = string
  default     = ""
  description = "AWS region for the SecretsManager provider; defaults to the current region when empty."
}

variable "external_secrets_api_version" {
  type        = string
  default     = "external-secrets.io/v1"
  description = "apiVersion for the SecretStore/ClusterSecretStore resource (chart 2.8.0 ships external-secrets.io/v1)."
}

variable "prefix" {
  type        = string
  default     = ""
  description = "Uniqueness prefix for the store's global IAM role name (needed for multi-region setups since IAM is global)."
}

variable "store_role_name_prefix" {
  type        = string
  default     = "external-secrets-store-"
  description = "Naming prefix for the store IAM role. Must match the controller's store_role_name_prefix so the controller's sts:AssumeRole grant covers it."
}
