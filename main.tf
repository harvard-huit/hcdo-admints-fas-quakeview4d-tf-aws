# ------------------------------------------------------------------------------
# Data Sources
# ------------------------------------------------------------------------------

data "aws_ssm_parameter" "rhel_9_ami" {
  name = "/ami_library/mvp/rhel/9/latest"
}

# ------------------------------------------------------------------------------
# Locals
# ------------------------------------------------------------------------------

locals {
  default_tags = module.constants.default_tags
  hostname     = var.domain_name
}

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
  product_hosted_by         = var.product_hosted_by
}

module "metadata" {
  source  = "artifactory.huit.harvard.edu/cloudarch-terraform-virtual__aws-modules/aws_metadata/aws"
  version = "~> v2.0"

  # Set to the defual shared valued in CF Export
  shared_values_prefix = var.shared_values_prefix
}

# ------------------------------------------------------------------------------
# Security Groups
# ------------------------------------------------------------------------------

module "alb_sg" {
  source  = "artifactory.huit.harvard.edu/cloudarch-terraform-virtual__aws-modules/aws_sg/aws"
  version = "~> v1.0"

  tier           = "elbpub"
  vpc_id         = module.metadata.vpc_config.vpc_id
  name_prefix    = "${module.constants.resource_prefix}-alb"
  sg_description = "${var.product_name_short} public ALB"

  ingress_rules = {
    "http" = {
      from_port   = 80
      to_port     = 80
      ip_protocol = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
      description = "Allow HTTP from internet (redirects to HTTPS)"
    }
    "https" = {
      from_port   = 443
      to_port     = 443
      ip_protocol = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
      description = "Allow HTTPS from internet"
    }
  }

  egress_rules = {
    "all" = {
      from_port   = null
      to_port     = null
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
      description = "Allow All out"
    }
  }
}

module "ec2_sg" {
  source  = "artifactory.huit.harvard.edu/cloudarch-terraform-virtual__aws-modules/aws_sg/aws"
  version = "~> v1.0"

  tier           = "app"
  vpc_id         = module.metadata.vpc_config.vpc_id
  name_prefix    = "${module.constants.resource_prefix}-ec2"
  sg_description = "${var.product_name_short} EC2 instance"

  ingress_rules = merge(
    {
      "app_from_alb" = {
        from_port                    = var.app_port
        to_port                      = var.app_port
        ip_protocol                  = "tcp"
        referenced_security_group_id = module.alb_sg.sg.id
        description                  = "Allow app traffic from ALB"
      }
    },
    var.ingress_rules_ec2
  )
}

# ------------------------------------------------------------------------------
# EC2 Instance (private app subnet)
# ------------------------------------------------------------------------------

module "ec2" {
  source  = "artifactory.huit.harvard.edu/cloudarch-terraform-virtual__aws-modules/aws_ec2/aws"
  version = "~> 1.1"

  name                    = "${var.product_name_short}-${var.product_environment_short}-app"
  tier                    = "app"
  static                  = true
  platform                = "linux"
  backup_policy           = var.product_environment_short == "prod" ? "11PM_DAILY" : "WKDYS_FULL"
  instance_type           = var.instance_size
  ami                     = data.aws_ssm_parameter.rhel_9_ami.value
  disable_api_termination = true
  disable_api_stop        = true

  constants_data            = module.constants
  metadata_data             = module.metadata
  security_group_ids        = [module.ec2_sg.sg.id, module.metadata.global_sg_all]
  key_name                  = var.ec2_keypair
  iam_instance_profile_name = var.iam_instance_profile_name

  root_block_device = [
    {
      encrypted             = true
      delete_on_termination = false
      volume_type           = "gp3"
      volume_size           = var.root_volume_size
    },
  ]

  tags = merge(
    local.default_tags,
    {
      patch_policy  = "Wed_11PM"
      platform      = "linux"
      backup_policy = "CPM"
      hosted_by     = var.product_hosted_by
      git_repo      = "hcdo-admints-fas-quakeview4d-tf-aws"
    }
  )

  user_data_base64            = module.bootstrap.user_data_cmd
  user_data_replace_on_change = false
}

# ------------------------------------------------------------------------------
# Application Load Balancer (public subnet)
# ------------------------------------------------------------------------------

module "alb" {
  source  = "artifactory.huit.harvard.edu/cloudarch-terraform-virtual__aws-modules/aws_loadbalancer/aws"
  version = "~> v0.0.9"

  name           = "${var.product_name_short}-${var.product_environment_short}-alb"
  vpc_id         = module.metadata.vpc_config.vpc_id
  internal       = false
  constants_data = module.constants
  metadata_data  = module.metadata

  security_group_ids = [module.alb_sg.sg.id]

  enable_deletion_protection = true

  access_logs = {
    bucket = var.alb_log_bucket
    prefix = "${var.product_name_short}/${var.product_environment_short}/access-logs"
  }

  client_keep_alive = 7200

  listeners = {
    http-https-redirect = {
      port     = 80
      protocol = "HTTP"
      redirect = {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
    https = {
      port            = 443
      protocol        = "HTTPS"
      ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-Res-2021-06"
      certificate_arn = var.certificate_arn

      forward = {
        target_group_key = "instance"
      }
    }
  }

  target_groups = {
    instance = {
      name                              = "${module.constants.resource_prefix}-alb-tg"
      protocol                          = "HTTP"
      port                              = var.app_port
      target_type                       = "instance"
      deregistration_delay              = 10
      load_balancing_cross_zone_enabled = true
      target_id                         = module.ec2.id

      health_check = {
        enabled             = true
        interval            = 30
        path                = "/"
        port                = "traffic-port"
        healthy_threshold   = 3
        unhealthy_threshold = 3
        timeout             = 6
        protocol            = "HTTP"
        matcher             = "200-399"
      }
    }
  }

  tags = merge(
    local.default_tags,
    {
      Name = "${module.constants.resource_prefix}-alb"
    }
  )
}

# -----------------------------------------------------------------------------
# Bootstrap
# -----------------------------------------------------------------------------

# This currently expects the ansible callback token to be stored in AWS Secrets Manager in the account you're deploying to.
data "aws_secretsmanager_secret" "ansible_callback_token" {
  name = "ansible-callback-token"
}

data "aws_secretsmanager_secret_version" "ansible_callback_token" {
  secret_id = data.aws_secretsmanager_secret.ansible_callback_token.id
}

module "bootstrap" {
  source  = "artifactory.huit.harvard.edu/cloudarch-terraform-virtual__aws-modules/aws_bootstrap/aws"
  version = "~> v1.0"

  ansible_callback_token  = jsondecode(data.aws_secretsmanager_secret_version.ansible_callback_token.secret_string)["ansible-callback-token"]
  ansible_module_template = 16406
  user_data_before        = templatefile("./files/userdata.sh", { hostname = local.hostname })
  role_list               = ["satellite_reg", "os_utils", "os_ad_registration"]
}
