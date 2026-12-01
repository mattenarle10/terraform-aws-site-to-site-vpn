variable "account_id" {
  description = "AWS account expected to own the Transit Gateway."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "Use the 12-digit AWS network account ID."
  }
}

variable "aws_region" {
  description = "AWS Region containing the existing Transit Gateway."
  type        = string
  nullable    = false
}

variable "network" {
  description = "Existing Transit Gateway routing and the Site-to-Site VPN peers to create."
  type = object({
    transit_gateway_id   = string
    hybrid_table_id      = string
    inspection_return_id = string
    peers = map(object({
      public_ip           = string
      customer_asn        = number
      tunnel1_inside_cidr = string
      tunnel2_inside_cidr = string
    }))
  })
  nullable = false
}
