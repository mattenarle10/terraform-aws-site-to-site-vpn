module "site_to_site_vpn" {
  source  = "./modules/site-to-site-vpn"
  network = local.network
}
