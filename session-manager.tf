
#############################################################
# VPC Endpoints for Session Manager
#############################################################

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
