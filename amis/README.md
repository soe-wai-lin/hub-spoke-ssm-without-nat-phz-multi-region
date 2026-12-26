# AMI build

This directory contains a Packer configuration that builds an Amazon Linux 2023
golden AMI in `ap-southeast-1`. The build installs the customer service and
enables it through `systemd`.

The Packer builder is separate from the Terraform application VPCs. Its temporary
build instance needs a network path to download packages and the `fake-service`
binary. The no-NAT design in the Terraform configuration does not change the
network requirements of this standalone Packer build.

## Prerequisites

- Packer with the Amazon plugin
- AWS profile `dev01`
- Permission to create and terminate a temporary EC2 builder instance and
  register an AMI
- Network access from the builder instance to the package repositories and
  GitHub release endpoint

The active source is `amazon-ebs.amazon-linux-image` in
`aws_linux_image.pkr.hcl`.

## Build with defaults

Packer automatically loads `variables.pkr.hcl`:

```bash
packer build .
```

## Build with variable overrides

Use `variables.pkrvars.hcl` to override the default values:

```bash
packer build -var-file="variables.pkrvars.hcl" .
```

The example variable file currently sets `owner`, `aws_region`, and
`aws_instance_type`. The active Packer source uses `sg_aws_region`, so update
the example file to set `sg_aws_region` before relying on that override.

The resulting AMI is region-specific. Record the AMI ID and set
`customer_golden_image` in the Terraform configuration for the Singapore
customer VPC.