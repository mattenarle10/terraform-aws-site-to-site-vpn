resource "aws_customer_gateway" "peer" {
  for_each = var.network.peers

  type       = "ipsec.1"
  ip_address = each.value.public_ip
  bgp_asn    = each.value.customer_asn

  lifecycle {
    precondition {
      condition     = each.value.customer_asn != data.aws_ec2_transit_gateway.existing.amazon_side_asn
      error_message = "The customer ASN must differ from the existing Transit Gateway's AWS-side ASN."
    }
  }

  tags = {
    Name = each.key
  }
}

resource "aws_vpn_connection" "peer" {
  for_each = var.network.peers

  type                  = "ipsec.1"
  customer_gateway_id   = aws_customer_gateway.peer[each.key].id
  transit_gateway_id    = data.aws_ec2_transit_gateway.existing.id
  static_routes_only    = false
  preshared_key_storage = "SecretsManager"

  tunnel1_inside_cidr  = each.value.tunnel1_inside_cidr
  tunnel2_inside_cidr  = each.value.tunnel2_inside_cidr
  tunnel1_ike_versions = ["ikev2"]
  tunnel2_ike_versions = ["ikev2"]

  tags = {
    Name = each.key
  }
}
