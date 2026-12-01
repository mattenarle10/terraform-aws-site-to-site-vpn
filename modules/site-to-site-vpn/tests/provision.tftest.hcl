mock_provider "aws" {
  override_during = plan
  source          = "tests/mocks"
}

run "wires_two_vpns_to_inspection_route_tables" {
  command = apply

  assert {
    condition     = length(aws_customer_gateway.peer) == 2 && length(aws_vpn_connection.peer) == 2
    error_message = "Expect one customer gateway and one VPN connection per peer."
  }

  assert {
    condition = alltrue([
      for name, vpn in aws_vpn_connection.peer :
      vpn.transit_gateway_id == "tgw-00000000000000001" &&
      vpn.preshared_key_storage == "SecretsManager" &&
      vpn.static_routes_only == false &&
      vpn.tunnel1_inside_cidr == var.network.peers[name].tunnel1_inside_cidr &&
      vpn.tunnel2_inside_cidr == var.network.peers[name].tunnel2_inside_cidr
    ])
    error_message = "Each VPN must use the profile's tunnels, dynamic routing, and Secrets Manager."
  }

  assert {
    condition = alltrue([
      for name, vpn in aws_vpn_connection.peer :
      aws_ec2_transit_gateway_route_table_association.hybrid[name].transit_gateway_route_table_id == "tgw-rtb-00000000000000001" &&
      aws_ec2_transit_gateway_route_table_association.hybrid[name].transit_gateway_attachment_id == vpn.transit_gateway_attachment_id &&
      aws_ec2_transit_gateway_route_table_propagation.inspection_return[name].transit_gateway_route_table_id == "tgw-rtb-00000000000000002" &&
      aws_ec2_transit_gateway_route_table_propagation.inspection_return[name].transit_gateway_attachment_id == vpn.transit_gateway_attachment_id
    ])
    error_message = "Each VPN must enter through the hybrid table and advertise into the inspection return table."
  }

  assert {
    condition     = output.aws_side_asn == 65101
    error_message = "The router handoff must use the ASN from the existing Transit Gateway."
  }
}

run "removes_owned_vpns_when_peers_are_empty" {
  command = apply

  variables {
    network = {
      transit_gateway_id   = "tgw-00000000000000001"
      hybrid_table_id      = "tgw-rtb-00000000000000001"
      inspection_return_id = "tgw-rtb-00000000000000002"
      peers                = {}
    }
  }

  assert {
    condition = (
      length(aws_customer_gateway.peer) == 0 &&
      length(aws_vpn_connection.peer) == 0 &&
      length(aws_ec2_transit_gateway_route_table_association.hybrid) == 0 &&
      length(aws_ec2_transit_gateway_route_table_propagation.inspection_return) == 0
    )
    error_message = "An empty peer map must remove all four resource kinds."
  }
}

run "rejects_automatic_association" {
  command = plan

  override_data {
    target = data.aws_ec2_transit_gateway.existing
    values = {
      amazon_side_asn                 = 65101
      owner_id                        = "111122223333"
      default_route_table_association = "enable"
      default_route_table_propagation = "disable"
    }
  }

  expect_failures = [data.aws_ec2_transit_gateway.existing]
}

run "rejects_a_route_table_from_another_gateway" {
  command = plan

  override_data {
    target = data.aws_ec2_transit_gateway_route_table.existing["hybrid"]
    values = {
      transit_gateway_id = "tgw-00000000000000002"
    }
  }

  expect_failures = [data.aws_ec2_transit_gateway_route_table.existing]
}

run "rejects_reserved_tunnel_cidr" {
  command = plan

  variables {
    network = {
      transit_gateway_id   = "tgw-00000000000000001"
      hybrid_table_id      = "tgw-rtb-00000000000000001"
      inspection_return_id = "tgw-rtb-00000000000000002"
      peers = {
        carrier-a = {
          public_ip           = "192.0.2.10"
          customer_asn        = 65050
          tunnel1_inside_cidr = "169.254.169.252/30"
          tunnel2_inside_cidr = "169.254.100.4/30"
        }
      }
    }
  }

  expect_failures = [var.network]
}
