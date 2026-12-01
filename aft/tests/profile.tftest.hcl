mock_provider "aws" {
  override_during = plan
  source          = "tests/mocks"

  mock_data "aws_ssm_parameter" {
    defaults = {
      insecure_value = "network-a"
    }
  }
}

run "selects_the_profile_and_passes_its_peers_to_the_module" {
  command = apply

  assert {
    condition     = output.aws_side_asn == 65101 && toset(keys(output.router_handoff)) == toset(["carrier-a", "carrier-b"])
    error_message = "The staged customization must hand off both peers in the selected profile."
  }
}

run "rejects_an_unknown_profile" {
  command = plan

  override_data {
    target = data.aws_ssm_parameter.network_profile
    values = {
      insecure_value = "unknown-profile"
    }
  }

  expect_failures = [data.aws_ssm_parameter.network_profile]
}
