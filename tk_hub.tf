module "tk_hub_vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.8.0"

  providers = {
    aws = aws.tk_hub
  }

  name = var.tk_hub_vpc_name
  cidr = var.tk_hub_cidr

  azs             = var.tk_hub_azs
  private_subnets = var.tk_hub_private_subnets
  public_subnets  = var.tk_hub_public_subnets

  create_igw         = false
  enable_nat_gateway = false
  enable_vpn_gateway = false
  single_nat_gateway = true

  # Common tags for private route tables
  # private_route_table_tags = var.tk_hub_vpc_tags
  private_route_table_tags = merge(
    {
      "Name" = "${var.tk_hub_vpc_name}_private_rt"
    }
  )

  # Common tags for public route tables
  public_route_table_tags = merge(
    {
      "Name" = "${var.tk_hub_vpc_name}_public_rt"
    }
  )

  private_subnet_tags = merge(
    {
      "Name" = "${var.tk_hub_vpc_name}_private_subnet"
    }
  )

  public_subnet_tags = merge(
    {
      "Name" = "${var.tk_hub_vpc_name}_public_subnet"
    }
  )


  tags = merge(
    {
      "Name" = "${var.tk_hub_vpc_name}_vpc"
    },
    var.tk_hub_vpc_tags
  )
}

#----------------------------------------------------------------------
# Create a security group for the hub VPC
#----------------------------------------------------------------------


module "jp_hub_vpc_endpoints_sgp" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "6.0.0"

  name   = "${var.tk_hub_vpc_name}_vpc_endpoints_sgp"
  vpc_id = module.tk_hub_vpc.vpc_id

  providers = {
    aws = aws.tk_hub
  }

  ingress_rules = {
    http = {
      from_port   = 443
      to_port     = 443
      ip_protocol = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
      description = "HTTPS from VPC for Session Manager"
    }
  }

  egress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
      description = "All outbound traffic for VPC endpoint functionality"
    }
  }

  tags = merge(
    {
      "Name" = "${var.tk_hub_vpc_name}_vpc_endpoint_https_ingress"
    },
    var.tk_hub_vpc_tags
  )
}