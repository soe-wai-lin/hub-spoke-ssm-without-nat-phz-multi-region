#-----------------------------------------------------------------
# VPC Peering Connection between Customer VPC and Singapore Hub VPC
#-----------------------------------------------------------------

resource "aws_vpc_peering_connection" "customer_sg_hub_peering" {
  provider      = aws.singapore
  peer_owner_id = var.peer_owner_aws_id
  peer_vpc_id   = module.sg_hub_vpc.vpc_id
  peer_region   = "ap-southeast-1"
  auto_accept   = false
  depends_on = [
    module.customer_vpc,
    module.sg_hub_vpc
  ]
  vpc_id = module.customer_vpc.vpc_id

  tags = merge(
    {
      Name = "customer_sg_hub_peering"
    },
    var.customer_vpc_tags
  )
}

resource "aws_vpc_peering_connection_accepter" "sg_hub_customer_peering" {
  depends_on = [
    module.customer_vpc,
    module.sg_hub_vpc
  ]
  provider                  = aws.singapore
  vpc_peering_connection_id = aws_vpc_peering_connection.customer_sg_hub_peering.id
  auto_accept               = true
  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  tags = merge(
    {
      Name = "customer_sg_hub_peering"
    },
    var.sg_hub_vpc_tags
  )
}

# Configure requester DNS resolution (Singapore)
resource "aws_vpc_peering_connection_options" "customer_sg_hub_peering" {
  provider = aws.singapore
  depends_on = [
    aws_vpc_peering_connection.customer_sg_hub_peering
  ]
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.sg_hub_customer_peering.id

  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

# Configure accepter DNS resolution
resource "aws_vpc_peering_connection_options" "sg_hub_customer_peering" {
  provider = aws.sg_hub
  depends_on = [
    aws_vpc_peering_connection.customer_sg_hub_peering
  ]
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.sg_hub_customer_peering.id

  accepter {
    allow_remote_vpc_dns_resolution = true
  }
}

resource "aws_route" "customer_to_sg_hub" {
  provider = aws.singapore

  for_each = {
    private = module.customer_vpc.private_route_table_ids[0]
  }

  route_table_id            = each.value
  destination_cidr_block    = module.sg_hub_vpc.vpc_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.customer_sg_hub_peering.id

  depends_on = [
    aws_vpc_peering_connection_accepter.sg_hub_customer_peering
  ]
}

resource "aws_route" "sg_hub_to_customer" {
  provider = aws.sg_hub

  for_each = {
    private = module.sg_hub_vpc.private_route_table_ids[0]
  }

  route_table_id            = each.value
  destination_cidr_block    = module.customer_vpc.vpc_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.customer_sg_hub_peering.id

  depends_on = [
    aws_vpc_peering_connection_accepter.sg_hub_customer_peering
  ]
}

#-----------------------------------------------------------------
# VPC Peering Connection between Account VPC and Singapore Hub VPC
#----------------------------------------------------------------- 
resource "aws_vpc_peering_connection" "account_sg_hub_peering" {
  provider      = aws.singapore
  peer_owner_id = var.peer_owner_aws_id
  peer_vpc_id   = module.sg_hub_vpc.vpc_id
  peer_region   = "ap-southeast-1"
  auto_accept   = false
  depends_on = [
    module.account_vpc,
    module.sg_hub_vpc
  ]
  vpc_id = module.account_vpc.vpc_id

  tags = merge(
    {
      Name = "account_sg_hub_peering"
    },
    var.account_vpc_tags
  )
}

resource "aws_vpc_peering_connection_accepter" "sg_hub_account_peering" {
  depends_on = [
    module.account_vpc,
    module.sg_hub_vpc
  ]
  provider                  = aws.singapore
  vpc_peering_connection_id = aws_vpc_peering_connection.account_sg_hub_peering.id
  auto_accept               = true
  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  tags = merge(
    {
      Name = "account_sg_hub_peering"
    },
    var.sg_hub_vpc_tags
  )
}

# Configure requester DNS resolution (Singapore)
resource "aws_vpc_peering_connection_options" "account_sg_hub_peering" {
  provider = aws.singapore
  depends_on = [
    aws_vpc_peering_connection.account_sg_hub_peering
  ]
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.sg_hub_account_peering.id

  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

# Configure accepter DNS resolution
resource "aws_vpc_peering_connection_options" "sg_hub_account_peering" {
  provider = aws.sg_hub
  depends_on = [
    aws_vpc_peering_connection.account_sg_hub_peering
  ]
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.sg_hub_account_peering.id

  accepter {
    allow_remote_vpc_dns_resolution = true
  }
}

resource "aws_route" "account_to_sg_hub" {
  provider = aws.singapore

  for_each = {
    private = module.account_vpc.private_route_table_ids[0]
  }

  route_table_id            = each.value
  destination_cidr_block    = module.sg_hub_vpc.vpc_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.account_sg_hub_peering.id

  depends_on = [
    aws_vpc_peering_connection_accepter.sg_hub_account_peering
  ]
}

resource "aws_route" "sg_hub_to_account" {
  provider = aws.sg_hub

  for_each = {
    private = module.sg_hub_vpc.private_route_table_ids[0]
  }

  route_table_id            = each.value
  destination_cidr_block    = module.account_vpc.vpc_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.account_sg_hub_peering.id

  depends_on = [
    aws_vpc_peering_connection_accepter.sg_hub_account_peering
  ]
}

#-----------------------------------------------------------------
# VPC Peering Connection between Customer VPC and Account VPC
#----------------------------------------------------------------- 
resource "aws_vpc_peering_connection" "account_customer_peering" {
  provider      = aws.singapore
  peer_owner_id = var.peer_owner_aws_id
  peer_vpc_id   = module.customer_vpc.vpc_id
  peer_region   = "ap-southeast-1"
  auto_accept   = false
  depends_on = [
    module.account_vpc,
    module.sg_hub_vpc
  ]
  vpc_id = module.account_vpc.vpc_id

  tags = merge(
    {
      Name = "account_customer_peering"
    },
    var.account_vpc_tags
  )
}

resource "aws_vpc_peering_connection_accepter" "customer_account_peering" {
  depends_on = [
    module.account_vpc,
    module.customer_vpc
  ]
  provider                  = aws.singapore
  vpc_peering_connection_id = aws_vpc_peering_connection.account_customer_peering.id
  auto_accept               = true
  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  tags = merge(
    {
      Name = "account_customer_peering"
    },
    var.account_vpc_tags
  )
}

# Configure requester DNS resolution (Singapore)
resource "aws_vpc_peering_connection_options" "account_customer_peering" {
  provider = aws.singapore
  depends_on = [
    aws_vpc_peering_connection.account_customer_peering
  ]
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.customer_account_peering.id

  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

# Configure accepter DNS resolution
resource "aws_vpc_peering_connection_options" "account_2_customer_peering" {
  provider = aws.sg_hub
  depends_on = [
    aws_vpc_peering_connection.account_customer_peering
  ]
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.customer_account_peering.id

  accepter {
    allow_remote_vpc_dns_resolution = true
  }
}

resource "aws_route" "account_to_customer" {
  provider = aws.singapore

  for_each = {
    private = module.account_vpc.private_route_table_ids[0]
  }

  route_table_id            = each.value
  destination_cidr_block    = module.customer_vpc.vpc_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.account_customer_peering.id

  depends_on = [
    aws_vpc_peering_connection_accepter.customer_account_peering
  ]
}

resource "aws_route" "customer_to_account" {
  provider = aws.singapore

  for_each = {
    private = module.customer_vpc.private_route_table_ids[0]
  }

  route_table_id            = each.value
  destination_cidr_block    = module.account_vpc.vpc_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.account_customer_peering.id

  depends_on = [
    aws_vpc_peering_connection_accepter.customer_account_peering
  ]
}

#-----------------------------------------------------------------
# VPC Peering Connection between Statement VPC and TK Hub VPC
#----------------------------------------------------------------- 
resource "aws_vpc_peering_connection" "statement_tk_hub_peering" {
  provider      = aws.tokyo
  peer_owner_id = var.peer_owner_aws_id
  peer_vpc_id   = module.tk_hub_vpc.vpc_id
  peer_region   = "ap-northeast-1"
  auto_accept   = false
  depends_on = [
    module.tk_hub_vpc,
    module.statement_vpc
  ]
  vpc_id = module.statement_vpc.vpc_id

  tags = merge(
    {
      Name = "statement_sg_hub_peering"
    },
    var.statement_vpc_tags
  )
}

resource "aws_vpc_peering_connection_accepter" "tk_hub_statement_peering" {
  depends_on = [
    module.statement_vpc,
    module.tk_hub_vpc
  ]
  provider                  = aws.tokyo
  vpc_peering_connection_id = aws_vpc_peering_connection.statement_tk_hub_peering.id
  auto_accept               = true
  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  tags = merge(
    {
      Name = "statement_tk_hub_peering"
    },
    var.tk_hub_vpc_tags
  )
}

# Configure requester DNS resolution 
resource "aws_vpc_peering_connection_options" "statement_tk_hub_peering" {
  provider = aws.tokyo
  depends_on = [
    aws_vpc_peering_connection.statement_tk_hub_peering
  ]
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.tk_hub_statement_peering.id

  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

# Configure accepter DNS resolution
resource "aws_vpc_peering_connection_options" "tk_hub_statement_peering" {
  provider = aws.tokyo
  depends_on = [
    aws_vpc_peering_connection.statement_tk_hub_peering
  ]
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.tk_hub_statement_peering.id

  accepter {
    allow_remote_vpc_dns_resolution = true
  }
}

resource "aws_route" "statement_to_tk_hub" {
  provider = aws.tokyo

  for_each = {
    private = module.statement_vpc.private_route_table_ids[0]
  }

  route_table_id            = each.value
  destination_cidr_block    = module.tk_hub_vpc.vpc_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.statement_tk_hub_peering.id

  depends_on = [
    aws_vpc_peering_connection_accepter.tk_hub_statement_peering
  ]
}

resource "aws_route" "tk_hub_to_statement" {
  provider = aws.tokyo

  for_each = {
    private = module.tk_hub_vpc.private_route_table_ids[0]
  }

  route_table_id            = each.value
  destination_cidr_block    = module.statement_vpc.vpc_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.statement_tk_hub_peering.id

  depends_on = [
    aws_vpc_peering_connection_accepter.tk_hub_statement_peering
  ]
}

#-----------------------------------------------------------------
# VPC Peering Connection between Tokyo Statement VPC and Singapore Hub VPC
#-----------------------------------------------------------------

resource "aws_vpc_peering_connection" "statement_sg_hub_peering" {
  provider      = aws.tokyo
  peer_owner_id = var.peer_owner_aws_id
  peer_vpc_id   = module.sg_hub_vpc.vpc_id
  peer_region   = "ap-southeast-1"
  auto_accept   = false
  depends_on = [
    module.statement_vpc,
    module.sg_hub_vpc
  ]
  vpc_id = module.statement_vpc.vpc_id

  tags = merge(
    {
      Name = "statement_sg_hub_peering"
    },
    var.statement_vpc_tags
  )
}

resource "aws_vpc_peering_connection_accepter" "sg_hub_statement_peering" {
  depends_on = [
    module.statement_vpc,
    module.sg_hub_vpc
  ]
  provider                  = aws.singapore
  vpc_peering_connection_id = aws_vpc_peering_connection.statement_sg_hub_peering.id
  auto_accept               = true
  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  tags = merge(
    {
      Name = "statement_sg_hub_peering"
    },
    var.sg_hub_vpc_tags
  )
}

# Configure requester DNS resolution (Singapore)
resource "aws_vpc_peering_connection_options" "statement_sg_hub_peering" {
  provider = aws.tokyo
  depends_on = [
    aws_vpc_peering_connection.statement_sg_hub_peering
  ]
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.sg_hub_statement_peering.id

  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

# Configure accepter DNS resolution
resource "aws_vpc_peering_connection_options" "sg_hub_statement_peering" {
  provider = aws.sg_hub
  depends_on = [
    aws_vpc_peering_connection.statement_sg_hub_peering
  ]
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.sg_hub_statement_peering.id

  accepter {
    allow_remote_vpc_dns_resolution = true
  }
}

resource "aws_route" "statement_to_sg_hub" {
  provider = aws.tokyo

  for_each = {
    private = module.statement_vpc.private_route_table_ids[0]
  }

  route_table_id            = each.value
  destination_cidr_block    = module.sg_hub_vpc.vpc_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.statement_sg_hub_peering.id

  depends_on = [
    aws_vpc_peering_connection_accepter.sg_hub_statement_peering
  ]
}

resource "aws_route" "sg_hub_to_statement" {
  provider = aws.sg_hub

  for_each = {
    private = module.sg_hub_vpc.private_route_table_ids[0]
  }

  route_table_id            = each.value
  destination_cidr_block    = module.statement_vpc.vpc_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.statement_sg_hub_peering.id

  depends_on = [
    aws_vpc_peering_connection_accepter.sg_hub_statement_peering
  ]
}

#-----------------------------------------------------------------
# VPC Peering Connection between Tokyo Statement VPC and Singapore Account VPC
#-----------------------------------------------------------------

resource "aws_vpc_peering_connection" "statement_account_peering" {
  provider      = aws.tokyo
  peer_owner_id = var.peer_owner_aws_id
  peer_vpc_id   = module.account_vpc.vpc_id
  peer_region   = "ap-southeast-1"
  auto_accept   = false
  depends_on = [
    module.statement_vpc,
    module.account_vpc
  ]
  vpc_id = module.statement_vpc.vpc_id

  tags = merge(
    {
      Name = "statement_account_peering"
    },
    var.statement_vpc_tags
  )
}

resource "aws_vpc_peering_connection_accepter" "account_statement_peering" {
  depends_on = [
    module.statement_vpc,
    module.account_vpc
  ]
  provider                  = aws.singapore
  vpc_peering_connection_id = aws_vpc_peering_connection.statement_account_peering.id
  auto_accept               = true
  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  tags = merge(
    {
      Name = "statement_account_peering"
    },
    var.account_vpc_tags
  )
}

# Configure requester DNS resolution (Singapore)
resource "aws_vpc_peering_connection_options" "statement_account_peering" {
  provider = aws.tokyo
  depends_on = [
    aws_vpc_peering_connection.statement_account_peering
  ]
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.account_statement_peering.id

  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

# Configure accepter DNS resolution
resource "aws_vpc_peering_connection_options" "account_statement_peering" {
  provider = aws.singapore
  depends_on = [
    aws_vpc_peering_connection.statement_account_peering
  ]
  vpc_peering_connection_id = aws_vpc_peering_connection_accepter.account_statement_peering.id

  accepter {
    allow_remote_vpc_dns_resolution = true
  }
}

resource "aws_route" "statement_to_account" {
  provider = aws.tokyo

  for_each = {
    private = module.statement_vpc.private_route_table_ids[0]
  }

  route_table_id            = each.value
  destination_cidr_block    = module.account_vpc.vpc_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.statement_account_peering.id

  depends_on = [
    aws_vpc_peering_connection_accepter.account_statement_peering
  ]
}

resource "aws_route" "account_to_statement" {
  provider = aws.singapore

  for_each = {
    private = module.account_vpc.private_route_table_ids[0]
  }

  route_table_id            = each.value
  destination_cidr_block    = module.statement_vpc.vpc_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.statement_account_peering.id

  depends_on = [
    aws_vpc_peering_connection_accepter.account_statement_peering
  ]
}
