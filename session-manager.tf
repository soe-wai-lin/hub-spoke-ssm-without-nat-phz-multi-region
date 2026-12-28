
#############################################################
# SG VPC Endpoints for Session Manager
#############################################################
# S3 Insterface Endpoint 
resource "aws_vpc_endpoint" "sg_hub_s3_ep" {
  provider          = aws.sg_hub
  vpc_id            = module.sg_hub_vpc.vpc_id
  service_name      = "com.amazonaws.${var.sg_hub_region}.s3"
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    module.sg_hub_vpc.private_subnets[0],
    module.sg_hub_vpc.private_subnets[1],
    module.sg_hub_vpc.private_subnets[2]
  ]
  security_group_ids  = [module.sg_hub_vpc_endpoints_sgp.id]
  private_dns_enabled = false

  tags = merge(
    {
      "Name" = "${var.sg_hub_vpc_name}_s3_endpoint"
    },
    var.sg_hub_vpc_tags
  )
}
#--------------------------------------------------------------
# Check the DNS name of the S3 endpoint and replace the * with \052 for Route53 record creation
#--------------------------------------------------------------
locals {
  s3_endpoint_dns = replace(
    [
      for entry in aws_vpc_endpoint.sg_hub_s3_ep.dns_entry :
      entry.dns_name
      if startswith(entry.dns_name, "*.")
    ][0],
    "*",
    "\\052"
  )
}

# VPC Endpoint for Customer SSM
resource "aws_vpc_endpoint" "sg_hub_ssm" {
  provider          = aws.sg_hub
  vpc_id            = module.sg_hub_vpc.vpc_id
  service_name      = "com.amazonaws.${var.sg_hub_region}.ssm"
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    module.sg_hub_vpc.private_subnets[0],
    module.sg_hub_vpc.private_subnets[1],
    module.sg_hub_vpc.private_subnets[2]
  ]
  security_group_ids  = [module.sg_hub_vpc_endpoints_sgp.id]
  private_dns_enabled = false

  tags = merge(
    {
      "Name" = "${var.sg_hub_vpc_name}_ssm_endpoint"
    },
    var.sg_hub_vpc_tags
  )
}

# VPC Endpoint for SSM Messages
resource "aws_vpc_endpoint" "sg_hub_ssm_messages" {
  provider          = aws.sg_hub
  vpc_id            = module.sg_hub_vpc.vpc_id
  service_name      = "com.amazonaws.${var.sg_hub_region}.ssmmessages"
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    module.sg_hub_vpc.private_subnets[0],
    module.sg_hub_vpc.private_subnets[1],
    module.sg_hub_vpc.private_subnets[2]
  ]
  security_group_ids  = [module.sg_hub_vpc_endpoints_sgp.id]
  private_dns_enabled = false

  tags = merge(
    {
      "Name" = "${var.sg_hub_vpc_name}_ssm_messages_endpoint"
    },
    var.sg_hub_vpc_tags
  )
}

# VPC Endpoint for EC2 Messages
resource "aws_vpc_endpoint" "sg_hub_ec2_messages" {
  provider          = aws.sg_hub
  vpc_id            = module.sg_hub_vpc.vpc_id
  service_name      = "com.amazonaws.${var.sg_hub_region}.ec2messages"
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    module.sg_hub_vpc.private_subnets[0],
    module.sg_hub_vpc.private_subnets[1],
    module.sg_hub_vpc.private_subnets[2]
  ]
  security_group_ids  = [module.sg_hub_vpc_endpoints_sgp.id]
  private_dns_enabled = false

  tags = merge(
    {
      "Name" = "${var.sg_hub_vpc_name}_ec2_messages_endpoint"
    },
    var.sg_hub_vpc_tags
  )
}


#############################################################
# TOKOY HUB VPC Endpoints for Session Manager
#############################################################

# VPC Endpoint for Statement SSM
resource "aws_vpc_endpoint" "tk_hub_ssm" {
  provider          = aws.tokyo
  vpc_id            = module.tk_hub_vpc.vpc_id
  service_name      = "com.amazonaws.${var.statement_region}.ssm"
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    module.tk_hub_vpc.private_subnets[0],
    module.tk_hub_vpc.private_subnets[1],
    module.tk_hub_vpc.private_subnets[2]
  ]
  security_group_ids  = [module.jp_hub_vpc_endpoints_sgp.id]
  private_dns_enabled = false

  tags = merge(
    {
      "Name" = "${var.statement_vpc_name}_ssm_endpoint"
    },
    var.statement_vpc_tags
  )
}

# VPC Endpoint for SSM Messages
resource "aws_vpc_endpoint" "tk_hub_ssm_messages" {
  provider          = aws.tokyo
  vpc_id            = module.tk_hub_vpc.vpc_id
  service_name      = "com.amazonaws.${var.statement_region}.ssmmessages"
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    module.tk_hub_vpc.private_subnets[0],
    module.tk_hub_vpc.private_subnets[1],
    module.tk_hub_vpc.private_subnets[2]
  ]
  security_group_ids  = [module.jp_hub_vpc_endpoints_sgp.id]
  private_dns_enabled = false

  tags = merge(
    {
      "Name" = "${var.statement_vpc_name}_ssm_messages_endpoint"
    },
    var.statement_vpc_tags
  )
}

# VPC Endpoint for EC2 Messages
resource "aws_vpc_endpoint" "tk_hub_ec2_messages" {
  provider          = aws.tokyo
  vpc_id            = module.tk_hub_vpc.vpc_id
  service_name      = "com.amazonaws.${var.statement_region}.ec2messages"
  vpc_endpoint_type = "Interface"
  subnet_ids = [
    module.tk_hub_vpc.private_subnets[0],
    module.tk_hub_vpc.private_subnets[1],
    module.tk_hub_vpc.private_subnets[2]
  ]
  security_group_ids  = [module.jp_hub_vpc_endpoints_sgp.id]
  private_dns_enabled = false

  tags = merge(
    {
      "Name" = "${var.statement_vpc_name}_ec2_messages_endpoint"
    },
    var.statement_vpc_tags
  )
}

# # S3 Insterface Endpoint 
# resource "aws_vpc_endpoint" "tk_hub_s3_ep" {
#   provider          = aws.tk_hub
#   vpc_id            = module.tk_hub_vpc.vpc_id
#   service_name      = "com.amazonaws.${var.tk_hub_region}.s3"
#   vpc_endpoint_type = "Interface"
#   subnet_ids = [
#     module.tk_hub_vpc.private_subnets[0],
#     module.tk_hub_vpc.private_subnets[1],
#     module.tk_hub_vpc.private_subnets[2]
#   ]
#   security_group_ids  = [module.jp_hub_vpc_endpoints_sgp.id]
#   private_dns_enabled = false

#   tags = merge(
#     {
#       "Name" = "${var.tk_hub_vpc_name}_s3_endpoint"
#     },
#     var.tk_hub_vpc_tags
#   )
# }

