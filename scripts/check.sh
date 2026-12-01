#!/usr/bin/env bash
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT

module_dir="$repo/modules/site-to-site-vpn"
native_dir="$repo/deployments/site-to-site-vpn"
export TF_IN_AUTOMATION=1
export AWS_EC2_METADATA_DISABLED=true
unset TF_DATA_DIR

terraform fmt -check -recursive "$repo"

check_root() {
  local directory=$1
  local fixture=$2
  terraform -chdir="$directory" init -backend=false -input=false -lockfile=readonly
  terraform -chdir="$directory" validate
  terraform -chdir="$directory" test "-var-file=$fixture"
}

mkdir -p -- "$scratch/modules/site-to-site-vpn"
test_module="$scratch/modules/site-to-site-vpn"
cp -- "$module_dir"/*.tf "$test_module/"
cp -R -- "$module_dir/tests" "$test_module/"

if [[ -d "$native_dir" ]]; then
  cp -- "$native_dir/.terraform.lock.hcl" "$test_module/"
  test_native="$scratch/deployments/site-to-site-vpn"
  mkdir -p -- "$test_native"
  cp -- "$native_dir"/*.tf "$native_dir/.terraform.lock.hcl" "$native_dir/terraform.tfvars.example" "$test_native/"
  cp -R -- "$native_dir/tests" "$test_native/"
  cp -R -- "$module_dir/tests/mocks" "$test_native/tests/"
  check_root "$test_native" terraform.tfvars.example
else
  cp -- "$repo/aft/.terraform.lock.hcl" "$test_module/"
fi

check_root "$test_module" tests/network.tfvars.example

if [[ -d "$repo/aft" ]]; then
  customization=$("$repo/scripts/stage-aft.sh" "$scratch/aft-package")
  test_aft="$customization/terraform"
  cp -R -- "$repo/aft/tests" "$test_aft/"
  cp -R -- "$module_dir/tests/mocks" "$test_aft/tests/"
  check_root "$test_aft" networks.auto.tfvars.example
fi
