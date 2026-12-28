source "amazon-ebs" "ubuntu-image" {
  profile = "dev01"
  ami_name = "${var.owner}-ubuntu-ssm-agent-{{timestamp}}"
  #region = var.jp_aws_region
  region = var.sg_aws_region
  instance_type = var.aws_instance_type
#   ami_groups = ["all"] # makes AMI public
  tags = {
    Name = "${var.owner}-ubuntu-ssm-agent"
    Owner       = var.owner
    Environment = "golden-image"
    OS          = "Ubuntu"
  }
  source_ami_filter {
      filters = {
        virtualization-type = "hvm"
        name = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
        root-device-type = "ebs"
      }
      owners = ["099720109477"]
      most_recent = true
  }
  communicator = "ssh"
  ssh_username = "ubuntu"
}

build {
  sources = [
    "source.amazon-ebs.ubuntu-image"
  ]

  #  provisioner "shell" {
  #    inline = [
  #      "sleep 10",
  #      "sudo snap remove amazon-ssm-agent"
  #    ]
  #  }

  provisioner "shell" {
    script = "ubuntu-customer-service.sh"
    execute_command = "sudo -E bash '{{ .Path }}'"
  }

}
#
#---------------------------------
# Amazon Linux 3
#---------------------------------

#source "amazon-ebs" "amazon-linux-image" {
#  profile       = "dev01"
#  ami_name      = "${var.owner}-AL3-ssm-agent-{{timestamp}}"
#  region        = var.sg_aws_region
#  instance_type = var.aws_instance_type
#
#  # ami_groups = ["all"] # Makes AMI public
#
#  tags = {
#    Name        = "${var.owner}-al3-ssm-agent"
#    Owner       = var.owner
#    Environment = "golden-image"
#    OS          = "Amazon Linux 2023"
#  }
#
#  source_ami_filter {
#    filters = {
#      virtualization-type = "hvm"
#      name                = "al2023-ami-2023.*-kernel-6.1-x86_64"
#      root-device-type    = "ebs"
#    }
#
#    owners      = ["137112412989"]
#    most_recent = true
#  }
#
#  communicator = "ssh"
#  ssh_username = "ec2-user"
#}
#
#build {
#  sources = [
#    "source.amazon-ebs.amazon-linux-image"
#  ]
#
#  #  # Remove SSM Agent if installed
#  #  provisioner "shell" {
#  #    inline = [
#  #      "sudo systemctl disable --now amazon-ssm-agent || true",
#  #      "sudo dnf remove -y amazon-ssm-agent || true"
#  #    ]
#  #  }
#
#  # Install customer service
#  provisioner "shell" {
#    script          = "al3-customer-service.sh"
#    execute_command = "sudo -E bash '{{ .Path }}'"
#  }
#}
#
#
#packer {
#  required_plugins {
#    amazon = {
#      source  = "github.com/hashicorp/amazon"
#      version = ">= 1.8.4"
#    }
#  }
#}
#
