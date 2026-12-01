variable "networks" {
  description = "Network profiles keyed by the network_profile custom field on the AFT account request."
  type = map(object({
    transit_gateway_id   = string
    hybrid_table_id      = string
    inspection_return_id = string
    peers = map(object({
      public_ip           = string
      customer_asn        = number
      tunnel1_inside_cidr = string
      tunnel2_inside_cidr = string
    }))
  }))
  nullable = false
}
