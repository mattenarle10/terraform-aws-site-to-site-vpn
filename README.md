# AWS Site-to-Site VPN with Terraform

Provision new BGP VPNs on an existing AWS Transit Gateway. Each peer gets two IPsec tunnels. Terraform attaches the VPN to the hybrid route table and propagates its learned routes into the inspection return table.

## Starting Point

Use this branch to deploy directly with Terraform. [Both deployment paths on main](https://github.com/mattenarle10/terraform-aws-site-to-site-vpn/tree/main)

```text
deployments/site-to-site-vpn/   Native Terraform root
modules/site-to-site-vpn/       Shared VPN module
```

## Prerequisites

- Use a Transit Gateway in the account where you plan to create the VPNs. This design uses explicit attachment associations and propagations. The shared Transit Gateway starts with both defaults disabled.
- Have the network team set up the existing hybrid, workload, and inspection return route tables. The two ingress tables steer traffic to the firewall attachment. The inspection return table learns workload routes and VPN prefixes. The workload subnet routes customer traffic to the Transit Gateway. [AWS Transit Gateway routing](https://docs.aws.amazon.com/vpc/latest/tgw/how-transit-gateways-work.html)
- Agree on each peer's public IPv4 address, ASN, inside tunnel networks, IKEv2 and IPsec settings, and BGP prefixes with the router team. The sample values are for documentation. Choose one deployment path per VPN so that one Terraform state owns it.

## Check Locally

Run `./scripts/check.sh` with Terraform 1.16.4. It initializes the locked AWS provider in a temporary directory, validates the Terraform, and runs the checks with a mocked provider. The tests use fictional inputs and check this branch's deployment root. [Terraform provider mocking](https://developer.hashicorp.com/terraform/language/tests/mocking)

## Deploy With Terraform

Start in `deployments/site-to-site-vpn`. Use short-lived AWS credentials for the target account and verify the account with `aws sts get-caller-identity`. The provider checks the configured account ID. The S3 backend needs an existing private, versioned state bucket and permission to use the state object and its lockfile. [Terraform S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3)

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and fill in the account, Region, existing resource IDs, and peer settings. Copy `backend.hcl.example` to `backend.hcl` and set the bucket and a state key dedicated to this deployment.
2. Initialize the backend and save the plan.

   ```sh
   terraform init -backend-config=backend.hcl -lockfile=readonly
   terraform plan -out=vpn.tfplan
   terraform show vpn.tfplan
   ```

3. Review the plan. With two peers, expect two customer gateways, two VPNs, two route table associations, and two propagations. `terraform apply vpn.tfplan` applies the reviewed plan and creates billable VPN connections. Keep plan files and state private. [AWS VPN pricing](https://aws.amazon.com/vpn/pricing/)

## Verify and Clean Up

Give the router team the VPN IDs, inside and outside tunnel addresses, and the `aws_side_asn` output. The pre-shared keys are stored in AWS Secrets Manager. Share them through your approved secret channel. [AWS VPN authentication](https://docs.aws.amazon.com/vpn/latest/s2svpn/vpn-tunnel-authentication-options.html)

1. Check both tunnels on each VPN. Confirm the expected BGP prefixes on the router and in the inspection return table.
2. Start a test connection from each side and find both flows in Network Firewall logs.
3. In an isolated test window, disable one carrier's tunnels and check that new connections can use the other carrier. Restore the tunnels and verify the expected routes.

To remove test VPNs, remove their entries from the peer map in the deployment that created them. Keep the selected profile, TGW settings, and backend in place. Review the removal plan, apply it through the same deployment, and verify that the VPNs and their routing resources are gone.
