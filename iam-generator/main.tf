locals {
  #
}

data "aws_caller_identity" "current" {}


# ------------------------------------------------------------------------------
# Modules
# ------------------------------------------------------------------------------

module "constants" {
  source  = "artifactory.huit.harvard.edu/cloudarch-terraform-virtual__aws-modules/aws_constants/aws"
  version = "~> v1.0"

  # Product Context Variables
  product_name              = var.product_name
  product_name_short        = var.product_name_short
  product_environment       = var.product_environment
  product_environment_short = var.product_environment_short
  product_asset_id          = var.product_asset_id
  product_context           = var.product_context
  product_criticality       = var.product_criticality
  product_data_class        = var.product_data_class
}

module "metadata" {
  source  = "artifactory.huit.harvard.edu/cloudarch-terraform-virtual__aws-modules/aws_metadata/aws"
  version = "~> v2.0"

  # Set to the defual shared valued in CF Export
  shared_values_prefix = var.shared_values_prefix

}

# ------------------------------------------------------------------------------
# Resources
# ------------------------------------------------------------------------------

# IAM Generator module used to create IAM roles and policies based on the modules used in this product
module "iam_generator" {
  source  = "artifactory.huit.harvard.edu/cloudarch-terraform-virtual__aws-modules/aws_iam_generator/aws"
  version = "~> 0.0"

  constants_data = module.constants
  metadata_data  = module.metadata

  # List of AWS modules used in this product for IAM role generation; e.g.: ["ec2", "s3", "rds"] 
  # Supported modules: ec2, kms, rds, route53, sg, loadbalancer
  modules_used = var.modules

  terraform_state_bucket = var.terraform_state_bucket

  # If using Route53, provide the hosted zone ID
  route53_hosted_zone_id = var.route53_hosted_zone_id


}
