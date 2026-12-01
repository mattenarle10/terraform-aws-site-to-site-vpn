#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 1 ]]; then
  printf 'Usage: %s <new-output-directory>\n' "$0" >&2
  exit 2
fi

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
destination=$1
mkdir -- "$destination"
terraform_dir="$destination/network-vpn/terraform"
mkdir -p -- "$terraform_dir/modules/site-to-site-vpn"

cp -- "$repo"/aft/*.tf "$repo/aft/.terraform.lock.hcl" \
  "$repo/aft/networks.auto.tfvars.example" "$terraform_dir/"
cp -- "$repo"/modules/site-to-site-vpn/*.tf "$terraform_dir/modules/site-to-site-vpn/"
printf '%s\n' "$destination/network-vpn"
