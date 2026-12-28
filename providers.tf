provider "aws" {
  region  = var.sg_hub_region
  alias   = "sg_hub"
  profile = "dev01"
}

provider "aws" {
  region  = var.customer_region
  alias   = "singapore"
  profile = "dev01"
}

provider "aws" {
  region  = var.acm_region
  alias   = "us_east_1"
  profile = "dev01"
}

provider "aws" {
  alias   = "dev01"
  profile = "dev01"
}

provider "aws" {
  region  = var.tk_hub_region
  alias   = "tk_hub"
  profile = "dev01"
}

provider "aws" {
  region  = var.statement_region
  alias   = "tokyo"
  profile = "dev01"
}
