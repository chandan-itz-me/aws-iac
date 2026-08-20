variable "name" {
  description = "Name applied to the certificate tags."
  type        = string
}

variable "create_certificate" {
  description = "Whether to request a new certificate from ACM."
  type        = bool
  default     = true
}

variable "import_certificate" {
  description = "Whether to import an externally issued certificate instead of requesting one."
  type        = bool
  default     = false
}

variable "domain_name" {
  description = "Fully qualified domain name the certificate is issued for. Required when requesting a certificate."
  type        = string
  default     = null
}

variable "subject_alternative_names" {
  description = "Additional domain names covered by the certificate."
  type        = list(string)
  default     = []
}

variable "validation_method" {
  description = "Method used to validate domain ownership. Valid values: DNS, EMAIL."
  type        = string
  default     = "DNS"

  validation {
    condition     = contains(["DNS", "EMAIL"], var.validation_method)
    error_message = "validation_method must be either 'DNS' or 'EMAIL'."
  }
}

variable "key_algorithm" {
  description = "Algorithm of the public and private key pair, for example RSA_2048 or EC_prime256v1."
  type        = string
  default     = null
}

variable "validation_options" {
  description = "Domain validation options used with EMAIL validation."
  type = list(object({
    domain_name       = string
    validation_domain = string
  }))
  default = []
}

variable "validate_certificate" {
  description = "Whether to create Route53 validation records and wait for the certificate to be issued."
  type        = bool
  default     = false
}

variable "zone_id" {
  description = "Route53 hosted zone id used for validation records when no per-domain zone is supplied."
  type        = string
  default     = null
}

variable "zone_ids" {
  description = "Per-domain Route53 hosted zone ids, keyed by domain name without any wildcard prefix."
  type        = map(string)
  default     = {}
}

variable "validation_record_ttl" {
  description = "TTL in seconds of the Route53 validation records."
  type        = number
  default     = 60
}

variable "validation_record_allow_overwrite" {
  description = "Whether validation records may overwrite existing records with the same name."
  type        = bool
  default     = true
}

variable "private_key" {
  description = "PEM encoded private key of the imported certificate."
  type        = string
  default     = null
  sensitive   = true
}

variable "certificate_body" {
  description = "PEM encoded body of the imported certificate."
  type        = string
  default     = null
  sensitive   = true
}

variable "certificate_chain" {
  description = "PEM encoded chain of the imported certificate."
  type        = string
  default     = null
  sensitive   = true
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
