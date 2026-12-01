resource "aws_ec2_transit_gateway_route_table_association" "hybrid" {
  for_each = aws_vpn_connection.peer

  transit_gateway_attachment_id  = each.value.transit_gateway_attachment_id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.existing["hybrid"].id
}

resource "aws_ec2_transit_gateway_route_table_propagation" "inspection_return" {
  for_each = aws_vpn_connection.peer

  transit_gateway_attachment_id  = each.value.transit_gateway_attachment_id
  transit_gateway_route_table_id = data.aws_ec2_transit_gateway_route_table.existing["inspection_return"].id
}
