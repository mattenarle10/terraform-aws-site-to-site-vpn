provider "aws" {
  region              = var.aws_region
  allowed_account_ids = [var.account_id]
}

module "site_to_site_vpn" {
  source  = "../../modules/site-to-site-vpn"
  network = var.network
}
