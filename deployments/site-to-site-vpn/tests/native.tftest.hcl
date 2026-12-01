mock_provider "aws" {
  override_during = plan
  source          = "tests/mocks"
}

run "passes_the_native_inputs_to_the_shared_module" {
  command = apply

  assert {
    condition     = output.aws_side_asn == 65101 && toset(keys(output.router_handoff)) == toset(["carrier-a", "carrier-b"])
    error_message = "The native root must hand off both VPN peers and the existing Transit Gateway ASN."
  }
}
