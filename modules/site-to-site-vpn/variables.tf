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

  validation {
    condition     = var.network.hybrid_table_id != var.network.inspection_return_id
    error_message = "Use separate hybrid and inspection return route tables."
  }

  validation {
    condition = alltrue([
      for peer in values(var.network.peers) :
      can(cidrnetmask("${peer.public_ip}/32")) &&
      floor(peer.customer_asn) == peer.customer_asn &&
      peer.customer_asn >= 1 && peer.customer_asn <= 2147483647
    ])
    error_message = "Each peer requires an IPv4 address and an integer customer ASN between 1 and 2147483647."
  }

  validation {
    condition = alltrue([
      for cidr in flatten([
        for peer in values(var.network.peers) : [peer.tunnel1_inside_cidr, peer.tunnel2_inside_cidr]
        ]) : try(
        startswith(cidr, "169.254.") && cidr == "${cidrhost(cidr, 0)}/30" &&
        !contains([
          "169.254.0.0/30", "169.254.1.0/30", "169.254.2.0/30", "169.254.3.0/30",
          "169.254.4.0/30", "169.254.5.0/30", "169.254.169.252/30"
        ], cidr),
        false
      )
    ])
    error_message = "Tunnel CIDRs must be aligned, non-reserved /30 networks within 169.254.0.0/16."
  }

  validation {
    condition = length(distinct(flatten([
      for peer in values(var.network.peers) : [peer.tunnel1_inside_cidr, peer.tunnel2_inside_cidr]
    ]))) == 2 * length(var.network.peers)
    error_message = "Assign a separate inside CIDR to each tunnel in this deployment."
  }
}
