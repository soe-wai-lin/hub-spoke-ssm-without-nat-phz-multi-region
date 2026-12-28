variable "domain_name" {
  description = "Application domain name"
  type        = string
  default     = "www.swhale.click"
}

variable "hosted_zone_id" {
  description = "Existing Route 53 hosted zone ID"
  type        = string
  default     = "Z06073511MVY0H597QCL2"
}

variable "account_domain_name" {
  description = "Application domain name"
  type        = string
  default     = "account.swhale.click"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "acm_region" {
  description = "The AWS region to deploy ACM resources in."
  type        = string
  default     = "us-east-1"
}
#---------------------------------------------------
# SG HUB VPC
#---------------------------------------------------
variable "sg_hub_region" {
  description = "The AWS region to deploy resources in."
  type        = string
  default     = "ap-southeast-1"
}

#---------------------------------------------------
# Customer VPC
#---------------------------------------------------
variable "customer_region" {
  description = "The AWS region to deploy resources in."
  type        = string
  default     = "ap-southeast-1"
}

variable "customer_create_vpc" {
  description = "Controls if VPC should be created (it affects almost all resources)"
  type        = bool
  default     = true
}

variable "customer_tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default = {
    Terraform   = "true"
    Environment = "dev"
  }
}

#-------------------------------------------------------------------------------
# Peer Owner AWS AccountID 
#-------------------------------------------------------------------------------

variable "peer_owner_aws_id" {
  default = "851725184910"
  type    = string
}

################################################################################
# VPC
################################################################################

variable "customer_vpc_name" {
  description = "Name to be used on all the resources as identifier"
  type        = string
  default     = "customer_module"
}

variable "customer_instance_type" {
  description = "The instance type to use for the EC2 instance"
  type        = string
  default     = "t3.micro"
}


variable "customer_cidr" {
  description = "(Optional) The IPv4 CIDR block for the VPC. CIDR can be explicitly set or it can be derived from IPAM using `ipv4_netmask_length` & `ipv4_ipam_pool_id`"
  type        = string
  default     = "192.168.64.0/18"
}


variable "customer_azs" {
  description = "A list of availability zones names or ids in the region"
  type        = list(string)
  default     = ["ap-southeast-1a", "ap-southeast-1b", "ap-southeast-1c"]
}

variable "customer_vpc_tags" {
  description = "Additional tags for the VPC"
  type        = map(string)
  default     = {}
}

variable "customer_tg_port" {
  description = "The port on which the target receives traffic"
  type        = number
  default     = 9000
}

variable "customer_tg_protocol" {
  description = "The protocol to use for routing traffic to the targets"
  type        = string
  default     = "HTTP"
}

variable "customer_lb_listener_port" {
  description = "The port on which the load balancer is listening"
  type        = number
  default     = 80
}

################################################################################
# Publiс Subnets
################################################################################

variable "customer_public_subnets" {
  description = "A list of public subnets inside the VPC"
  type        = list(string)
  default     = ["192.168.64.0/24", "192.168.65.0/24", "192.168.66.0/24"]
}

################################################################################
# Private Subnets
################################################################################

variable "customer_private_subnets" {
  description = "A list of private subnets inside the VPC"
  type        = list(string)
  default     = ["192.168.67.0/24", "192.168.68.0/24", "192.168.69.0/24"]
}

#--------------------------------------------------------------------------------
# Prefix List
#--------------------------------------------------------------------------------

variable "customer_prefix_list_name" {
  description = "Name of the prefix list"
  type        = string
  default     = "customer_prefix_list"
}

################################################################################
# Security Group
################################################################################

variable "customer_security_group_name" {
  description = "Name of security group"
  type        = string
  default     = "customer_sg_https_ingress"
}

#--------------------------------------------------------------------------------
# Customers ASG
#--------------------------------------------------------------------------------
variable "customer_golden_image" {
  type        = string
  description = "The AMI ID of the golden image to use for the EC2 instance"
  default     = "ami-0b1ce7e3ae475abae"
}

variable "customer_asg_min_size" {
  description = "The minimum size of the Auto Scaling group"
  type        = number
  default     = 1
}

variable "customer_asg_max_size" {
  description = "The maximum size of the Auto Scaling group"
  type        = number
  default     = 2
}

variable "customer_asg_desired_capacity" {
  description = "The desired size of the Auto Scaling group"
  type        = number
  default     = 1
}


################################################################################
### Account VPC
################################################################################
variable "account_region" {
  description = "The AWS region to deploy resources in."
  type        = string
  default     = "ap-southeast-1"
}

variable "account_create_vpc" {
  description = "Controls if VPC should be created (it affects almost all resources)"
  type        = bool
  default     = true
}

variable "account_tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default = {
    Terraform   = "true"
    Environment = "dev"
  }
}

################################################################################
# VPC
################################################################################

variable "account_vpc_name" {
  description = "Name to be used on all the resources as identifier"
  type        = string
  default     = "account_module"
}

variable "account_cidr" {
  description = "(Optional) The IPv4 CIDR block for the VPC. CIDR can be explicitly set or it can be derived from IPAM using `ipv4_netmask_length` & `ipv4_ipam_pool_id`"
  type        = string
  default     = "192.168.128.0/18"
}


variable "account_azs" {
  description = "A list of availability zones names or ids in the region"
  type        = list(string)
  default     = ["ap-southeast-1a", "ap-southeast-1b", "ap-southeast-1c"]
}

variable "account_vpc_tags" {
  description = "Additional tags for the VPC"
  type        = map(string)
  default     = {}
}

################################################################################
# Publiс Subnets
################################################################################

variable "account_public_subnets" {
  description = "A list of public subnets inside the VPC"
  type        = list(string)
  default     = ["192.168.128.0/24", "192.168.129.0/24", "192.168.130.0/24"]
}

################################################################################
# Private Subnets
################################################################################

variable "account_private_subnets" {
  description = "A list of private subnets inside the VPC"
  type        = list(string)
  default     = ["192.168.131.0/24", "192.168.132.0/24", "192.168.133.0/24"]
}

#--------------------------------------------------------------------------------
# Prefix List
#--------------------------------------------------------------------------------

variable "account_prefix_list_name" {
  description = "Name of the prefix list"
  type        = string
  default     = "account_prefix_list"
}

################################################################################
# Security Group
################################################################################

variable "account_security_group_name" {
  description = "Name of security group"
  type        = string
  default     = "account_sg_https_ingress"
}

#--------------------------------------------------------------------------------
# Account ASG
#--------------------------------------------------------------------------------
variable "account_golden_image" {
  type        = string
  description = "The AMI ID of the golden image to use for the EC2 instance"
  default     = "ami-0854e52687e6bf8d0"
}
variable "account_asg_min_size" {
  description = "The minimum size of the Auto Scaling group"
  type        = number
  default     = 1
}

variable "account_asg_max_size" {
  description = "The maximum size of the Auto Scaling group"
  type        = number
  default     = 2
}

variable "account_asg_desired_capacity" {
  description = "The desired size of the Auto Scaling group"
  type        = number
  default     = 1
}

variable "account_tg_port" {
  description = "The port on which the target receives traffic"
  type        = number
  default     = 9000
}

variable "account_tg_protocol" {
  description = "The protocol to use for routing traffic to the targets"
  type        = string
  default     = "HTTP"
}

variable "account_lb_listener_port" {
  description = "The port on which the load balancer is listening"
  type        = number
  default     = 80
}

variable "account_instance_type" {
  description = "The instance type to use for the EC2 instance"
  type        = string
  default     = "t3.micro"
}

#--------------------------------------------------------------------------------
# SG Hub VPC
#--------------------------------------------------------------------------------

variable "sg_hub_vpc_name" {
  description = "Name to be used on all the resources as identifier"
  type        = string
  default     = "sg_hub_module"
}

variable "sg_hub_cidr" {
  description = "(Optional) The IPv4 CIDR block for the VPC. CIDR can be explicitly set or it can be derived from IPAM using `ipv4_netmask_length` & `ipv4_ipam_pool_id`"
  type        = string
  default     = "192.168.0.0/18"
}


variable "sg_hub_azs" {
  description = "A list of availability zones names or ids in the region"
  type        = list(string)
  default     = ["ap-southeast-1a", "ap-southeast-1b", "ap-southeast-1c"]
}

variable "sg_hub_vpc_tags" {
  description = "Additional tags for the VPC"
  type        = map(string)
  default     = {}
}

################################################################################
# Publiс Subnets
################################################################################

variable "sg_hub_public_subnets" {
  description = "A list of public subnets inside the VPC"
  type        = list(string)
  default     = ["192.168.0.0/24", "192.168.1.0/24", "192.168.2.0/24"]
}

################################################################################
# Private Subnets
################################################################################

variable "sg_hub_private_subnets" {
  description = "A list of private subnets inside the VPC"
  type        = list(string)
  default     = ["192.168.3.0/24", "192.168.4.0/24", "192.168.5.0/24"]
}

#--------------------------------------------------------------------------------
# TK HUB VPC
#--------------------------------------------------------------------------------
variable "tk_hub_region" {
  description = "The AWS region to deploy resources in."
  type        = string
  default     = "ap-northeast-1"
}

variable "tk_hub_vpc_name" {
  description = "Name to be used on all the resources as identifier"
  type        = string
  default     = "tk_hub_module"
}

variable "tk_hub_cidr" {
  description = "(Optional) The IPv4 CIDR block for the VPC. CIDR can be explicitly set or it can be derived from IPAM using `ipv4_netmask_length` & `ipv4_ipam_pool_id`"
  type        = string
  default     = "172.16.0.0/18"
}


variable "tk_hub_azs" {
  description = "A list of availability zones names or ids in the region"
  type        = list(string)
  default     = ["ap-northeast-1a", "ap-northeast-1c", "ap-northeast-1d"]
}

variable "tk_hub_vpc_tags" {
  description = "Additional tags for the VPC"
  type        = map(string)
  default     = {}
}

################################################################################
# Publiс Subnets
################################################################################

variable "tk_hub_public_subnets" {
  description = "A list of public subnets inside the VPC"
  type        = list(string)
  default     = ["172.16.0.0/24", "172.16.1.0/24", "172.16.2.0/24"]
}

################################################################################
# Private Subnets
################################################################################

variable "tk_hub_private_subnets" {
  description = "A list of private subnets inside the VPC"
  type        = list(string)
  default     = ["172.16.3.0/24", "172.16.4.0/24", "172.16.5.0/24"]
}

#---------------------------------------------------
# TK Statement VPC
#---------------------------------------------------
variable "statement_region" {
  description = "The AWS region to deploy resources in."
  type        = string
  default     = "ap-northeast-1"
}

variable "statement_tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default = {
    Terraform   = "true"
    Environment = "dev"
  }
}

variable "statement_domain_name" {
  description = "Application domain name"
  type        = string
  default     = "statement.swhale.click"
}

################################################################################
# VPC
################################################################################

variable "statement_vpc_name" {
  description = "Name to be used on all the resources as identifier"
  type        = string
  default     = "statement_module"
}

variable "statement_instance_type" {
  description = "The instance type to use for the EC2 instance"
  type        = string
  default     = "t3.micro"
}


variable "statement_cidr" {
  description = "(Optional) The IPv4 CIDR block for the VPC. CIDR can be explicitly set or it can be derived from IPAM using `ipv4_netmask_length` & `ipv4_ipam_pool_id`"
  type        = string
  default     = "172.16.64.0/18"
}


variable "statement_azs" {
  description = "A list of availability zones names or ids in the region"
  type        = list(string)
  default     = ["ap-northeast-1a", "ap-northeast-1d", "ap-northeast-1c"]
}

variable "statement_vpc_tags" {
  description = "Additional tags for the VPC"
  type        = map(string)
  default     = {}
}

variable "statement_tg_port" {
  description = "The port on which the target receives traffic"
  type        = number
  default     = 9000
}

variable "statement_tg_protocol" {
  description = "The protocol to use for routing traffic to the targets"
  type        = string
  default     = "HTTP"
}

variable "statement_lb_listener_port" {
  description = "The port on which the load balancer is listening"
  type        = number
  default     = 80
}

################################################################################
# Publiс Subnets
################################################################################

variable "statement_public_subnets" {
  description = "A list of public subnets inside the VPC"
  type        = list(string)
  default     = ["172.16.64.0/24", "172.16.65.0/24", "172.16.66.0/24"]
}

################################################################################
# Private Subnets
################################################################################

variable "statement_private_subnets" {
  description = "A list of private subnets inside the VPC"
  type        = list(string)
  default     = ["172.16.67.0/24", "172.16.68.0/24", "172.16.69.0/24"]
}

#--------------------------------------------------------------------------------
# Prefix List
#--------------------------------------------------------------------------------

variable "statement_prefix_list_name" {
  description = "Name of the prefix list"
  type        = string
  default     = "statement_prefix_list"
}

################################################################################
# Security Group
################################################################################

variable "statement_security_group_name" {
  description = "Name of security group"
  type        = string
  default     = "statement_sg_https_ingress"
}

#--------------------------------------------------------------------------------
# TK Statement ASG
#--------------------------------------------------------------------------------

variable "statement_asg_min_size" {
  description = "The minimum size of the Auto Scaling group"
  type        = number
  default     = 1
}

variable "statement_asg_max_size" {
  description = "The maximum size of the Auto Scaling group"
  type        = number
  default     = 2
}

variable "statement_asg_desired_capacity" {
  description = "The desired size of the Auto Scaling group"
  type        = number
  default     = 1
}


