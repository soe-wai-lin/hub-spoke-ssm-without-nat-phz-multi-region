#############################################################
# Route 53 Private Hosted Zone for VPC Endpoints
#############################################################

# Private hosted zone for SSM
resource "aws_route53_zone" "ssm" {
    provider = aws.phz
  name     = "ssm.${var.sg_hub_region}.amazonaws.com"

  vpc {
    vpc_id = module.customer_vpc.vpc_id
  }

  vpc {
    vpc_id = module.account_vpc.vpc_id
  }

  tags = {
    Name = "sg_hub_ssm_zone"
  }
}

# Private hosted zone for SSM Messages
resource "aws_route53_zone" "ssm_messages" {
    provider = aws.phz
  name = "ssmmessages.${var.sg_hub_region}.amazonaws.com"

  vpc {
    vpc_id = module.customer_vpc.vpc_id
  }

  vpc {
    vpc_id = module.account_vpc.vpc_id
  }

  tags = {
    Name        = "sg_hub_ssm_messages_zone"
  }
}

# Private hosted zone for EC2 Messages
resource "aws_route53_zone" "ec2_messages" {
     provider = aws.phz
  name = "ec2messages.${var.sg_hub_region}.amazonaws.com"

  vpc {
    vpc_id = module.customer_vpc.vpc_id
  }

  vpc {
    vpc_id = module.account_vpc.vpc_id
  }

  tags = {
    Name        = "sg_hub_ec2_messages_zone"
  }
}

# DNS records for VPC endpoints
resource "aws_route53_record" "ssm_endpoint" {
  provider = aws.phz
  zone_id  = aws_route53_zone.ssm.zone_id
  name     = "ssm.${var.sg_hub_region}.amazonaws.com"
  type     = "A"

  alias {
    name                   = aws_vpc_endpoint.sg_hub_ssm.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.sg_hub_ssm.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "ssm_messages_endpoint" {
    provider = aws.phz
  zone_id = aws_route53_zone.ssm_messages.zone_id
  name    = "ssmmessages.${var.sg_hub_region}.amazonaws.com"
  type    = "A"

  alias {
    name                   = aws_vpc_endpoint.sg_hub_ssm_messages.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.sg_hub_ssm_messages.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "ec2_messages_endpoint" {
    provider = aws.phz
  zone_id = aws_route53_zone.ec2_messages.zone_id
  name    = "ec2messages.${var.sg_hub_region}.amazonaws.com"
  type    = "A"

  alias {
    name                   = aws_vpc_endpoint.sg_hub_ec2_messages.dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.sg_hub_ec2_messages.dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}