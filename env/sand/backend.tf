# Additional instructions for using this backend can be found here: https://developer.hashicorp.com/terraform/language/settings/backends/s3
terraform {
  backend "s3" {
    bucket       = "fas-dev-standard-terraform-state-bucket"
    key          = "quakeview4d/sand/terraform.tfstate"
    use_lockfile = true

    region = "us-east-1"
  }
}
