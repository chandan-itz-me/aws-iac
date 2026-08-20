variable "name" {
  description = "Name prefix applied to every subnet, route table and subnet group created by this module."
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC the subnets are created in."
  type        = string
}

variable "public_subnets" {
  description = "Public subnets keyed by a stable name. Each entry defines its CIDR block, availability zone and optional IPv6 prefix, tags and public IP behaviour."
  type = map(object({
    cidr_block                      = string
    availability_zone               = string
    ipv6_cidr_block                 = optional(string)
    assign_ipv6_address_on_creation = optional(bool, false)
    map_public_ip_on_launch         = optional(bool)
    tags                            = optional(map(string), {})
  }))
  default = {}
}

variable "private_subnets" {
  description = "Private subnets keyed by a stable name. Each entry defines its CIDR block, availability zone and optional IPv6 prefix and tags."
  type = map(object({
    cidr_block                      = string
    availability_zone               = string
    ipv6_cidr_block                 = optional(string)
    assign_ipv6_address_on_creation = optional(bool, false)
    tags                            = optional(map(string), {})
  }))
  default = {}
}

variable "database_subnets" {
  description = "Database subnets keyed by a stable name. Each entry defines its CIDR block, availability zone and optional IPv6 prefix and tags."
  type = map(object({
    cidr_block                      = string
    availability_zone               = string
    ipv6_cidr_block                 = optional(string)
    assign_ipv6_address_on_creation = optional(bool, false)
    tags                            = optional(map(string), {})
  }))
  default = {}
}

variable "intra_subnets" {
  description = "Intra subnets keyed by a stable name. Intra subnets never receive a default route, so workloads placed there have no internet egress."
  type = map(object({
    cidr_block                      = string
    availability_zone               = string
    ipv6_cidr_block                 = optional(string)
    assign_ipv6_address_on_creation = optional(bool, false)
    tags                            = optional(map(string), {})
  }))
  default = {}
}

variable "map_public_ip_on_launch" {
  description = "Default value for map_public_ip_on_launch on public subnets. Individual subnets may override it."
  type        = bool
  default     = false
}

variable "internet_gateway_id" {
  description = "ID of an internet gateway to use as the default route for the public route table. No public default route is created when null."
  type        = string
  default     = null
}

variable "create_ipv6_default_routes" {
  description = "Whether to add a ::/0 route to the internet gateway on the public route table."
  type        = bool
  default     = false
}

variable "nat_gateway_ids" {
  description = "NAT gateway IDs keyed by availability zone. When private_dedicated_route_table_per_az is true the key must match the subnet availability zone, otherwise the first entry is used for the shared private route table."
  type        = map(string)
  default     = {}
}

variable "private_dedicated_route_table_per_az" {
  description = "Whether to create one private route table per availability zone instead of a single shared one."
  type        = bool
  default     = true
}

variable "database_route_to_nat" {
  description = "Whether the database route table receives a 0.0.0.0/0 route through the first supplied NAT gateway."
  type        = bool
  default     = false
}

variable "create_database_subnet_group" {
  description = "Whether to create an RDS DB subnet group from the database subnets."
  type        = bool
  default     = false
}

variable "database_subnet_group_name" {
  description = "Name of the DB subnet group. Defaults to '<name>-db' when null."
  type        = string
  default     = null
}

variable "create_elasticache_subnet_group" {
  description = "Whether to create an ElastiCache subnet group."
  type        = bool
  default     = false
}

variable "elasticache_subnet_group_name" {
  description = "Name of the ElastiCache subnet group. Defaults to '<name>-cache' when null."
  type        = string
  default     = null
}

variable "elasticache_subnet_tier" {
  description = "Subnet tier used for the ElastiCache subnet group. Valid values: public, private, database, intra."
  type        = string
  default     = "private"

  validation {
    condition     = contains(["public", "private", "database", "intra"], var.elasticache_subnet_tier)
    error_message = "elasticache_subnet_tier must be one of public, private, database or intra."
  }
}

variable "tags" {
  description = "Tags applied to every resource created by this module."
  type        = map(string)
  default     = {}
}
