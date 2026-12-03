# IAM Generator

This is a standalone Terraform configuration that is run **once per environment** to provision the least-privileged IAM role and policies required by your product's infrastructure, and to generate the GitHub Actions OIDC trust policy that must be submitted to HUIT.

- [IAM Generator](#iam-generator)
  - [1.1. Purpose](#11-purpose)
  - [1.2. Contents of This Directory](#12-contents-of-this-directory)
  - [1.3. Included HUIT Provided Modules](#13-included-huit-provided-modules)
  - [1.4. Supported Modules](#14-supported-modules)
  - [1.5. Key Variables](#15-key-variables)
  - [1.6. Usage Instructions](#16-usage-instructions)
  - [1.7. Local Execution](#17-local-execution)
  - [1.8. Terraform Docs](#18-terraform-docs)

## 1.1. Purpose

The IAM Generator is kept separate from the main application Terraform so that it can be applied independently — typically by a privileged user or pipeline — without affecting application infrastructure state.

After `apply`, the configuration outputs a `trust_policy_request` value: a fully rendered JSON trust policy document that must be submitted to HUIT so the GitHub Actions OIDC provider can be authorised to assume the role.

## 1.2. Contents of This Directory

1. `main.tf`
    - Calls the `constants`, `metadata`, and `aws_iam_generator` HUIT modules to create the IAM role and least-privileged policies scoped to the modules used by your product.
2. `variables.tf`
    - Input variables for the configuration. Includes the standard product context variables (shared with the main Terraform configuration) plus IAM Generator-specific variables such as `modules`, `terraform_state_bucket`, `product_app_repo`, and `route53_hosted_zone_id`.
3. `outputs.tf`
    - Outputs the `trust_policy_request` — a rendered JSON OIDC trust policy document to be submitted to HUIT.
4. `trust-policy-request.tftpl`
    - Template used to render the `trust_policy_request` output. Populated with the account ID, product name, environment, GitHub repository, and IAM role ARN.
5. `tflocal-iam`
    - Convenience script for running this configuration locally. Mirrors the root `tflocal` script but scoped to this directory, reading tfvars from `../env/<env>/`.

## 1.3. Included HUIT Provided Modules

This configuration calls three HUIT modules:

- **`constants`** — derives standard tags and naming from your product context variables.
- **`metadata`** — resolves VPC, subnet, and shared networking values for the target account.
- **`aws_iam_generator`** — creates the IAM role and least-privileged policies scoped to the specific HUIT modules your product uses.

## 1.4. Supported Modules

The `modules` input variable accepts a list of any of the following supported module identifiers:

| Module identifier | Description |
|---|---|
| `ec2` | EC2 instances |
| `kms` | KMS keys |
| `rds` | RDS databases |
| `route53` | Route 53 DNS records |
| `sg` | Security groups |
| `loadbalancer` | Application / Network load balancers |

> **Note:** When `route53` is included in `modules`, the `route53_hosted_zone_id` variable is also required.

## 1.5. Key Variables

In addition to the standard product context variables (shared with the main Terraform configuration), the IAM Generator requires the following variables:

| Variable | Required | Description |
|---|---|---|
| `modules` | Yes | List of HUIT module identifiers used by this product (e.g. `["ec2", "rds"]`). |
| `terraform_state_bucket` | Yes | The S3 bucket where Terraform state is stored for the account. |
| `product_app_repo` | Yes | The GitHub repository for this product (e.g. `harvard-university/my-repo`). Used to scope the OIDC trust policy. |
| `route53_hosted_zone_id` | Conditional | Required when `route53` is included in `modules`. |

## 1.6. Usage Instructions

1. **Populate your environment tfvars** — open `../env/<env>/terraform.tfvars` and add values for all required variables, including the `modules` list and `terraform_state_bucket`.

2. **Initialise the configuration** — from within this directory:

    ```bash
    ./tflocal-iam <env> terraform init -reconfigure
    ```

3. **Review the plan** — inspect resources to be created before applying:

    ```bash
    ./tflocal-iam <env> terraform plan
    ```

4. **Apply the configuration** — create the IAM role and policies:

    ```bash
    ./tflocal-iam <env> terraform apply
    ```

5. **Capture the trust policy output** — after a successful apply, copy the `trust_policy_request` output printed to the terminal. It contains the account ID, IAM role ARN, and the full JSON trust policy document.

6. **Submit the trust policy request** — submit the output to HUIT at: [Link](https://harvard.service-now.com/incident.do?sys_id=-1&sysparm_template=IAM%20Role%20creation%20request%20for%20CS2%20github-actions)

7. **Update the GitHub secret** — once HUIT has attached the trust policy to the role, update the `AWS_ASSUMED_ROLE` secret in your GitHub environment with the IAM role ARN from the output.

## 1.7. Local Execution

The `tflocal-iam` script works the same way as the root `tflocal` script but is scoped to this directory, reading tfvars from `../env/<env>/`. Run all commands from within this directory:

```bash
Usage:
./tflocal-iam <env> terraform <terraform operation + options>
Note: This script will run any command that comes after the <env> argument.
Examples:
./tflocal-iam <env> terraform plan
./tflocal-iam <env> terraform init -reconfigure
```

## 1.8. Terraform Docs

<!-- BEGIN_TF_DOCS -->
## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_constants"></a> [constants](#module\_constants) | artifactory.huit.harvard.edu/cloudarch-terraform-virtual__aws-modules/aws_constants/aws | ~> v1.0 |
| <a name="module_example"></a> [example](#module\_example) | artifactory.huit.harvard.edu/cloudarch-terraform-virtual__aws-modules/aws_iam_generator/aws | n/a |
| <a name="module_metadata"></a> [metadata](#module\_metadata) | artifactory.huit.harvard.edu/cloudarch-terraform-virtual__aws-modules/aws_metadata/aws | ~> v2.0 |

## Resources

| Name | Type |
|------|------|
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_composite_name"></a> [composite\_name](#input\_composite\_name) | Used as an override to support pre-existing resource names that don't fit the new naming scheme. | `string` | `""` | no |
| <a name="input_product_asset_id"></a> [product\_asset\_id](#input\_product\_asset\_id) | The HUIT asset id associated to this product. This value must be procured before stack creation in order to insure accurate billing. | `number` | `-1` | no |
| <a name="input_product_context"></a> [product\_context](#input\_product\_context) | The security context applied to this product. This determines which subnets CloudFormation will deploy the product into and if it creates various resources to meet a given context's compliance requirements, e.g. KMS. | `string` | `"standard"` | no |
| <a name="input_product_criticality"></a> [product\_criticality](#input\_product\_criticality) | (Optional) The criticality of this product. This value must correspond with the product rating as listed in ServiceNow -> HUIT Config -> Application. The default is 'Non-Critical'. | `string` | `"Non-Critical"` | no |
| <a name="input_product_data_class"></a> [product\_data\_class](#input\_product\_data\_class) | (Optional) The data class of the data stored in this product. This value is generally calculated by subnet placement - e.g. in a level4 subnet. | `string` | `"nonlevel4"` | no |
| <a name="input_product_environment"></a> [product\_environment](#input\_product\_environment) | Which stage of development is this stack being provisioned for (long form, e.g. 'Development')? | `string` | n/a | yes |
| <a name="input_product_environment_short"></a> [product\_environment\_short](#input\_product\_environment\_short) | Which stage of development is this stack being provisioned for (short form, e.g. 'dev')? | `string` | n/a | yes |
| <a name="input_product_hosted_by"></a> [product\_hosted\_by](#input\_product\_hosted\_by) | (Optional) The HUIT hosted by group. This is used by reporting and operations e.g. DevOps-APT12, DevOps-APT3, etc. This value must be set if managed by DevOps.  The default is 'Not-Defined'. | `string` | `"Not-Defined"` | no |
| <a name="input_product_name"></a> [product\_name](#input\_product\_name) | Identifies this project. This name is used within various resource's 'Name' tag, DNS entries, to determine S3 locations, and so on. | `string` | n/a | yes |
| <a name="input_product_name_short"></a> [product\_name\_short](#input\_product\_name\_short) | Identifies this project. This Short name is used within various resource's 'Name' tag, DNS entries, to determine S3 locations, and so on. | `string` | n/a | yes |
| <a name="input_shared_values_prefix"></a> [shared\_values\_prefix](#input\_shared\_values\_prefix) | The prefix to use for the SharedValues CloudFormation imports.  The default "SharedValues" value will utilize the CS1 SharedValues exports.<br/>      The following examples show you how to use a CS2 SharedValues export:<br/>        Example: SharedValues-cloudhacks-dev<br/>        Example: SharedValues-hup-prod | `string` | n/a | yes |
| <a name="input_tier"></a> [tier](#input\_tier) | The application tier being deployed, e.g. app, db, lb\_pub, or lb\_priv. | `string` | `"app"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_trust_policy_request"></a> [trust\_policy\_request](#output\_trust\_policy\_request) | The trust policy document for the IAM role to submit a request for |
<!-- END_TF_DOCS -->