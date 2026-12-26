variable "domain_name" {
  description = "Application domain name"
  type        = string
  default     = "*.swhale.click"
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
# HUB VPC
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

# variable "customer_key_name" {
#   description = "The name of the key pair to use for the EC2 instance"
#   type        = string
# }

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

variable "customer_enable_dns_hostnames" {
  description = "Should be true to enable DNS hostnames in the VPC"
  type        = bool
  default     = true
}

variable "customer_enable_dns_support" {
  description = "Should be true to enable DNS support in the VPC"
  type        = bool
  default     = true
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

variable "customer_map_public_ip_on_launch" {
  description = "Specify true to indicate that instances launched into the subnet should be assigned a public IP address. Default is `false`"
  type        = bool
  default     = false
}

variable "customer_public_subnet_names" {
  description = "Explicit values to use in the Name tag on public subnets. If empty, Name tags are generated"
  type        = list(string)
  default     = []
}

variable "customer_public_subnet_suffix" {
  description = "Suffix to append to public subnets name"
  type        = string
  default     = "public"
}

variable "customer_public_subnet_tags" {
  description = "Additional tags for the public subnets"
  type        = map(string)
  default     = {}
}

variable "customer_public_subnet_tags_per_az" {
  description = "Additional tags for the public subnets where the primary key is the AZ"
  type        = map(map(string))
  default     = {}
}

variable "customer_public_route_table_tags" {
  description = "Additional tags for the public route tables"
  type        = map(string)
  default     = {}
}

variable "customer_create_public_internet_gateway_route" {
  description = "Controls if the default routes (IPv4 and IPv6) to the internet gateway should be created for the public subnets"
  type        = bool
  default     = true
}

################################################################################
# Private Subnets
################################################################################

variable "customer_private_subnets" {
  description = "A list of private subnets inside the VPC"
  type        = list(string)
  default     = ["192.168.67.0/24", "192.168.68.0/24", "192.168.69.0/24"]
}

variable "customer_private_subnet_names" {
  description = "Explicit values to use in the Name tag on private subnets. If empty, Name tags are generated"
  type        = list(string)
  default     = []
}

variable "customer_private_subnet_suffix" {
  description = "Suffix to append to private subnets name"
  type        = string
  default     = "private"
}

variable "customer_create_private_nat_gateway_route" {
  description = "Controls if a nat gateway route should be created to give internet access to the private subnets"
  type        = bool
  default     = true
}

variable "customer_private_subnet_tags" {
  description = "Additional tags for the private subnets"
  type        = map(string)
  default     = {}
}

variable "customer_private_subnet_tags_per_az" {
  description = "Additional tags for the private subnets where the primary key is the AZ"
  type        = map(map(string))
  default     = {}
}

variable "customer_private_route_table_tags" {
  description = "Additional tags for the private route tables"
  type        = map(string)
  default     = {}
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

variable "use_name_prefix" {
  description = "Whether to use the name (`name`) as a prefix, appending a random suffix"
  type        = bool
  default     = true
}

variable "description" {
  description = "Description of security group"
  type        = string
  default     = null
}

variable "vpc_id" {
  description = "ID of the VPC where the security group is created"
  type        = string
  default     = null
}

################################################################################
# Ingress Rule(s)
################################################################################

variable "ingress_rules" {
  description = "Map of ingress rules to add to the security group"
  type = map(object({
    name = optional(string)

    cidr_ipv4                    = optional(string)
    cidr_ipv6                    = optional(string)
    description                  = optional(string)
    from_port                    = optional(number)
    ip_protocol                  = optional(string, "tcp")
    prefix_list_id               = optional(string)
    referenced_security_group_id = optional(string)
    tags                         = optional(map(string), {})
    to_port                      = optional(number)
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.ingress_rules :
      length(compact([v.cidr_ipv4, v.cidr_ipv6, v.prefix_list_id, v.referenced_security_group_id])) == 1
    ])
    error_message = "Each ingress rule must set exactly one of cidr_ipv4, cidr_ipv6, prefix_list_id, or referenced_security_group_id."
  }
}

################################################################################
# Egress Rule(s)
################################################################################

variable "egress_rules" {
  description = "Map of egress rules to add to the security group"
  type = map(object({
    name = optional(string)

    cidr_ipv4                    = optional(string)
    cidr_ipv6                    = optional(string)
    description                  = optional(string)
    from_port                    = optional(number)
    ip_protocol                  = optional(string, "tcp")
    prefix_list_id               = optional(string)
    referenced_security_group_id = optional(string)
    tags                         = optional(map(string), {})
    to_port                      = optional(number)
  }))
  default = {}

  validation {
    condition = alltrue([
      for k, v in var.egress_rules :
      length(compact([v.cidr_ipv4, v.cidr_ipv6, v.prefix_list_id, v.referenced_security_group_id])) == 1
    ])
    error_message = "Each egress rule must set exactly one of cidr_ipv4, cidr_ipv6, prefix_list_id, or referenced_security_group_id."
  }
}

################################################################################
# VPC Associations
################################################################################

variable "vpc_associations" {
  description = "Map of VPC IDs to associate the security group to"
  type = map(object({
    vpc_id = string
  }))
  default = {}
}

variable "enable_exclusive_rules" {
  description = "Whether to enforce that only the rules declared by this module exist on the security group. When true, out-of-band rules added via the AWS console or other Terraform configurations will be reverted on next apply"
  type        = bool
  default     = true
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
### Japan VPC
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

variable "account_enable_dns_hostnames" {
  description = "Should be true to enable DNS hostnames in the VPC"
  type        = bool
  default     = true
}

variable "account_enable_dns_support" {
  description = "Should be true to enable DNS support in the VPC"
  type        = bool
  default     = true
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

variable "account_map_public_ip_on_launch" {
  description = "Specify true to indicate that instances launched into the subnet should be assigned a public IP address. Default is `false`"
  type        = bool
  default     = false
}

variable "account_public_subnet_names" {
  description = "Explicit values to use in the Name tag on public subnets. If empty, Name tags are generated"
  type        = list(string)
  default     = []
}

variable "account_public_subnet_suffix" {
  description = "Suffix to append to public subnets name"
  type        = string
  default     = "public"
}

variable "account_public_subnet_tags" {
  description = "Additional tags for the public subnets"
  type        = map(string)
  default     = {}
}

variable "account_public_subnet_tags_per_az" {
  description = "Additional tags for the public subnets where the primary key is the AZ"
  type        = map(map(string))
  default     = {}
}

variable "account_public_route_table_tags" {
  description = "Additional tags for the public route tables"
  type        = map(string)
  default     = {}
}

variable "account_create_public_internet_gateway_route" {
  description = "Controls if the default routes (IPv4 and IPv6) to the internet gateway should be created for the public subnets"
  type        = bool
  default     = true
}

################################################################################
# Private Subnets
################################################################################

variable "account_private_subnets" {
  description = "A list of private subnets inside the VPC"
  type        = list(string)
  default     = ["192.168.131.0/24", "192.168.132.0/24", "192.168.133.0/24"]
}

variable "account_private_subnet_names" {
  description = "Explicit values to use in the Name tag on private subnets. If empty, Name tags are generated"
  type        = list(string)
  default     = []
}

variable "account_private_subnet_suffix" {
  description = "Suffix to append to private subnets name"
  type        = string
  default     = "private"
}

variable "account_create_private_nat_gateway_route" {
  description = "Controls if a nat gateway route should be created to give internet access to the private subnets"
  type        = bool
  default     = true
}

variable "account_private_subnet_tags" {
  description = "Additional tags for the private subnets"
  type        = map(string)
  default     = {}
}

variable "account_private_subnet_tags_per_az" {
  description = "Additional tags for the private subnets where the primary key is the AZ"
  type        = map(map(string))
  default     = {}
}

variable "account_private_route_table_tags" {
  description = "Additional tags for the private route tables"
  type        = map(string)
  default     = {}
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

variable "account_vpc_id" {
  description = "ID of the VPC where the security group is created"
  type        = string
  default     = null
}

#--------------------------------------------------------------------------------
# Account ASG
#--------------------------------------------------------------------------------
variable "account_golden_image" {
  type        = string
  description = "The AMI ID of the golden image to use for the EC2 instance"
  default     = "ami-0646f5d052e6bd4d7"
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

# variable "account_key_name" {
#   description = "The name of the key pair to use for the EC2 instance"
#   type        = string
# }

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

variable "sg_hub_enable_dns_hostnames" {
  description = "Should be true to enable DNS hostnames in the VPC"
  type        = bool
  default     = true
}

variable "sg_hub_enable_dns_support" {
  description = "Should be true to enable DNS support in the VPC"
  type        = bool
  default     = true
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

variable "sg_hub_map_public_ip_on_launch" {
  description = "Specify true to indicate that instances launched into the subnet should be assigned a public IP address. Default is `false`"
  type        = bool
  default     = false
}

variable "sg_hub_public_subnet_names" {
  description = "Explicit values to use in the Name tag on public subnets. If empty, Name tags are generated"
  type        = list(string)
  default     = []
}

variable "sg_hub_public_subnet_suffix" {
  description = "Suffix to append to public subnets name"
  type        = string
  default     = "public"
}

variable "sg_hub_public_subnet_tags" {
  description = "Additional tags for the public subnets"
  type        = map(string)
  default     = {}
}

variable "sg_hub_public_subnet_tags_per_az" {
  description = "Additional tags for the public subnets where the primary key is the AZ"
  type        = map(map(string))
  default     = {}
}

variable "sg_hub_public_route_table_tags" {
  description = "Additional tags for the public route tables"
  type        = map(string)
  default     = {}
}

variable "sg_hub_create_public_internet_gateway_route" {
  description = "Controls if the default routes (IPv4 and IPv6) to the internet gateway should be created for the public subnets"
  type        = bool
  default     = true
}

################################################################################
# Private Subnets
################################################################################

variable "sg_hub_private_subnets" {
  description = "A list of private subnets inside the VPC"
  type        = list(string)
  default     = ["192.168.3.0/24", "192.168.4.0/24", "192.168.5.0/24"]
}

variable "sg_hub_private_subnet_names" {
  description = "Explicit values to use in the Name tag on private subnets. If empty, Name tags are generated"
  type        = list(string)
  default     = []
}

variable "sg_hub_private_subnet_suffix" {
  description = "Suffix to append to private subnets name"
  type        = string
  default     = "private"
}

variable "sg_hub_create_private_nat_gateway_route" {
  description = "Controls if a nat gateway route should be created to give internet access to the private subnets"
  type        = bool
  default     = true
}

variable "sg_hub_private_subnet_tags" {
  description = "Additional tags for the private subnets"
  type        = map(string)
  default     = {}
}

variable "sg_hub_private_subnet_tags_per_az" {
  description = "Additional tags for the private subnets where the primary key is the AZ"
  type        = map(map(string))
  default     = {}
}

variable "sg_hub_private_route_table_tags" {
  description = "Additional tags for the private route tables"
  type        = map(string)
  default     = {}
}