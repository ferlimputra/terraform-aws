data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  owners = ["099720109477"] # Canonical
}

module "node_test_project_sg" {
  source      = "terraform-aws-modules/security-group/aws"
  name        = "node-test-project-sg"
  description = "Security group for Node Test Project"
  version     = "5.3.1"
  vpc_id      = module.node_test_project_vpc.vpc_id

  ingress_rules       = ["http-80-tcp", "https-443-tcp"]
  ingress_cidr_blocks = ["0.0.0.0/0"]

  egress_rules       = ["all-all"]
  egress_cidr_blocks = ["0.0.0.0/0"]
}

module "node_test_project_vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  name    = "node-test-project-vpc"
  version = "6.6.1"

  cidr = "10.0.0.0/16"

  azs             = ["eu-west-3a", "eu-west-3b", "eu-west-3c"]
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

  enable_nat_gateway = true
  enable_vpn_gateway = true

  tags = {
    Terraform   = "true"
    Environment = "dev"
  }
}

module "node_test_project_alb" {
  source = "terraform-aws-modules/alb/aws"

  name    = "node-test-project-alb"
  vpc_id  = module.node_test_project_vpc.default_vpc_id
  subnets = module.node_test_project_vpc.public_subnets

  # Security Group
  security_groups = [module.node_test_project_sg.security_group_id]

  access_logs = {
    bucket = "node-test-project-alb-logs"
  }

  listeners = {
    node-test-project-http = {
      port     = 80
      protocol = "HTTP"
      forward = {
        target_group_arn = aws_lb_target_group.node_test_project_target_group.arn
      }
    }
  }

  tags = {
    Environment = "dev"
  }
}

resource "aws_lb_target_group" "node_test_project_target_group" {
  name     = "node-test-project-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = module.node_test_project_vpc.vpc_id
}

resource "aws_lb_target_group_attachment" "node_test_project_target_group_attachment" {
  target_group_arn = aws_lb_target_group.node_test_project_target_group.arn
  target_id        = aws_instance.node-test-project.id
  port             = 80
}

resource "aws_instance" "node-test-project" {
  instance_type = var.instance_type
  ami           = data.aws_ami.ubuntu.id

  subnet_id              = module.node_test_project_vpc.public_subnets[0]
  vpc_security_group_ids = [module.node_test_project_sg.security_group_id]

  tags = {
    Name = var.instance_name
  }
}
