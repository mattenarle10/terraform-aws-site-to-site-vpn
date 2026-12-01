data "aws_caller_identity" "current" {}

data "aws_ec2_transit_gateway" "existing" {
  id = var.network.transit_gateway_id

  lifecycle {
    postcondition {
      condition     = self.owner_id == data.aws_caller_identity.current.account_id
      error_message = "Run the VPN customization in the network account that owns the Transit Gateway."
    }

    postcondition {
      condition     = self.default_route_table_association == "disable" && self.default_route_table_propagation == "disable"
      error_message = "This routing design requires a Transit Gateway with both default association and propagation disabled."
    }
  }
}

data "aws_ec2_transit_gateway_route_table" "existing" {
  for_each = {
    hybrid            = var.network.hybrid_table_id
    inspection_return = var.network.inspection_return_id
  }

  id = each.value

  lifecycle {
    postcondition {
      condition     = self.transit_gateway_id == data.aws_ec2_transit_gateway.existing.id
      error_message = "Both route tables must belong to the Transit Gateway selected by this profile."
    }
  }
}
