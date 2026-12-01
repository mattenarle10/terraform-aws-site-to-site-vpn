mock_data "aws_caller_identity" {
  defaults = {
    account_id = "111122223333"
  }
}

mock_data "aws_ec2_transit_gateway" {
  defaults = {
    amazon_side_asn                 = 65101
    owner_id                        = "111122223333"
    default_route_table_association = "disable"
    default_route_table_propagation = "disable"
  }
}

mock_data "aws_ec2_transit_gateway_route_table" {
  defaults = {
    transit_gateway_id = "tgw-00000000000000001"
  }
}
