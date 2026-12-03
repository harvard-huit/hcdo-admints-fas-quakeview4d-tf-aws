variable "shared_values_prefix" {
  description = <<EOT
      The prefix to use for the SharedValues CloudFormation imports.  The default "SharedValues" value will utilize the CS1 SharedValues exports.
      The following examples show you how to use a CS2 SharedValues export:
        Example: SharedValues-cloudhacks-dev
        Example: SharedValues-hup-prod
    EOT
  type        = string
}

# Product Context Variables

variable "product_name" {
  description = "Identifies this project. This name is used within various resource's 'Name' tag, DNS entries, to determine S3 locations, and so on."
  type        = string
}

variable "product_name_short" {
  description = "Identifies this project. This Short name is used within various resource's 'Name' tag, DNS entries, to determine S3 locations, and so on."
  type        = string
}

variable "product_environment" {
  description = "Which stage of development is this stack being provisioned for (long form, e.g. 'Development')?"
  type        = string
}

variable "product_environment_short" {
  description = "Which stage of development is this stack being provisioned for (short form, e.g. 'dev')?"
  type        = string
}

variable "product_asset_id" {
  description = "The HUIT asset id associated to this product. This value must be procured before stack creation in order to insure accurate billing."
  type        = number
  default     = -1
}

variable "composite_name" {
  description = "Used as an override to support pre-existing resource names that don't fit the new naming scheme."
  type        = string
  default     = ""
}
variable "product_context" {
  description = " The security context applied to this product. This determines which subnets CloudFormation will deploy the product into and if it creates various resources to meet a given context's compliance requirements, e.g. KMS."
  type        = string
  default     = "standard"
  validation {
    condition     = contains(["level4", "standard"], var.product_context)
    error_message = "Product Context must be on of the following values: 'level4' or 'standard'"
  }
}

variable "product_hosted_by" {
  description = " (Optional) The HUIT hosted by group. This is used by reporting and operations e.g. DevOps-APT12, DevOps-APT3, etc. This value must be set if managed by DevOps.  The default is 'Not-Defined'."
  type        = string
  default     = "Not-Defined"
  validation {
    condition     = contains(["DevOps-APT12", "DevOps-APT3", "DevOps-APT4", "DevOps-APT4-OT", "DevOps-APT5", "DevOps-APT6", "DevOps-APT7", "DevOps-APT8", "Not-Defined"], var.product_hosted_by)
    error_message = "Produce hosted_by value must be on of the following values: 'DevOps-APT12', 'DevOps-APT3', 'DevOps-APT4', 'DevOps-APT4-OT', 'DevOps-APT5', 'DevOps-APT6', 'DevOps-APT6', 'DevOps-APT6', 'Not-Defined'"
  } 
}

variable "product_criticality" {
  description = "(Optional) The criticality of this product. This value must correspond with the product rating as listed in ServiceNow -> HUIT Config -> Application. The default is 'Non-Critical'."
  type        = string
  default     = "Non-Critical"
  validation {
    condition     = contains(["Foundational/Life Safety", "Mission Critical", "Critical", "Important", "Non-Critical"], var.product_criticality)
    error_message = "Product Criticality must be on of the following values: 'Foundational/Life Safety', 'Mission Critical', 'Critical', 'Important', or 'Non-Critical'"
  }
}

variable "product_data_class" {
  description = "(Optional) The data class of the data stored in this product. This value is generally calculated by subnet placement - e.g. in a level4 subnet."
  type        = string
  default     = "nonlevel4"
  validation {
    condition     = contains(["level4", "nonlevel4"], var.product_data_class)
    error_message = "Product data_class must be on of the following values: 'level4' or 'nonlevel4'"
}
}
variable "tier" {
  description = "The application tier being deployed, e.g. app, db, lb_pub, or lb_priv."
  type        = string
  default     = "app"

  validation {
    condition     = contains(["app", "db", "lb_pub", "lb_priv"], var.tier)
    error_message = "Tier must be one of the following values: 'app', 'db', 'lb_pub', or 'lb_priv'"
  }
}

variable "product_app_repo" {
  description = "GitHUB Repo for trust policy generation"
  type        = string
  default     = "not-defined"
}

variable "modules" {
  description = "List of AWS modules used in this product for IAM role generation; e.g.: ['ec2', 's3', 'rds']"
  type        = list(string)
  default     = []
}

variable "route53_hosted_zone_id" {
  description = "Route53 Hosted Zone ID for Route53"
  type        = string
  default     = ""
}

variable "terraform_state_bucket" {
  description = "(Required) The S3 Bucket where Terraform states are stored for the account."
  type        = string
}


# ------------------------------------------------------------------------------
# Application Specific Variables
# ------------------------------------------------------------------------------

variable "instance_size" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.xlarge"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB."
  type        = number
  default     = 50
}

variable "ec2_keypair" {
  description = "The name of the EC2 key pair to be used for SSH access."
  type        = string
  default     = null
}

variable "iam_instance_profile_name" {
  description = "The name of the IAM instance profile to associate with the EC2 instance."
  type        = string
  default     = null
}

variable "app_port" {
  description = "Port the application listens on behind the ALB."
  type        = number
  default     = 443
}

variable "ingress_rules_ec2" {
  description = "Extra ingress rules for the EC2 security group (e.g. SSH). ALB -> app_port is always added."
  type = map(object({
    from_port                    = number
    to_port                      = number
    ip_protocol                  = string
    cidr_ipv4                    = optional(string)
    referenced_security_group_id = optional(string)
    description                  = string
  }))
  default = {}
}

variable "domain_name" {
  description = "Public FQDN served by the ALB."
  type        = string
}

variable "certificate_arn" {
  description = "ACM certificate ARN (us-east-1) covering domain_name, for the HTTPS listener."
  type        = string
}

variable "alb_log_bucket" {
  description = "S3 bucket for ALB access logs."
  type        = string
}
