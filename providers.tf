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
  alias   = "phz"
  profile = "dev01"
}

