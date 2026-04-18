variable "aws_region" {
  description = "AWS region to deploy the networking account resources into."
  type        = string
}

variable "tags" {
  description = "Tags applied to created resources."
  type        = map(string)
  default     = {}
}

variable "tgw_name" {
  description = "Name tag for the Transit Gateway."
  type        = string
  default     = "rebet-central-tgw"
}

variable "tgw_amazon_side_asn" {
  description = "Private ASN for the Amazon side of the TGW."
  type        = number
  default     = 64512
}

variable "tgw_auto_accept_shared_attachments" {
  description = "Whether to auto-accept cross-account attachments. Valid values: enable|disable."
  type        = string
  default     = "disable"
  validation {
    condition     = contains(["enable", "disable"], var.tgw_auto_accept_shared_attachments)
    error_message = "tgw_auto_accept_shared_attachments must be enable or disable."
  }
}

variable "tgw_default_route_table_association" {
  description = "Whether to automatically associate attachments with the default TGW route table. Valid values: enable|disable."
  type        = string
  default     = "disable"
  validation {
    condition     = contains(["enable", "disable"], var.tgw_default_route_table_association)
    error_message = "tgw_default_route_table_association must be enable or disable."
  }
}

variable "tgw_default_route_table_propagation" {
  description = "Whether to automatically propagate attachment routes to the default TGW route table. Valid values: enable|disable."
  type        = string
  default     = "disable"
  validation {
    condition     = contains(["enable", "disable"], var.tgw_default_route_table_propagation)
    error_message = "tgw_default_route_table_propagation must be enable or disable."
  }
}

variable "tgw_dns_support" {
  description = "Whether DNS support is enabled. Valid values: enable|disable."
  type        = string
  default     = "enable"
  validation {
    condition     = contains(["enable", "disable"], var.tgw_dns_support)
    error_message = "tgw_dns_support must be enable or disable."
  }
}

variable "tgw_vpn_ecmp_support" {
  description = "Whether VPN Equal Cost Multi-Path (ECMP) support is enabled. Valid values: enable|disable."
  type        = string
  default     = "enable"
  validation {
    condition     = contains(["enable", "disable"], var.tgw_vpn_ecmp_support)
    error_message = "tgw_vpn_ecmp_support must be enable or disable."
  }
}

variable "enable_tgw_ram_share" {
  description = "If true, creates an AWS RAM share for the TGW and associates principals."
  type        = bool
  default     = true
}

variable "tgw_ram_share_name" {
  description = "AWS RAM resource share name used to share the TGW to other accounts."
  type        = string
  default     = "rebet-central-tgw-share"
}

variable "tgw_share_principals" {
  description = "List of RAM principals: AWS account IDs (12 digits) and/or full Organizations ARNs (organization or OU). Bare org/OU ids without the arn:aws:organizations::... form are not accepted by RAM."
  type        = list(string)
  default     = []
}

variable "networking_outputs_secret_key" {
  description = "If non-empty, writes outputs to existing secret `/tgw/<key>` (e.g. `/tgw/hub`). Second segment only — no slashes. Secret must already exist in this account."
  type        = string
  default     = ""

  validation {
    condition     = var.networking_outputs_secret_key == "" || !startswith(var.networking_outputs_secret_key, "/") && !strcontains(var.networking_outputs_secret_key, "/")
    error_message = "networking_outputs_secret_key must be empty or one segment (e.g. hub) for secret name /tgw/<key>."
  }
}

