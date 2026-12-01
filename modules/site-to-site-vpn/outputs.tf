output "aws_side_asn" {
  description = "Remote BGP ASN for the customer routers."
  value       = data.aws_ec2_transit_gateway.existing.amazon_side_asn
}

output "router_handoff" {
  description = "VPN IDs and tunnel addresses by peer."
  value = {
    for name, vpn in aws_vpn_connection.peer : name => {
      vpn_id = vpn.id
      tunnels = [
        {
          aws_outside_ip     = vpn.tunnel1_address
          aws_inside_ip      = vpn.tunnel1_vgw_inside_address
          customer_inside_ip = vpn.tunnel1_cgw_inside_address
        },
        {
          aws_outside_ip     = vpn.tunnel2_address
          aws_inside_ip      = vpn.tunnel2_vgw_inside_address
          customer_inside_ip = vpn.tunnel2_cgw_inside_address
        },
      ]
    }
  }
}
