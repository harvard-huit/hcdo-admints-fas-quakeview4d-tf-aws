# Place any outputs here.
output "trust_policy_request" {
  description = "The trust policy document for the IAM role to submit a request for"
  value = templatefile("${path.module}/trust-policy-request.tftpl", {
    account_id          = data.aws_caller_identity.current.account_id
    product_app_repo    = var.product_app_repo
    product_name        = var.product_name
    product_environment = var.product_environment
    iam_role_arn        = module.iam_generator.iam_role_arn


  })
}
