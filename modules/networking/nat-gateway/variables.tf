variable "name" {
  description = "Name prefix applied to the NAT gateways and their Elastic IPs."
  type        = string
}

variable "public_subnet_ids" {
  description = "Subnet IDs the NAT gateways are placed in, keyed by a stable name. Availability zone names make good keys."
  type        = map(string)
}

variable "single_nat_gateway" {
  description = "Whether to create one shared NAT gateway in the first subnet key instead of one per subnet."
  type        = bool
  default     = false
}

variable "connectivity_type" {
  description = "Connectivity type of the NAT gateways. Valid values: public, private."
  type        = string
  default     = "public"

  validation {
    condition     = contains(["public", "private"], var.connectivity_type)
    error_message = "connectivity_type must be either 'public' or 'private'."
  }
}

variable "allocation_ids" {
  description = "Existing Elastic IP allocation IDs keyed the same way as public_subnet_ids. Any key not present gets a newly allocated Elastic IP."
  type        = map(string)
  default     = {}
}

variable "private_ips" {
  description = "Private IPv4 addresses to assign to the NAT gateways, keyed the same way as public_subnet_ids. Only used when connectivity_type is private."
  type        = map(string)
  default     = {}
}

variable "availability_zones" {
  description = "Availability zone of each subnet key, used to build the nat_gateway_ids_by_az output. Keys not present fall back to the subnet key itself."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
