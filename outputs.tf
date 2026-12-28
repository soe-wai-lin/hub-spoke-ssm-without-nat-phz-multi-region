################################################################################
# Customer VPC
################################################################################

output "customer_vpc_id" {
  description = "The ID of the VPC"
  value       = module.customer_vpc.vpc_id
}

output "customer_vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  value       = module.customer_vpc.vpc_cidr_block
}

data "aws_instances" "customer_asg_instances" {
  provider = aws.singapore
  instance_tags = {
    "aws:autoscaling:groupName" = module.customer_asg.autoscaling_group_name
  }
}

output "customer_session_manager_commands" {
  description = "AWS CLI commands to connect to account ASG instances via SSM"

  value = {
    for index, instance_id in data.aws_instances.customer_asg_instances.ids :
    "instance${format("%02d", index + 1)}" =>
    "aws ssm start-session --target ${instance_id} --region ap-souththeast-1 --profile dev01"
  }
}

#-------------------------------------------------------------------------------------
# Customer Security Group
#-------------------------------------------------------------------------------------

output "customer_lb_sgp_id" {
  description = "The ID of the security group created for the customer VPC"
  value       = module.customer_sg_customer_lb.id
}

output "customer_ec2_sgp_id" {
  description = "The ID of the security group created for the customer VPC"
  value       = module.customer_ssm_sg.id
}

#-------------------------------------------------------------------------------------
# Customer Instance Profile
#-------------------------------------------------------------------------------------
output "customer_iam_instance_profile_id" {
  description = "The ID of the IAM instance profile created for the customer VPC"
  value       = module.customer_asg.iam_instance_profile_id
}

################################################################################
# Account VPC
################################################################################

output "account_vpc_id" {
  description = "The ID of the VPC"
  value       = module.account_vpc.vpc_id
}


output "account_vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  value       = module.account_vpc.vpc_cidr_block
}

data "aws_instances" "account_asg_instances" {
  provider = aws.singapore
  instance_tags = {
    "aws:autoscaling:groupName" = module.account_asg.autoscaling_group_name
  }
}

output "account_session_manager_commands" {
  description = "AWS CLI commands to connect to account ASG instances via SSM"

  value = {
    for index, instance_id in data.aws_instances.account_asg_instances.ids :
    "instance${format("%02d", index + 1)}" =>
    "aws ssm start-session --target ${instance_id} --region ap-southeast-1 --profile dev01"
  }
}


#-------------------------------------------------------------------------------------
# Account Security Group
#-------------------------------------------------------------------------------------

output "account_lb_sgp_id" {
  description = "The ID of the security group created for the account VPC"
  value       = module.account_sg_account_lb.id
}

output "account_ec2_sgp_id" {
  description = "The ID of the security group created for the account VPC"
  value       = module.account_ssm_sg.id
}

#-------------------------------------------------------------------------------------
# Account Instance Profile
#-------------------------------------------------------------------------------------
output "account_iam_instance_profile_id" {
  description = "The ID of the IAM instance profile created for the account VPC"
  value       = module.account_asg.iam_instance_profile_id
}

output "s3_endpoint_dns" {
  value = local.s3_endpoint_dns
}

################################################################################
# Statement VPC
################################################################################

output "statement_vpc_id" {
  description = "The ID of the VPC"
  value       = module.statement_vpc.vpc_id
}


output "statement_vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  value       = module.statement_vpc.vpc_cidr_block
}

data "aws_instances" "statement_asg_instances" {
  provider = aws.tokyo
  instance_tags = {
    "aws:autoscaling:groupName" = module.statement_asg.autoscaling_group_name
  }
}

output "statement_session_manager_commands" {
  description = "AWS CLI commands to connect to account ASG instances via SSM"

  value = {
    for index, instance_id in data.aws_instances.statement_asg_instances.ids :
    "instance${format("%02d", index + 1)}" =>
    "aws ssm start-session --target ${instance_id} --region ap-northeast-1 --profile dev01"
  }
}


#-------------------------------------------------------------------------------------
# Account Security Group
#-------------------------------------------------------------------------------------

output "statement_lb_sgp_id" {
  description = "The ID of the security group created for the account VPC"
  value       = module.statement_sg_statement_lb.id
}

output "statement_ec2_sgp_id" {
  description = "The ID of the security group created for the account VPC"
  value       = module.statement_ssm_sg.id
}

#-------------------------------------------------------------------------------------
# Account Instance Profile
#-------------------------------------------------------------------------------------
output "statement_iam_instance_profile_id" {
  description = "The ID of the IAM instance profile created for the statement VPC"
  value       = module.statement_asg.iam_instance_profile_id
}