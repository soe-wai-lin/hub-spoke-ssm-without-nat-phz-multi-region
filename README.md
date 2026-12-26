# Hub-Spoke SSM Without NAT

This repository deploys a three-VPC AWS proof of concept with Terraform. The
configuration is designed around a central Singapore hub VPC that hosts Session
Manager interface endpoints, with customer and account spoke VPCs connected to
the hub by VPC peering.

The Terraform code currently deploys every VPC through the `aws.singapore`
provider alias. Although the repository contains `account_region` and older
Tokyo/Japan comments, the account VPC is not currently deployed to
`ap-northeast-1`.

## Architecture

```text
                              Internet
                                 |
                         HTTPS / HTTP
                                 |
             Route 53 alias (*.swhale.click)
                                 |
                         CloudFront (TLS)
                                 |
                         HTTP :80 origin
                                 v
                    Customer ALB (public)
                 ap-southeast-1 / customer VPC
                                 |
                         HTTP :9000
                                 v
                  Customer ASG / EC2 instances
                  private customer subnets
                                 |
                     HTTP :80 over direct peering
                                 |
                                 v
                    Account ALB (internal)
                  ap-southeast-1 / account VPC
                                 |
                         HTTP :9000
                                 v
                   Account ASG / EC2 instances
                   private account subnets


Customer spoke                         Account spoke
192.168.64.0/18                        192.168.128.0/18
     |                                      |
     | peering route                       | peering route
     v                                      v
             Singapore hub VPC
             192.168.0.0/18
     |                                      |
     | SSM endpoint ENIs                    |
     v                                      v
   ssm / ssmmessages / ec2messages

Customer spoke <---- direct peering ----> Account spoke
```

The request path is:

1. A viewer reaches the CloudFront alias and is redirected from HTTP to HTTPS.
2. CloudFront sends HTTP to the internet-facing customer ALB.
3. The customer ALB forwards HTTP on port 9000 to customer instances.
4. The customer service calls the account service over HTTP port 80.
5. The request traverses the direct customer-account peering connection.
6. The internal account ALB forwards HTTP on port 9000 to account instances.

The customer and account instances also use the hub VPC to reach AWS Systems
Manager. They resolve custom private hosted-zone names to the endpoint ENIs in
the hub VPC, then send HTTPS through their peering routes.

## VPC and subnet layout

| VPC | Provider alias | CIDR | Public subnets | Private subnets |
|---|---|---|---|---|
| Hub | `aws.sg_hub` | `192.168.0.0/18` | `192.168.0.0/24`, `192.168.1.0/24`, `192.168.2.0/24` | `192.168.3.0/24`, `192.168.4.0/24`, `192.168.5.0/24` |
| Customer spoke | `aws.singapore` | `192.168.64.0/18` | `192.168.64.0/24`, `192.168.65.0/24`, `192.168.66.0/24` | `192.168.67.0/24`, `192.168.68.0/24`, `192.168.69.0/24` |
| Account spoke | `aws.singapore` | `192.168.128.0/18` | `192.168.128.0/24`, `192.168.129.0/24`, `192.168.130.0/24` | `192.168.131.0/24`, `192.168.132.0/24`, `192.168.133.0/24` |

All VPCs use the three availability zones `ap-southeast-1a`,
`ap-southeast-1b`, and `ap-southeast-1c`.

### Internet and NAT behavior

- The customer VPC creates an internet gateway.
- The account and hub VPCs do not create internet gateways.
- No VPC creates a NAT gateway.
- Customer instances are in private subnets and have no route to the customer
  internet gateway.
- Account and hub private subnets therefore cannot use the public internet
  through this Terraform configuration.

The public subnet resources in the account and hub VPCs are created, but
`create_igw` is `false`, so they do not receive an internet gateway route.

## Application traffic

### Customer tier

- Public Application Load Balancer in customer public subnets.
- HTTP listener on port 80.
- Target group on port 9000.
- Customer ASG in customer private subnets.
- ASG capacity: minimum 1, maximum 2, desired 1.
- Instance type: `t3.micro`.
- Launch template uses the configured customer golden AMI.
- IMDSv2 is required and the metadata hop limit is 1.
- IAM instance profile includes `AmazonSSMManagedInstanceCore`.

The customer ALB security group allows HTTP 80 from `0.0.0.0/0` and sends
port 9000 to the customer instance security group. The customer instance
security group allows port 9000 from the customer ALB and allows:

- HTTPS 443 to `0.0.0.0/0` for SSM.
- HTTP 80 to the account ALB security group for the account-service call.

### Account tier

- Internal Application Load Balancer in account private subnets.
- HTTP listener on port 80.
- Target group on port 9000.
- Account ASG in account private subnets.
- ASG capacity: minimum 1, maximum 2, desired 1.
- Instance type: `t3.micro`.
- Launch template uses the configured account golden AMI.
- IAM instance profile includes `AmazonSSMManagedInstanceCore`.

The account ALB security group accepts HTTP 80 from the customer instance
security group and sends port 9000 to the account instance security group.
The account instance security group accepts port 9000 from the account ALB and
allows HTTPS 443 to `0.0.0.0/0` for SSM.

These security-group references are valid because the peering connection is
within the same AWS region. The rules do not rely on a managed prefix list.

## Peering topology

`peering.tf` creates three peering connections:

| Requester | Accepter | Purpose |
|---|---|---|
| Customer VPC | Hub VPC | Spoke-to-hub SSM route |
| Account VPC | Hub VPC | Spoke-to-hub SSM route |
| Account VPC | Customer VPC | Direct account/customer application route |

The peering resources are created with `peer_region = "ap-southeast-1"` and
all three VPCs use the same AWS account/profile. DNS resolution is enabled in
both directions on each peering connection.

The configuration adds routes only to the first private route table returned
by each VPC module:

| Route table | Destination | Peering connection |
|---|---|---|
| Customer first private route table | Hub CIDR `192.168.0.0/18` | Customer-to-hub |
| Hub first private route table | Customer CIDR `192.168.64.0/18` | Customer-to-hub |
| Account first private route table | Hub CIDR `192.168.0.0/18` | Account-to-hub |
| Hub first private route table | Account CIDR `192.168.128.0/18` | Account-to-hub |
| Account first private route table | Customer CIDR `192.168.64.0/18` | Account-to-customer |
| Customer first private route table | Account CIDR `192.168.128.0/18` | Account-to-customer |

If a VPC module produces additional private route tables, equivalent routes
must be added to those tables.

## Session Manager through the hub

`session-manager.tf` creates three interface endpoints in the hub VPC:

- `com.amazonaws.ap-southeast-1.ssm`
- `com.amazonaws.ap-southeast-1.ssmmessages`
- `com.amazonaws.ap-southeast-1.ec2messages`

The endpoints:

- Use the three hub private subnets.
- Use the hub endpoint security group.
- Have private DNS disabled.

`route53-phz.tf` creates three private hosted zones and aliases:

| Private hosted zone | Alias target |
|---|---|
| `ssm.ap-southeast-1.amazonaws.com` | Hub SSM endpoint DNS |
| `ssmmessages.ap-southeast-1.amazonaws.com` | Hub SSM Messages endpoint DNS |
| `ec2messages.ap-southeast-1.amazonaws.com` | Hub EC2 Messages endpoint DNS |

The private hosted zones are associated with both spoke VPCs. The endpoint
records are aliases to endpoint DNS names in the hub VPC. This custom DNS
layout replaces the endpoints' standard private DNS because
`private_dns_enabled` is false.

The hub endpoint security group allows HTTPS 443 from `0.0.0.0/0` and all
outbound traffic. The spoke instance security groups allow HTTPS 443 outbound
to `0.0.0.0/0`.

The current security-group rules are intentionally broad. Production
deployments should scope endpoint ingress to the spoke instance security
groups or intended private CIDRs. The instance security groups also do not
define explicit DNS egress rules; verify DNS behavior and add resolver-specific
rules if required.

## Edge, ACM, and Route 53

`acm.tf` creates a DNS-validated ACM certificate in `us-east-1`. The certificate
uses `var.domain_name`, and `aws_route53_record.acm_validation` creates the
validation records in the existing hosted zone.

`cf.tf` creates a CloudFront distribution:

- Alias: `var.domain_name`
- Origin: customer ALB DNS name
- Origin protocol: HTTP only on port 80
- Viewer policy: redirect HTTP to HTTPS
- Cache policy: AWS managed `CachingDisabled`
- Origin request policy: AWS managed `AllViewerExceptHostHeader`
- Minimum TLS version: `TLSv1.2_2021`

`route53.tf` creates:

- An A alias from `var.domain_name` to CloudFront.
- An A alias from `var.account_domain_name` to the internal account ALB.

The account alias is created in the existing hosted zone, but its target is an
internal ALB. The alias is reachable only from networks that can route to the
account VPC, such as the customer spoke through the direct peering connection.

The default domain values are examples:

- `domain_name = "*.swhale.click"`
- `account_domain_name = "account.swhale.click"`
- `hosted_zone_id = "Z06073511MVY0H597QCL2"`

A wildcard certificate does not cover the apex domain. Replace these values
with domains and a hosted zone owned by your AWS account.

## Providers and variables

`providers.tf` defines:

| Alias | Region | Profile |
|---|---|---|
| `aws.sg_hub` | `var.sg_hub_region`, default `ap-southeast-1` | `dev01` |
| `aws.singapore` | `var.customer_region`, default `ap-southeast-1` | `dev01` |
| `aws.us_east_1` | `var.acm_region`, default `us-east-1` | `dev01` |
| `aws.phz` | No explicit region | `dev01` |

The provider blocks hard-code profile `dev01`. Configure that profile before
deployment:

```bash
aws configure --profile dev01
aws sts get-caller-identity --profile dev01
```

The account VPC resources use `aws.singapore`, even though `account_region`
defaults to `ap-southeast-1` and the account launch template comments contain
older `aws.japan` references. The account ASG data source and account Session
Manager output also use `aws.singapore`.

The account Session Manager command currently prints
`--region ap-northeast-1`, which does not match the provider alias used by the
account resources. Update that command to `ap-southeast-1` if the account
resources remain in Singapore.

## Terraform outputs

`outputs.tf` is active and exposes:

- Customer and account VPC IDs, ARNs, and CIDRs.
- Customer and account load-balancer security-group IDs.
- Customer and account instance security-group IDs.
- Customer and account IAM instance-profile IDs.
- Maps of AWS CLI Session Manager commands for ASG instances.

The Session Manager command maps are generated from `aws_instances` data
sources that select instances by the ASG name tag. The account command region
caveat described above is currently present in the code.

## Golden AMI and bootstrap files

The launch templates use:

- Customer default AMI: `ami-0b1ce7e3ae475abae`
- Account default AMI: `ami-0646f5d052e6bd4d7`

These IDs are account- and region-specific. Replace them with valid AMIs in
your account.

The launch templates contain commented `user_data` blocks. The Terraform
templates under `templates/` install the `fake-service` binary and create
systemd services:

- `templates/customer.sh.tftpl` creates `customer-service`.
- `templates/account.sh.tftpl` creates `account-service`.

The templates require internet access to download packages and the binary.
Because the ASGs are in private subnets and no NAT gateway exists, use a
prebuilt golden AMI or provide another approved network path before enabling
the bootstrap blocks.

The `amis/` directory contains a separate Packer build:

- `aws_linux_image.pkr.hcl` activates the Amazon Linux 2023 EBS source.
- `al3-customer-service.sh` builds the customer-service AMI.
- `ubuntu-customer-service.sh` is a commented-out Ubuntu alternative.
- `variables.pkr.hcl` defines `sg_aws_region`.
- `variables.pkrvars.hcl` currently sets `aws_region`, which is not a declared
  Packer variable. Update it to `sg_aws_region` before relying on that file.

See [amis/README.md](amis/README.md) for Packer build instructions.

## Repository layout

```text
.
├── account_main.tf       # Account VPC, SGs, ALB, ASG, and launch template
├── customer_main.tf      # Customer VPC, SGs, ALB, ASG, and launch template
├── sg_hub.tf             # Hub VPC and endpoint security group
├── peering.tf            # Three peering connections and private routes
├── session-manager.tf    # SSM endpoints in the hub VPC
├── route53-phz.tf        # Private hosted zones for SSM endpoint DNS
├── acm.tf                # ACM certificate and DNS validation
├── cf.tf                 # CloudFront distribution
├── route53.tf            # CloudFront and account ALB aliases
├── providers.tf          # AWS provider aliases
├── variables.tf          # Inputs and defaults
├── outputs.tf            # VPC, SG, IAM, and Session Manager outputs
├── templates/
│   ├── customer.sh.tftpl # Optional customer bootstrap
│   └── account.sh.tftpl  # Optional account bootstrap
└── amis/
    ├── README.md
    ├── aws_linux_image.pkr.hcl
    ├── variables.pkr.hcl
    ├── variables.pkrvars.hcl
    ├── al3-customer-service.sh
    └── ubuntu-customer-service.sh
```

The configuration uses:

- `terraform-aws-modules/vpc/aws` `6.8.0`
- `terraform-aws-modules/security-group/aws` `6.0.0`
- `terraform-aws-modules/autoscaling/aws` `9.3.2`
- AWS provider `6.75.0` from `.terraform.lock.hcl`

## Prerequisites

Install:

- Terraform 1.5.7 or newer
- AWS CLI v2
- Session Manager plugin for `aws ssm start-session`
- Packer only for the separate golden-AMI build

The AWS credentials for profile `dev01` need permission to create the VPC,
peering, endpoint, ALB, ASG, IAM, ACM, CloudFront, and Route 53 resources used
by this configuration.

The existing hosted zone must contain the requested domain and account alias.

## Before deployment

1. Review `peer_owner_aws_id`. It defaults to `851725184910` and must identify
   the AWS account that owns the peered VPCs.
2. Review all VPC CIDRs and ensure they do not overlap.
3. Replace the default AMI IDs with valid AMIs for your account and region.
4. Replace the example domain and hosted-zone ID.
5. Confirm that the account Session Manager output region is correct for your
   intended deployment.
6. Review the broad SSM endpoint and instance security-group rules.

Create `terraform.tfvars` with account-specific values:

```hcl
peer_owner_aws_id = "123456789012"

customer_golden_image = "ami-0123456789abcdef0"
account_golden_image  = "ami-0abcdef1234567890"

domain_name         = "customer.swhale.click"
account_domain_name = "account.swhale.click"
hosted_zone_id      = "Z0123456789EXAMPLE"
environment         = "dev"
```

The repository `.gitignore` excludes `*.tfvars`, state files, plan files, and
other sensitive local files.

## Deploy and verify

Initialize, format, validate, and plan:

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
```

Apply the saved plan:

```bash
terraform apply tfplan
```

The deployment creates no NAT gateways.

### Verify application traffic

Use the customer ALB DNS name:

```bash
curl http://<customer-alb-dns-name>/
```

The response should be HTTP 200 from the customer service.

From a customer ASG instance through Session Manager:

```bash
curl http://account.swhale.click/
```

Replace the hostname with `account_domain_name`. The request should traverse
the direct customer-account peering connection, account ALB, and account target
group.

### Verify SSM

Confirm:

- The spoke instance has the IAM instance profile and SSM agent.
- The three endpoint resources exist in the hub VPC.
- The endpoint security group allows HTTPS from the spoke VPCs.
- The private hosted zones are associated with both spoke VPCs.
- The alias records resolve to the hub endpoint DNS names.
- The spoke private route tables have routes to the hub CIDR.
- The hub private route table has routes to both spoke CIDRs.
- DNS resolution works for the SSM endpoint names.

### Verify peering

Confirm all three peering connections are accepted and that the first private
route table in each VPC contains the required routes. Also confirm that the
account/customer security-group references permit HTTP 80 and 9000.

## Important caveats

- All three VPCs currently use the Singapore provider alias.
- The account Session Manager output currently prints the Tokyo region.
- The account VPC has no internet gateway or NAT gateway.
- The hub VPC has no internet gateway or NAT gateway.
- The customer VPC has an internet gateway, but customer instances are private
  and have no route to it.
- SSM depends on hub endpoint ENIs, custom private hosted zones, peering routes,
  and DNS resolution.
- Endpoint and instance security-group rules are broad.
- DNS egress is not explicitly defined by the instance security groups.
- Terraform bootstrap scripts are commented out in the launch templates.
- The Packer build is independent and needs its own network path.
- Packer `variables.pkrvars.hcl` uses the wrong variable name.
- Only the first private route table receives peering routes.
- The default domain, hosted zone, peer account, and AMI IDs are examples.
