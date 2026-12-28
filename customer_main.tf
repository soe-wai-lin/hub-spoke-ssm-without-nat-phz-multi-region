module "customer_vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.8.0"

  providers = {
    aws = aws.singapore
  }

  name = var.customer_vpc_name
  cidr = var.customer_cidr

  azs             = var.customer_azs
  private_subnets = var.customer_private_subnets
  public_subnets  = var.customer_public_subnets

  create_igw         = true
  enable_nat_gateway = false
  enable_vpn_gateway = false
  single_nat_gateway = true

  # Common tags for private route tables
  # private_route_table_tags = var.customer_vpc_tags
  private_route_table_tags = merge(
    {
      "Name" = "${var.customer_vpc_name}_private_rt"
    }
  )

  # Common tags for public route tables
  public_route_table_tags = merge(
    {
      "Name" = "${var.customer_vpc_name}_public_rt"
    }
  )

  private_subnet_tags = merge(
    {
      "Name" = "${var.customer_vpc_name}_private_subnet"
    }
  )

  public_subnet_tags = merge(
    {
      "Name" = "${var.customer_vpc_name}_public_subnet"
    }
  )


  tags = merge(
    {
      "Name" = "${var.customer_vpc_name}_vpc"
    },
    var.customer_vpc_tags
  )
}


#---------------------------------------------------------------------
# Create a security group for the customer VPC
#---------------------------------------------------------------------
module "customer_ssm_sg" {
  # depends_on = [
  #   module.account_sg_account_lb
  # ]
  source  = "terraform-aws-modules/security-group/aws"
  version = "6.0.0"
  name    = "${var.customer_vpc_name}_ssm_sg"
  vpc_id  = module.customer_vpc.vpc_id

  providers = {
    aws = aws.singapore
  }

  ingress_rules = {
    customer_lb_2_customer_service_ec2 = {
      from_port                    = 9000
      ip_protocol                  = "tcp"
      referenced_security_group_id = module.customer_sg_customer_lb.id
      description                  = "Allow port 9000 from customer LB"
    }
    # self-all = {
    #   ip_protocol                  = "-1"
    #   referenced_security_group_id = "self"
    #   description                  = "All traffic from members of this SG"
    # }
  }

  egress_rules = {
    # all = {
    #   ip_protocol = "-1"
    #   cidr_ipv4   = "0.0.0.0/0"
    # }
    https = {
      ip_protocol = "tcp"
      to_port     = 443
      cidr_ipv4   = "0.0.0.0/0"
      description = "Allow 443 outbound for SSM"
    }
    customer_ec2_2_account_lb = {
      ip_protocol                  = "tcp"
      to_port                      = "80"
      referenced_security_group_id = module.account_sg_account_lb.id
      description                  = "Allow 80 outbound to account internal LB"
    }
  }

  tags = merge(
    {
      "Name" = "${var.customer_vpc_name}_ssm_sg"
    },
    var.customer_vpc_tags
  )
}

module "customer_sg_customer_lb" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "6.0.0"

  name   = "${var.customer_vpc_name}_customer_lb_sg"
  vpc_id = module.customer_vpc.vpc_id

  providers = {
    aws = aws.singapore
  }

  ingress_rules = {
    http = {
      from_port   = 80
      to_port     = 80
      ip_protocol = "tcp"
      cidr_ipv4   = "0.0.0.0/0"
      description = "HTTP from anywhere"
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
      referenced_security_group_id = module.customer_ssm_sg.id
      description                  = "Allow 9000 outbound to customer EC2 SG"
    }
  }

  tags = merge(
    {
      "Name" = "${var.customer_vpc_name}_customer_lb_sg"
    },
    var.customer_vpc_tags
  )
}

#---------------------------------------------------------------------
#Create EC2 instance in the customer VPC
#---------------------------------------------------------------------
resource "aws_lb_target_group" "customer" {
  provider = aws.singapore
  name     = "customer-tg"
  port     = var.customer_tg_port
  protocol = var.customer_tg_protocol
  vpc_id   = module.customer_vpc.vpc_id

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
      "Name" = "${var.customer_vpc_name}_tg"
    },
    var.customer_vpc_tags
  )
}

resource "aws_lb" "customer" {
  provider           = aws.singapore
  name               = "customer-lb"
  load_balancer_type = "application"
  internal           = false
  subnets            = module.customer_vpc.public_subnets
  security_groups    = [module.customer_sg_customer_lb.id]

  tags = merge(
    {
      "Name" = "${var.customer_vpc_name}_lb"
    },
    var.customer_vpc_tags
  )
}

resource "aws_lb_listener" "customer" {
  provider          = aws.singapore
  load_balancer_arn = aws_lb.customer.arn
  port              = var.customer_lb_listener_port
  protocol          = "HTTP"

  default_action {
    type = "forward"
    forward {
      target_group {
        arn    = aws_lb_target_group.customer.arn
        weight = 100
      }
    }
  }
}

# data "aws_ami" "amazon_linux" {
#   provider    = aws.singapore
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

resource "aws_launch_template" "customer" {
  name_prefix = "${var.customer_vpc_name}_lt"
  # image_id               = data.aws_ami.amazon_linux.id
  image_id               = var.customer_golden_image
  instance_type          = var.customer_instance_type
  update_default_version = "true"
  iam_instance_profile {
    name = module.customer_asg.iam_instance_profile_id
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

  vpc_security_group_ids = [module.customer_ssm_sg.id]

  # # Comment out if use Golden Image

  # user_data = base64encode(templatefile("${path.module}/templates/customer.sh.tftpl", {
  #   customer_vpc_name = var.customer_vpc_name
  # }))

  tag_specifications {
    resource_type = "instance"

    tags = merge(
      {
        "Name" = "${var.customer_vpc_name}_lt"
      },
      var.customer_vpc_tags
    )
  }

  lifecycle {
    create_before_destroy = true
  }
}

module "customer_asg" {
  source = "terraform-aws-modules/autoscaling/aws"
  providers = {
    aws = aws.singapore
  }
  version = "9.3.2"

  #Instance_name
  instance_name = "${var.customer_vpc_name}_ec2"

  # Autoscaling group
  name = "${var.customer_vpc_name}_asg"

  min_size                  = var.customer_asg_min_size
  max_size                  = var.customer_asg_max_size
  desired_capacity          = var.customer_asg_desired_capacity
  wait_for_capacity_timeout = 0
  health_check_type         = "EC2"
  vpc_zone_identifier = [module.customer_vpc.private_subnets[0], module.customer_vpc.private_subnets[1], module.customer_vpc.private_subnets[2]
  ]
  # Attach ALB Target Group
  traffic_source_attachments = {
    customer = {
      traffic_source_identifier = aws_lb_target_group.customer.arn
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
  launch_template_id      = aws_launch_template.customer.id
  launch_template_version = "$Latest"

  # IAM role & instance profile
  create_iam_instance_profile = true
  iam_role_name               = "${var.customer_vpc_name}_instance_role"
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
      "Name" = "${var.customer_vpc_name}_asg"
    },
    var.customer_vpc_tags
  )
}
