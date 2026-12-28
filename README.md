# Hub-Spoke SSM Without NAT

This repository uses Terraform to deploy a multi-region AWS proof of concept
with five VPCs, private application tiers, VPC peering, private SSM endpoints,
and no NAT gateways.

![Hub-spoke AWS architecture diagram](images/Diagram.png)

## Current topology

The configuration creates:

| VPC | Region | Provider alias | CIDR | Purpose |
|---|---|---|---|---|
| Singapore hub | `ap-southeast-1` | `aws.sg_hub` | `192.168.0.0/18` | SSM and S3 interface endpoints |
| Customer spoke | `ap-southeast-1` | `aws.singapore` | `192.168.64.0/18` | Internet-facing customer ALB and private customer ASG |
| Account spoke | `ap-southeast-1` | `aws.singapore` | `192.168.128.0/18` | Internal account ALB and private account ASG |
| Tokyo hub | `ap-northeast-1` | `aws.tk_hub` | `172.16.0.0/18` | SSM interface endpoints |
| Statement spoke | `ap-northeast-1` | `aws.tokyo` | `172.16.64.0/18` | Internal statement ALB and private statement ASG |

All VPC modules use three availability zones and three public/private subnets.
The public subnet CIDRs are the first three `/24` ranges in each VPC; private
subnets are the next three `/24` ranges.

| VPC | Public subnets | Private subnets |
|---|---|---|
| Singapore hub | `192.168.0.0/24`, `192.168.1.0/24`, `192.168.2.0/24` | `192.168.3.0/24`, `192.168.4.0/24`, `192.168.5.0/24` |
| Customer | `192.168.64.0/24`, `192.168.65.0/24`, `192.168.66.0/24` | `192.168.67.0/24`, `192.168.68.0/24`, `192.168.69.0/24` |
| Account | `192.168.128.0/24`, `192.168.129.0/24`, `192.168.130.0/24` | `192.168.131.0/24`, `192.168.132.0/24`, `192.168.133.0/24` |
| Tokyo hub | `172.16.0.0/24`, `172.16.1.0/24`, `172.16.2.0/24` | `172.16.3.0/24`, `172.16.4.0/24`, `172.16.5.0/24` |
| Statement | `172.16.64.0/24`, `172.16.65.0/24`, `172.16.66.0/24` | `172.16.67.0/24`, `172.16.68.0/24`, `172.16.69.0/24` |

The configured availability zones are:

- Singapore: `ap-southeast-1a`, `ap-southeast-1b`, `ap-southeast-1c`
- Tokyo: `ap-northeast-1a`, `ap-northeast-1d`, `ap-northeast-1c`

## Traffic paths

### Customer-to-account request

1. A viewer reaches `domain_name` through Route 53 and CloudFront.
2. CloudFront redirects HTTP to HTTPS and sends HTTP to the customer ALB.
3. The internet-facing customer ALB listens on port 80 and forwards to the
   customer target group on port 9000.
4. The customer service makes an HTTP request to `account_domain_name` on port
   80.
5. The request traverses the direct customer-account VPC peering connection.
6. The internal account ALB listens on port 80 and forwards to account targets
   on port 9000.

### Account-to-statement request

1. The account instance sends HTTP port 80 to the Route 53 name
   `statement_domain_name`.
2. The request traverses the cross-region account-statement peering connection.
3. The internal statement ALB forwards port 80 to statement targets on port
   9000.

The account instance security group permits outbound port 80 to a managed
prefix list with entries `172.16.68.0/24`, `172.16.69.0/24`, and
`172.16.70.0/24`. The statement ALB security group permits inbound port 80
from a managed prefix list containing the account private subnet CIDRs.

### Session Manager

The customer and account instances use the Singapore hub:

1. The spoke instance resolves the SSM service names through private hosted
   zones associated with the customer and account VPCs.
2. The aliases point to interface endpoint ENIs in the Singapore hub.
3. The spoke private route table sends traffic to the hub through peering.

The statement instance follows the same pattern with the Tokyo hub and its
private hosted zones.

## Application tiers

### Customer

- Internet-facing Application Load Balancer in customer public subnets.
- HTTP listener on port 80.
- Target group on port 9000.
- Private customer ASG with one desired instance by default.
- `t3.micro` instances and the configured customer golden AMI.
- Customer instance security group:
  - inbound port 9000 from the customer ALB;
  - outbound HTTPS 443 to `0.0.0.0/0`;
  - outbound HTTP 80 to the account ALB security group.
- The launch template requires IMDSv2 and sets the metadata hop limit to 1.
- The ASG IAM instance profile includes `AmazonSSMManagedInstanceCore`.

### Account

- Internal Application Load Balancer in account private subnets.
- HTTP listener on port 80.
- Target group on port 9000.
- Private account ASG with one desired instance by default.
- `t3.micro` instances and the configured account golden AMI.
- Account instance security group:
  - inbound port 9000 from the account ALB;
  - outbound HTTPS 443 to `0.0.0.0/0`;
  - outbound HTTP 80 to the statement managed prefix list.
- The launch template requires IMDSv2 and sets the metadata hop limit to 1.
- The ASG IAM instance profile includes `AmazonSSMManagedInstanceCore`.

### Statement

- Internal Application Load Balancer in statement private subnets.
- HTTP listener on port 80.
- Target group on port 9000.
- Private statement ASG with one desired instance by default.
- `t3.micro` instances from the latest Amazon Linux 2023 AMI in Tokyo.
- Statement instance security group:
  - inbound port 9000 from the statement ALB;
  - outbound HTTPS 443 to `0.0.0.0/0`.
- The ASG IAM instance profile includes `AmazonSSMManagedInstanceCore` and a
  custom S3 read policy.
- The statement launch template actively renders
  `templates/statement.sh.tftpl` as user data.

## VPC peering

The configuration creates six peering connections:

| Requester | Accepter | Region relationship | Purpose |
|---|---|---|---|
| Customer | Singapore hub | Same-region | Customer SSM route |
| Account | Singapore hub | Same-region | Account SSM route |
| Account | Customer | Same-region | Customer/account application route |
| Statement | Tokyo hub | Same-region | Statement SSM route |
| Statement | Singapore hub | Cross-region | Statement/Singapore hub route |
| Statement | Account | Cross-region | Account/statement application route |

Each peering connection enables remote VPC DNS resolution. The requester
provider creates the peering connection and the accepter provider accepts it.

Only the first private route table returned by each VPC module receives routes.
The routes are:

| Route table | Destination CIDR | Peering connection |
|---|---|---|
| Customer | Singapore hub `192.168.0.0/18` | Customer-Singapore hub |
| Singapore hub | Customer `192.168.64.0/18` | Customer-Singapore hub |
| Account | Singapore hub `192.168.0.0/18` | Account-Singapore hub |
| Singapore hub | Account `192.168.128.0/18` | Account-Singapore hub |
| Account | Customer `192.168.64.0/18` | Account-Customer |
| Customer | Account `192.168.128.0/18` | Account-Customer |
| Statement | Tokyo hub `172.16.0.0/18` | Statement-Tokyo hub |
| Tokyo hub | Statement `172.16.64.0/18` | Statement-Tokyo hub |
| Statement | Singapore hub `192.168.0.0/18` | Statement-Singapore hub |
| Singapore hub | Statement `172.16.64.0/18` | Statement-Singapore hub |
| Statement | Account `192.168.128.0/18` | Statement-Account |
| Account | Statement `172.16.64.0/18` | Statement-Account |

If a VPC module returns additional private route tables, add equivalent routes
to those tables.

## Interface endpoints and private DNS

### Singapore hub

The Singapore hub creates four interface endpoints in its three private
subnets:

- `com.amazonaws.ap-southeast-1.ssm`
- `com.amazonaws.ap-southeast-1.ssmmessages`
- `com.amazonaws.ap-southeast-1.ec2messages`
- `com.amazonaws.ap-southeast-1.s3`

The S3 endpoint is used by the statement bootstrap script. The endpoint
security group allows HTTPS 443 from `0.0.0.0/0` and all outbound traffic.

Private hosted zones are created for:

- `ssm.ap-southeast-1.amazonaws.com`
- `ssmmessages.ap-southeast-1.amazonaws.com`
- `ec2messages.ap-southeast-1.amazonaws.com`
- `s3.ap-southeast-1.amazonaws.com`

All four private hosted zones are associated with the customer and account
VPCs. The endpoint aliases point to endpoint DNS names; private DNS is
disabled on the endpoint resources.

### Tokyo hub

The Tokyo hub creates:

- `com.amazonaws.ap-northeast-1.ssm`
- `com.amazonaws.ap-northeast-1.ssmmessages`
- `com.amazonaws.ap-northeast-1.ec2messages`

The Tokyo endpoint security group allows HTTPS 443 from `0.0.0.0/0` and all
outbound traffic. Private hosted zones for the three services are associated
with the statement VPC.

The endpoint and instance security-group rules are intentionally broad. A
production deployment should scope endpoint ingress to intended spoke CIDRs
or security groups.

## Statement bootstrap and S3 endpoint

`templates/statement.sh.tftpl` is active in the statement launch template. It:

- creates a restricted `statement-admin` system user;
- obtains temporary EC2 instance-profile credentials through IMDSv2;
- creates a signed `curl` configuration;
- checks and downloads `fake_service_linux_amd64.zip` from the
  `s3-endpoint-test-851725184910-ap-southeast-1-an` bucket;
- connects to the Singapore S3 interface endpoint using the injected
  `local.s3_endpoint_dns`;
- extracts `fake-service`, installs it under `/opt/statement`, and creates a
  systemd service listening on `0.0.0.0:9000`;
- logs installation output to `/var/log/statement-install.log`.

The S3 IAM policy grants `s3:GetObject` for the ZIP and extracted object
paths. The statement instance uses the Singapore S3 endpoint DNS and routes
through the statement-Singapore hub peering connection.

The bucket name, account ID, region, object key, and endpoint DNS are
deployment-specific. Review and replace them before use.

## Edge and DNS

### ACM and CloudFront

`acm.tf` creates a DNS-validated ACM certificate in `us-east-1` for
`domain_name`. `aws_acm_certificate_validation` waits for the Route 53
validation records.

`cf.tf` creates a CloudFront distribution with:

- alias `domain_name`;
- customer ALB DNS name as the origin;
- HTTP-only origin protocol on port 80;
- HTTP-to-HTTPS viewer redirect;
- AWS managed `CachingDisabled` cache policy;
- AWS managed `AllViewerExceptHostHeader` origin request policy;
- minimum TLS version `TLSv1.2_2021`.

### Route 53

`route53.tf` creates:

- an A alias for `domain_name` to CloudFront;
- an A alias for `account_domain_name` to the internal account ALB;
- an A alias for `statement_domain_name` to the internal statement ALB.

The account and statement aliases target internal load balancers and are only
reachable from networks that can route to those VPCs.

Default domain values:

| Variable | Default |
|---|---|
| `domain_name` | `www.swhale.click` |
| `account_domain_name` | `account.swhale.click` |
| `statement_domain_name` | `statement.swhale.click` |
| `hosted_zone_id` | `Z06073511MVY0H597QCL2` |

Replace the example domains and hosted-zone ID with values owned by your
AWS account.

## Providers and variables

All provider blocks use the `dev01` AWS CLI profile:

| Alias | Region | Use |
|---|---|---|
| `aws.sg_hub` | `var.sg_hub_region`, default `ap-southeast-1` | Singapore hub |
| `aws.singapore` | `var.customer_region`, default `ap-southeast-1` | Customer and account |
| `aws.us_east_1` | `var.acm_region`, default `us-east-1` | ACM certificate |
| `aws.dev01` | No explicit region | Route 53 records |
| `aws.tk_hub` | `var.tk_hub_region`, default `ap-northeast-1` | Tokyo hub |
| `aws.tokyo` | `var.statement_region`, default `ap-northeast-1` | Statement |

Configure the profile before deployment:

```bash
aws configure --profile dev01
aws sts get-caller-identity --profile dev01
```

Important defaults:

| Variable | Default |
|---|---|
| `peer_owner_aws_id` | `851725184910` |
| `customer_golden_image` | `ami-0b1ce7e3ae475abae` |
| `account_golden_image` | `ami-0854e52687e6bf8d0` |
| `customer_instance_type` | `t3.micro` |
| `account_instance_type` | `t3.micro` |
| `statement_instance_type` | `t3.micro` |
| `customer_asg_*` | min 1, max 2, desired 1 |
| `account_asg_*` | min 1, max 2, desired 1 |
| `statement_asg_*` | min 1, max 2, desired 1 |

The AMI IDs are account- and region-specific. Replace them with valid AMIs.

## Terraform outputs

`outputs.tf` exposes:

- customer, account, and statement VPC IDs and CIDRs;
- customer, account, and statement load-balancer security-group IDs;
- customer, account, and statement instance security-group IDs;
- customer, account, and statement IAM instance-profile IDs;
- maps of AWS CLI Session Manager commands for each ASG;
- `s3_endpoint_dns`, the escaped Singapore S3 endpoint DNS name.

The Session Manager command maps select instances by ASG name tag. The
customer command currently contains a typo:
`--region ap-souththeast-1`. Correct it to `ap-southeast-1` before using that
output. The account command uses `ap-southeast-1`, and the statement command
uses `ap-northeast-1`.

## Golden AMI and Packer

The Terraform customer and account launch templates use golden AMI IDs and
have their `user_data` blocks commented out. The customer/account bootstrap
templates under `templates/` can install `fake-service`, but they require
internet access to download packages and the GitHub release. Because the
instances are in private subnets and no NAT gateway exists, use a prebuilt
golden AMI or provide another approved network path before enabling them.

The `amis/` directory contains a separate Packer build:

- `aws_linux_image.pkr.hcl` currently activates the Ubuntu source
  `amazon-ebs.ubuntu-image`.
- `ubuntu-customer-service.sh` installs the customer service on Ubuntu.
- `al3-customer-service.sh` is retained for an Amazon Linux 2023 build, but
  that source and build block are commented out.
- `variables.pkr.hcl` declares `sg_aws_region`, `jp_aws_region`,
  `aws_instance_type`, and `owner`.
- `variables.pkrvars.hcl` sets `aws_region`, but that variable is not
  declared. It should set `sg_aws_region` instead.

The active Packer source uses profile `dev01`, region `sg_aws_region`, and
instance type `aws_instance_type`. Its temporary builder instance needs
internet access to download packages and the `fake-service` release.

See [amis/README.md](amis/README.md) for the Packer-specific instructions.

## Repository layout

```text
.
├── README.md
├── account_main.tf          # Singapore account VPC, ALB, ASG, and IAM
├── customer_main.tf         # Singapore customer VPC, ALB, ASG, and IAM
├── statement_main.tf        # Tokyo statement VPC, ALB, ASG, and IAM
├── sg_hub.tf                # Singapore hub VPC and endpoint security group
├── tk_hub.tf                # Tokyo hub VPC and endpoint security group
├── peering.tf               # Six peering connections and routes
├── session-manager.tf       # Singapore and Tokyo interface endpoints
├── route53-phz.tf           # Endpoint private hosted zones and aliases
├── acm.tf                   # ACM certificate and DNS validation
├── cf.tf                    # CloudFront distribution
├── route53.tf               # Public and internal Route 53 aliases
├── providers.tf             # AWS provider aliases
├── variables.tf             # Inputs and defaults
├── outputs.tf               # VPC, security group, IAM, and SSM outputs
├── templates/
│   ├── account.sh.tftpl     # Optional account bootstrap
│   ├── customer.sh.tftpl    # Optional customer bootstrap
│   └── statement.sh.tftpl   # Active statement bootstrap
├── images/
│   └── Diagram.png          # Architecture diagram used above
└── amis/
    ├── README.md
    ├── aws_linux_image.pkr.hcl
    ├── variables.pkr.hcl
    ├── variables.pkrvars.hcl
    ├── al3-customer-service.sh
    └── ubuntu-customer-service.sh
```

The Terraform configuration uses:

- `terraform-aws-modules/vpc/aws` `6.8.0`
- `terraform-aws-modules/security-group/aws` `6.0.0`
- `terraform-aws-modules/autoscaling/aws` `9.3.2`
- AWS provider `6.75.0` from `.terraform.lock.hcl`

## Prerequisites

Install:

- Terraform 1.5.7 or newer;
- AWS CLI v2;
- the Session Manager plugin for `aws ssm start-session`;
- Packer only when building the separate golden AMI.

The `dev01` profile needs permission to create the VPC, peering, endpoint,
ALB, ASG, IAM, ACM, CloudFront, Route 53, and S3-related resources used by
the configuration.

Before deployment:

1. Review `peer_owner_aws_id` and all VPC CIDRs.
2. Replace the customer/account AMI IDs with valid regional AMIs.
3. Replace the example domain names and hosted-zone ID.
4. Review the hard-coded statement bucket, account ID, object key, and S3
   endpoint assumptions.
5. Correct the customer Session Manager output region typo.
6. Review the broad endpoint and instance security-group rules.
7. Confirm the intended private route table receives peering routes.

Create `terraform.tfvars` with account-specific values:

```hcl
peer_owner_aws_id = "123456789012"

customer_golden_image = "ami-0123456789abcdef0"
account_golden_image  = "ami-0abcdef1234567890"

domain_name         = "www.example.com"
account_domain_name = "account.example.com"
statement_domain_name = "statement.example.com"
hosted_zone_id      = "Z0123456789EXAMPLE"
environment         = "dev"
```

The repository `.gitignore` excludes Terraform variable files, state files,
plans, credentials, and environment files.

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

The configuration creates no NAT gateways. The customer VPC creates an
internet gateway, but its instances are in private subnets and have no route
to that gateway. The account, Singapore hub, Tokyo hub, and statement VPCs
have `create_igw = false`.

Verify:

- all six peering connections are accepted;
- the first private route table in every VPC contains the required routes;
- the SSM endpoint ENIs and private hosted-zone aliases resolve correctly;
- the statement instance can reach the Singapore S3 interface endpoint;
- the account and statement ALB aliases resolve from authorized networks;
- the customer ALB returns HTTP 200 from the customer service;
- the customer can reach the account ALB over the direct peering connection;
- the account can reach the statement ALB over the cross-region connection.

## Important caveats

- The repository creates five VPCs and six peering connections.
- The customer and account launch templates use golden AMIs and active
  `user_data` blocks are commented out.
- The statement launch template actively downloads its application through
  the Singapore S3 interface endpoint.
- The statement bootstrap contains hard-coded bucket/account/object values.
- The account-to-statement managed prefix list contains `172.16.70.0/24`,
  which is outside the configured statement private subnet range
  `172.16.67.0/24`-`172.16.69.0/24`.
- The customer Session Manager output has a region typo.
- `variables.pkrvars.hcl` uses undeclared variable `aws_region`.
- The Packer AMI README describes a different active source than the current
  Packer configuration.
- The S3 and SSM endpoint security groups allow HTTPS from `0.0.0.0/0`.
- Only the first private route table receives peering routes.
- The default peer account, AMI IDs, domains, hosted-zone ID, and S3 bucket
  values are examples or deployment-specific values.
