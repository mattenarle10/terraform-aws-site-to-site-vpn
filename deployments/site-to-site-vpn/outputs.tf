output "aws_side_asn" {
  description = "Remote BGP ASN for the customer routers."
  value       = module.site_to_site_vpn.aws_side_asn
}

output "router_handoff" {
  description = "VPN IDs and tunnel addresses by peer."
  value       = module.site_to_site_vpn.router_handoff
}
