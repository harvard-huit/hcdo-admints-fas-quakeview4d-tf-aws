# -----------------------------------------
# REQUIRED VALUES
# -----------------------------------------

# Product Context Variables
product_name              = "quakeview4d"
product_name_short        = "quakeview4d"
product_environment       = "production"
product_environment_short = "prod"
product_asset_id          = 12574
product_context           = "standard"
product_criticality       = "Important"
product_data_class        = "nonlevel4" 
product_hosted_by         = "DevOps-APT3"

# Only used for IAM Generator Module and tagging resources.
product_app_repo       = "harvard-huit/hcdo-admints-fas-quakeview4d-tf-aws"
route53_hosted_zone_id = "Z3JNWCJMDIMUN4"

# Supported AWS Modules for IAM Role generation: ec2, kms, rds, route53, sg, loadbalancer
modules = ["ec2", "sg", "loadbalancer"]

terraform_state_bucket = "fas-prod-standard-terraform-state-bucket"

shared_values_prefix = "SharedValues-fasgeneral-prod"

# ------------------------------------------------------------------------------
# Application Specific Values
# ------------------------------------------------------------------------------

instance_size    = "t3.xlarge"
root_volume_size = 50

ec2_keypair               = "quakeview4d-prod-key"
iam_instance_profile_name = "quakeview4d-prod-ec2-role"

domain_name     = "quakeview4d.fas.cloud.huit.harvard.edu"
certificate_arn = "arn:aws:acm:us-east-1:726016721108:certificate/83af4c27-b2e0-4abd-bb73-2d0b2649a903" 
alb_log_bucket  = "fas-prod-standard-elb-logs"

app_port = 443

ingress_rules_ec2 = {
  "ssh_socdbadmin" = {
    from_port   = 22
    to_port     = 22
    ip_protocol = "tcp"
    cidr_ipv4   = "10.11.134.0/24"
    description = "Allow SSH from internal"
  }
  "ssh_gencom3" = {
    from_port   = 22
    to_port     = 22
    ip_protocol = "tcp"
    cidr_ipv4   = "10.1.4.0/22"
    description = "Allow SSH from internal"
  }
  "ssh_gencom4" = {
    from_port   = 22
    to_port     = 22
    ip_protocol = "tcp"
    cidr_ipv4   = "10.1.16.0/22"
    description = "Allow SSH from internal"
  }
  "ssh_gencom1" = {
    from_port   = 22
    to_port     = 22
    ip_protocol = "tcp"
    cidr_ipv4   = "10.15.0.0/19"
    description = "Allow SSH from internal"
  }
  "ssh_gencom2" = {
    from_port   = 22
    to_port     = 22
    ip_protocol = "tcp"
    cidr_ipv4   = "10.15.128.0/19"
    description = "Allow SSH from internal"
  } 
}
