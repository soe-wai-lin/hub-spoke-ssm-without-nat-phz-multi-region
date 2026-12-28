module "account_vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.8.0"

  providers = {
    aws = aws.singapore
  }

  name = var.account_vpc_name
  cidr = var.account_cidr

  azs             = var.account_azs
  private_subnets = var.account_private_subnets
  public_subnets  = var.account_public_subnets

  create_igw         = false
  enable_nat_gateway = false
  enable_vpn_gateway = false
  single_nat_gateway = true

  # Common tags for private route tables
  # private_route_table_tags = var.account_vpc_tags
  private_route_table_tags = merge(
    {
      "Name" = "${var.account_vpc_name}_private_rt"
    }
  )

  # Common tags for public route tables
  public_route_table_tags = merge(
    {
      "Name" = "${var.account_vpc_name}_public_rt"
    }
  )

  private_subnet_tags = merge(
    {
      "Name" = "${var.account_vpc_name}_private_subnet"
    }
  )

  public_subnet_tags = merge(
    {
      "Name" = "${var.account_vpc_name}_public_subnet"
    }
  )


  tags = merge(
    {
      "Name" = "${var.account_vpc_name}_vpc"
    },
    var.account_vpc_tags
  )
}


#---------------------------------------------------------------------
# Create a security group for the account VPC
#---------------------------------------------------------------------
module "account_ssm_sg" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "6.0.0"

  name   = "${var.account_vpc_name}_ssm_sg"
  vpc_id = module.account_vpc.vpc_id

  providers = {
    aws = aws.singapore
  }

  ingress_rules = {
    http = {
      from_port   = 9000
      ip_protocol = "tcp"
      # cidr_ipv4   = "0.0.0.0/0"
      referenced_security_group_id = module.account_sg_account_lb.id
      description                  = "Allow port 9000 from account LB"
    }
    # self-all = {
    #   ip_protocol                  = "-1"
    #   referenced_security_group_id = "self"
    #   description                  = "All traffic from members of this SG"
    # }
  }

  egress_rules = {
    account_ec2_2_statement_lb = {
      ip_protocol    = "tcp"
      to_port        = 80
      prefix_list_id = aws_ec2_managed_prefix_list.tokyo_statement_pri_subnet_2_sg_account.id
      description    = "Allow 80 outbound to Statement LB"
    }
    https = {
      ip_protocol = "tcp"
      to_port     = 443
      cidr_ipv4   = "0.0.0.0/0"
      description = "Allow 443 outbound for SSM"
    }
  }

  tags = merge(
    {
      "Name" = "${var.account_vpc_name}_ssm_sg"
    },
    var.account_vpc_tags
  )
}

module "account_sg_account_lb" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "6.0.0"
  # depends_on = [
  #   module.customer_ssm_sg
  # ]

  name   = "${var.account_vpc_name}_account_lb_sg"
  vpc_id = module.account_vpc.vpc_id

  providers = {
    aws = aws.singapore
  }

  ingress_rules = {
    sg_ec2_2_lb = {
      from_port   = 80
      to_port     = 80
      ip_protocol = "tcp"
      # prefix_list_id = aws_ec2_managed_prefix_list.singapore_pri_subnet_2_tokyo.id  { should be used if your peering connection is cross-region }
      referenced_security_group_id = module.customer_ssm_sg.id
      description                  = "Allow port 80 from customer EC2 SG"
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
      referenced_security_group_id = module.account_ssm_sg.id
      description                  = "Allow 9000 outbound to account EC2 SG"
    }
  }

  tags = merge(
    {
      "Name" = "${var.account_vpc_name}_account_lb_sg"
    },
    var.account_vpc_tags
  )
}

#---------------------------------------------------------------------
#Create EC2 instance in the account VPC
#---------------------------------------------------------------------
resource "aws_lb_target_group" "account" {
  provider = aws.singapore
  name     = "account-tg"
  port     = var.account_tg_port
  protocol = var.account_tg_protocol
  vpc_id   = module.account_vpc.vpc_id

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
      "Name" = "${var.account_vpc_name}_tg"
    },
    var.account_vpc_tags
  )
}

resource "aws_lb" "account" {
  provider           = aws.singapore
  name               = "account-lb"
  load_balancer_type = "application"
  internal           = true
  subnets            = module.account_vpc.private_subnets
  security_groups    = [module.account_sg_account_lb.id]

  tags = merge(
    {
      "Name" = "${var.account_vpc_name}_lb"
    },
    var.account_vpc_tags
  )
}

resource "aws_lb_listener" "account" {
  provider          = aws.singapore
  load_balancer_arn = aws_lb.account.arn
  port              = var.account_lb_listener_port
  protocol          = "HTTP"

  default_action {
    type = "forward"
    forward {
      target_group {
        arn    = aws_lb_target_group.account.arn
        weight = 100
      }
    }
  }
}

# data "aws_ami" "account_amazon_linux" {
#   provider    = aws.japan
#   most_recent = true
#   owners      = ["amazon"]


#   filter {
#     name   = "name"
#     values = ["al2023-ami-*-x86_64"]
#   }

#   filter {
#     name   = "state"
#     values = ["available"]
#   }

#   filter {
#     name   = "architecture"
#     values = ["x86_64"]
#   }
# }

resource "aws_launch_template" "account" {
  name_prefix = "${var.account_vpc_name}_lt"
  #   image_id               = data.aws_ami.account_amazon_linux.id
  image_id      = var.account_golden_image
  instance_type = var.account_instance_type
  # key_name               = var.account_key_name
  update_default_version = "true"
  iam_instance_profile {
    name = module.account_asg.iam_instance_profile_id
  }
  provider = aws.singapore

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }
  monitoring {
    enabled = true
  }

  vpc_security_group_ids = [module.account_ssm_sg.id]

  ## IF you want to use the Golden Image, comment out the user_data section below. Otherwise, uncomment it to use the default Amazon Linux 2023 image with custom user data script.

  #   user_data = base64encode(templatefile("${path.module}/templates/account.sh.tftpl", {
  #     account_vpc_name = var.account_vpc_name
  #   }))

  tag_specifications {
    resource_type = "instance"

    tags = merge(
      {
        "Name" = "${var.account_vpc_name}_lt"
      },
      var.account_vpc_tags
    )
  }

  lifecycle {
    create_before_destroy = true
  }
}

module "account_asg" {
  source = "terraform-aws-modules/autoscaling/aws"
  providers = {
    aws = aws.singapore
  }
  version = "9.3.2"

  #Instance_name
  instance_name = "${var.account_vpc_name}_ec2"

  # Autoscaling group
  name = "${var.account_vpc_name}_asg"

  min_size                  = var.account_asg_min_size
  max_size                  = var.account_asg_max_size
  desired_capacity          = var.account_asg_desired_capacity
  wait_for_capacity_timeout = 0
  health_check_type         = "EC2"
  vpc_zone_identifier = [module.account_vpc.private_subnets[0], module.account_vpc.private_subnets[1], module.account_vpc.private_subnets[2]
  ]
  # Attach ALB Target Group
  traffic_source_attachments = {
    account = {
      traffic_source_identifier = aws_lb_target_group.account.arn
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
  launch_template_id      = aws_launch_template.account.id
  launch_template_version = "$Latest"

  # IAM role & instance profile
  create_iam_instance_profile = true
  iam_role_name               = "${var.account_vpc_name}_instance_role"
  iam_role_path               = "/ec2/"
  iam_role_description        = "IAM role example"
  iam_role_tags = {
    CustomIamRole = "Yes"
  }
  iam_role_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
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
      "Name" = "${var.account_vpc_name}_asg"
    },
    var.account_vpc_tags
  )
}
#----------------------------------------------------------------------
# Create Prefix list for Account to allow access from Statement Private Subnets
#----------------------------------------------------------------------
resource "aws_ec2_managed_prefix_list" "tokyo_statement_pri_subnet_2_sg_account" {
  provider = aws.singapore

  name           = var.account_prefix_list_name
  address_family = "IPv4"
  max_entries    = 5

  entry {
    cidr        = "172.16.68.0/24"
    description = "Tokyo Statement private subnet 1"
  }

  entry {
    cidr        = "172.16.69.0/24"
    description = "Tokyo Statement private subnet 2"
  }

  entry {
    cidr        = "172.16.70.0/24"
    description = "Tokyo Statement private subnet 3"
  }

  tags = merge(
    {
      "Name" = "${var.account_vpc_name}_prefix_list"
    },
    var.account_vpc_tags
  )
}




