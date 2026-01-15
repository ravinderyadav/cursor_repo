Terraform: Multi-region S3 buckets

What this creates:
- logs bucket in us-east-1
- operations bucket in us-west-2
- config bucket in eu-west-2

Bucket naming:
<name_prefix>-<aws_account_id>-<purpose>-<region>

Usage:
terraform init
terraform plan
terraform apply

Optional variables:
- name_prefix (default: "example")
- environment (default: "dev")
- force_destroy (default: false)

