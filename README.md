# AWS Site-to-Site VPN with Terraform

Provision new BGP VPNs on an existing AWS Transit Gateway. Each peer gets two IPsec tunnels. Terraform attaches the VPN to the hybrid route table and propagates its learned routes into the inspection return table.

## Choose Your Starting Point

| Branch | Choose it when |
| --- | --- |
| `main` | You want both examples or are still deciding. This is the default. |
| [`terraform`](https://github.com/mattenarle10/terraform-aws-site-to-site-vpn/tree/terraform) | You run Terraform directly. Start here for the native deployment. |
| [`aft`](https://github.com/mattenarle10/terraform-aws-site-to-site-vpn/tree/aft) | Your platform uses AWS Control Tower Account Factory for Terraform (AFT) to run account customizations. |

GitHub copies `main` when you select **Use this template**. To start from a focused branch, select **Include all branches** when creating the repository, then check out the branch you want. GitHub gives the copied branches independent histories. [GitHub template behavior](https://docs.github.com/en/repositories/creating-and-managing-repositories/creating-a-repository-from-a-template)

```text
deployments/site-to-site-vpn/   Native Terraform root
modules/site-to-site-vpn/       Shared VPN module
aft/                           AFT profile lookup and module call
```

## Prerequisites

- Use a Transit Gateway in the account where you plan to create the VPNs. This design uses explicit attachment associations and propagations. The shared Transit Gateway starts with both defaults disabled.
- Have the network team set up the existing hybrid, workload, and inspection return route tables. The two ingress tables steer traffic to the firewall attachment. The inspection return table learns workload routes and VPN prefixes. The workload subnet routes customer traffic to the Transit Gateway. [AWS Transit Gateway routing](https://docs.aws.amazon.com/vpc/latest/tgw/how-transit-gateways-work.html)
- Agree on each peer's public IPv4 address, ASN, inside tunnel networks, IKEv2 and IPsec settings, and BGP prefixes with the router team. The sample values are for documentation. Choose one deployment path per VPN so that one Terraform state owns it.

## Check Locally

Run `./scripts/check.sh` with Terraform 1.16.4. It initializes the locked AWS provider in a temporary directory, validates the Terraform, and runs the checks with a mocked provider. The tests use fictional inputs and cover both deployment roots on `main`. [Terraform provider mocking](https://developer.hashicorp.com/terraform/language/tests/mocking)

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

## Deploy With AFT

Use an existing AFT-managed network account and AFT 1.22.0 or later for plan-only runs. This example keeps the TGW and Parameter Store metadata in the Region configured by the AFT customization. [AWS AFT account customizations](https://docs.aws.amazon.com/controltower/latest/userguide/aft-account-customization-options.html#re-invoke-customizations)

1. Copy AFT's `ACCOUNT_TEMPLATE` to `network-vpn` in your account customizations repo. Keep the generated provider, backend, and helper templates. Set `account_customizations_name` to `network-vpn` and `custom_fields.network_profile` to `network-a` in the existing target account request. Let AFT process this metadata before adding the VPN code. [AFT account request parameters](https://docs.aws.amazon.com/controltower/latest/userguide/aft-provision-account.html)
2. From this repo's root, run `./scripts/stage-aft.sh ./staged-aft`. This creates `staged-aft/network-vpn/terraform/` with the adapter and shared module. Copy the generated Terraform contents into the account customizations repo under `network-vpn/terraform/`, alongside the AFT templates. Save the approved profile values there as `networks.auto.tfvars` using the staged example. Keep those values in your organization's repo.
3. In the AFT management account, run `aft-invoke-customizations` with [the plan-only input](aft/plan-only.example.json) and your target network account ID. Review the global and account plans. For the apply, start a new execution with `plan_only` removed. The apply creates billable VPN connections. [AFT plan-only runs](https://docs.aws.amazon.com/controltower/latest/userguide/aft-account-customization-options.html#re-invoke-customizations)

## Verify and Clean Up

Give the router team the VPN IDs, inside and outside tunnel addresses, and the `aws_side_asn` output. The pre-shared keys are stored in AWS Secrets Manager. Share them through your approved secret channel. [AWS VPN authentication](https://docs.aws.amazon.com/vpn/latest/s2svpn/vpn-tunnel-authentication-options.html)

1. Check both tunnels on each VPN. Confirm the expected BGP prefixes on the router and in the inspection return table.
2. Start a test connection from each side and find both flows in Network Firewall logs.
3. In an isolated test window, disable one carrier's tunnels and check that new connections can use the other carrier. Restore the tunnels and verify the expected routes.

To remove test VPNs, remove their entries from the peer map in the deployment that created them. Keep the selected profile, TGW settings, and backend in place. Review the removal plan, apply it through the same deployment, and verify that the VPNs and their routing resources are gone.
