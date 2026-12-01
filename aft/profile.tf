data "aws_ssm_parameter" "network_profile" {
  name = "/aft/account-request/custom-fields/network_profile"

  lifecycle {
    postcondition {
      condition     = contains(keys(var.networks), self.insecure_value)
      error_message = "The network_profile parameter must name a profile listed in networks.auto.tfvars."
    }
  }
}

locals {
  network = var.networks[data.aws_ssm_parameter.network_profile.insecure_value]
}
