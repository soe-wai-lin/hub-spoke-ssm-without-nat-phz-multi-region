module "statement_vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.8.0"

  providers = {
    aws = aws.tokyo
  }

  name = var.statement_vpc_name
  cidr = var.statement_cidr

  azs             = var.statement_azs
  private_subnets = var.statement_private_subnets
  public_subnets  = var.statement_public_subnets

  create_igw         = false
  enable_nat_gateway = false
  enable_vpn_gateway = false
  single_nat_gateway = true

  # Common tags for private route tables
  # private_route_table_tags = var.statement_vpc_tags
  private_route_table_tags = merge(
    {
      "Name" = "${var.statement_vpc_name}_private_rt"
    }
  )

  # Common tags for public route tables
  public_route_table_tags = merge(
    {
      "Name" = "${var.statement_vpc_name}_public_rt"
    }
  )

  private_subnet_tags = merge(
    {
      "Name" = "${var.statement_vpc_name}_private_subnet"
    }
  )

  public_subnet_tags = merge(
    {
      "Name" = "${var.statement_vpc_name}_public_subnet"
    }
  )


  tags = merge(
    {
      "Name" = "${var.statement_vpc_name}_vpc"
    },
    var.statement_vpc_tags
  )
}


#---------------------------------------------------------------------
# Create a security group for the statement VPC
#---------------------------------------------------------------------
module "statement_ssm_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "6.0.0"
  name    = "${var.statement_vpc_name}_ssm_sg"
  vpc_id  = module.statement_vpc.vpc_id

  providers = {
    aws = aws.tokyo
  }

  ingress_rules = {
    statement_lb_2_statement_service_ec2 = {
      from_port                    = 9000
      ip_protocol                  = "tcp"
      referenced_security_group_id = module.statement_sg_statement_lb.id
      description                  = "Allow port 9000 from statement LB"
    }
    # self-all = {
    #   ip_protocol                  = "-1"
    #   referenced_security_group_id = "self"
    #   description                  = "All traffic from members of this SG"
    # }
  }

  egress_rules = {
    https = {
      ip_protocol = "tcp"
      to_port     = 443
      cidr_ipv4   = "0.0.0.0/0"
      description = "Allow 443 outbound for SSM"
    }
    # customer_ec2_2_account_lb = {
    #   ip_protocol                  = "tcp"
    #   to_port                      = "80"
    #   referenced_security_group_id = module.account_sg_account_lb.id
    #   description                  = "Allow 80 outbound to account internal LB"
    # }
  }

  tags = merge(
    {
      "Name" = "${var.statement_vpc_name}_ssm_sg"
    },
    var.statement_vpc_tags
  )
}

module "statement_sg_statement_lb" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "6.0.0"

  name   = "${var.statement_vpc_name}_statement_lb_sg"
  vpc_id = module.statement_vpc.vpc_id

  providers = {
    aws = aws.tokyo
  }

  ingress_rules = {
    # http = {
    #   from_port   = 80
    #   to_port     = 80
    #   ip_protocol = "tcp"
    #   cidr_ipv4   = "0.0.0.0/0"
    #   description = "HTTP from anywhere"
    # }
    account_ec2_2_statement_lb = {
      to_port        = 80
      ip_protocol    = "tcp"
      prefix_list_id = aws_ec2_managed_prefix_list.sg_account_pri_subnets_2_tokyo_statement.id
      description    = "Allow 80 inbound from Account private ec2 instances"
    }
  }

  egress_rules = {
    # all = {
    #   ip_protocol = "-1"
    #   cidr_ipv4   = "0.0.0.0/0"
    # }
    lb_2_ec2 = {
      ip_protocol                  = "tcp"
      to_port                      = "9000"
      referenced_security_group_id = module.statement_ssm_sg.id
      description                  = "Allow 9000 outbound to statement EC2 SG"
    }
  }

  tags = merge(
    {
      "Name" = "${var.statement_vpc_name}_statement_lb_sg"
    },
    var.statement_vpc_tags
  )
}

#---------------------------------------------------------------------
#Create EC2 instance in the statement VPC
#---------------------------------------------------------------------
resource "aws_lb_target_group" "statement" {
  provider = aws.tokyo
  name     = "statement-tg"
  port     = var.statement_tg_port
  protocol = var.statement_tg_protocol
  vpc_id   = module.statement_vpc.vpc_id

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 15
    timeout             = 3
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = merge(
    {
      "Name" = "${var.statement_vpc_name}_tg"
    },
    var.statement_vpc_tags
  )
}

resource "aws_lb" "statement" {
  provider           = aws.tokyo
  name               = "statement-lb"
  load_balancer_type = "application"
  internal           = true
  subnets            = module.statement_vpc.private_subnets
  security_groups    = [module.statement_sg_statement_lb.id]

  tags = merge(
    {
      "Name" = "${var.statement_vpc_name}_lb"
    },
    var.statement_vpc_tags
  )
}

resource "aws_lb_listener" "statement" {
  provider          = aws.tokyo
  load_balancer_arn = aws_lb.statement.arn
  port              = var.statement_lb_listener_port
  protocol          = "HTTP"

  default_action {
    type = "forward"
    forward {
      target_group {
        arn    = aws_lb_target_group.statement.arn
        weight = 100
      }
    }
  }
}

data "aws_ami" "amazon_linux" {
  provider    = aws.tokyo
  most_recent = true
  owners      = ["amazon"]


  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# resource "aws_launch_template" "statement" {
#   name_prefix            = "${var.statement_vpc_name}_lt"
#   image_id               = data.aws_ami.amazon_linux.id
#   instance_type          = var.statement_instance_type
#   update_default_version = "true"
#   iam_instance_profile {
#     name = module.statement_asg.iam_instance_profile_id
#   }
#   provider = aws.tokyo

#   metadata_options {
#     http_endpoint               = "enabled"
#     http_tokens                 = "required"
#     http_put_response_hop_limit = 1
#   }
#   monitoring {
#     enabled = true
#   }

#   vpc_security_group_ids = [module.statement_ssm_sg.id]

#   # # Comment out if use Golden Image

#   user_data = base64encode(templatefile(
#     "${path.module}/templates/statement.sh.tftpl",
#     {
#       statement_vpc_name = var.statement_vpc_name
#       s3_endpoint_dns    = local.s3_endpoint_dns   ## Check this from session-manager.tf file, this is the DNS name of the S3 VPC endpoint in the hub VPC
#     }
#   ))

#   tag_specifications {
#     resource_type = "instance"

#     tags = merge(
#       {
#         "Name" = "${var.statement_vpc_name}_lt"
#       },
#       var.statement_vpc_tags
#     )
#   }

#   lifecycle {
#     create_before_destroy = true
#   }
# }

resource "aws_launch_template" "statement" {
  name_prefix            = "${var.statement_vpc_name}_lt"
  image_id               = data.aws_ami.amazon_linux.id
  instance_type          = var.statement_instance_type
  update_default_version = true

  provider = aws.tokyo

  iam_instance_profile {
    name = module.statement_asg.iam_instance_profile_id
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  vpc_security_group_ids = [module.statement_ssm_sg.id]

  user_data = base64encode(
    trimspace(
      templatefile("${path.module}/templates/statement.sh.tftpl", {
        statement_vpc_name = var.statement_vpc_name
        s3_endpoint_dns    = local.s3_endpoint_dns
      })
    )
  )

  tag_specifications {
    resource_type = "instance"
    tags = merge({
      Name = "${var.statement_vpc_name}_lt"
    }, var.statement_vpc_tags)
  }

  lifecycle {
    create_before_destroy = true
  }
}

module "statement_asg" {
  source = "terraform-aws-modules/autoscaling/aws"
  providers = {
    aws = aws.tokyo
  }
  version = "9.3.2"

  #Instance_name
  instance_name = "${var.statement_vpc_name}_ec2"

  # Autoscaling group
  name = "${var.statement_vpc_name}_asg"

  min_size                  = var.statement_asg_min_size
  max_size                  = var.statement_asg_max_size
  desired_capacity          = var.statement_asg_desired_capacity
  wait_for_capacity_timeout = 0
  health_check_type         = "EC2"
  vpc_zone_identifier = [module.statement_vpc.private_subnets[0], module.statement_vpc.private_subnets[1], module.statement_vpc.private_subnets[2]
  ]
  # Attach ALB Target Group
  traffic_source_attachments = {
    statement = {
      traffic_source_identifier = aws_lb_target_group.statement.arn
      traffic_source_type       = "elbv2"
    }
  }


  instance_refresh = {
    strategy = "Rolling"
    preferences = {
      checkpoint_delay       = 600
      checkpoint_percentages = [35, 70, 100]
      instance_warmup        = 300
      min_healthy_percentage = 50
      max_healthy_percentage = 100
    }
    triggers = ["tag"]
  }


  # Launch template
  create_launch_template  = false
  launch_template_id      = aws_launch_template.statement.id
  launch_template_version = "$Latest"

  # IAM role & instance profile
  create_iam_instance_profile = true
  iam_role_name               = "${var.statement_vpc_name}_instance_role"
  iam_role_path               = "/ec2/"
  iam_role_description        = "IAM role example"
  iam_role_tags = {
    CustomIamRole = "Yes"
  }
  iam_role_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    S3ReadStatementArtifact      = aws_iam_policy.statement_s3_read.arn ## To allow the statement EC2 instance to read the S3 bucket for artifacts
  }

  # This will ensure imdsv2 is enabled, required, and a single hop which is aws security
  # best practices
  # See https://docs.aws.amazon.com/securityhub/latest/userguide/autoscaling-controls.html#autoscaling-4
  metadata_options = {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  tag_specifications = [
    {
      resource_type = "instance"
      tags          = { WhatAmI = "Instance" }
    },
    {
      resource_type = "volume"
      tags          = { WhatAmI = "Volume" }
    }
  ]

  tags = merge(
    {
      "Name" = "${var.statement_vpc_name}_asg"
    },
    var.statement_vpc_tags
  )
}
#----------------------------------------------------------------------
# Create IAM policy to allow statement EC2 instances to read from S3 bucket for artifacts
#----------------------------------------------------------------------
resource "aws_iam_policy" "statement_s3_read" {
  provider = aws.tokyo

  name        = "${var.statement_vpc_name}_s3_read_policy"
  description = "Allow Statement EC2 instances to download application artifacts from S3"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowReadStatementArtifact"
        Effect = "Allow"
        Action = [
          "s3:GetObject"
        ]
        Resource = [
          "arn:aws:s3:::s3-endpoint-test-851725184910-ap-southeast-1-an/fake_service_linux_amd64.zip",
          "arn:aws:s3:::s3-endpoint-test-851725184910-ap-southeast-1-an/fake-service"
        ]
      }
    ]
  })

  tags = var.statement_vpc_tags
}

#----------------------------------------------------------------------
# Create Prefix list for Statement to allow access from Account Private Subnets
#----------------------------------------------------------------------
resource "aws_ec2_managed_prefix_list" "sg_account_pri_subnets_2_tokyo_statement" {
  provider = aws.tokyo

  name           = var.account_prefix_list_name
  address_family = "IPv4"
  max_entries    = 5

  entry {
    cidr        = "192.168.131.0/24"
    description = "Singapore Account private subnet 1"
  }

  entry {
    cidr        = "192.168.132.0/24"
    description = "Singapore Account private subnet 2"
  }

  entry {
    cidr        = "192.168.133.0/24"
    description = "Singapore Account private subnet 3"
  }

  tags = merge(
    {
      "Name" = "${var.statement_vpc_name}_prefix_list"
    },
    var.statement_vpc_tags
  )
}
