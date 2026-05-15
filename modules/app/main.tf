data "aws_ami" "app_ami" {
  most_recent = true

  filter {
    name   = "name"
    values = [var.ami_filter.name]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = [var.ami_filter.owner]
}

module "tomcat_test_project_sg" {
  source      = "terraform-aws-modules/security-group/aws"
  name        = "${var.instance_name}-sg"
  description = "Security group for Tomcat Test Project"
  version     = "5.3.1"
  vpc_id      = module.tomcat_test_project_vpc.vpc_id

  ingress_rules       = ["http-80-tcp", "https-443-tcp"]
  ingress_cidr_blocks = ["0.0.0.0/0"]

  egress_rules       = ["all-all"]
  egress_cidr_blocks = ["0.0.0.0/0"]
}

resource "aws_iam_role" "ec2_role" {
  name = "${var.instance_name}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.instance_name}-ec2-profile"
  role = aws_iam_role.ec2_role.name
}

module "tomcat_test_project_vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  name    = "${var.instance_name}-vpc"
  version = "6.6.1"

  cidr = "${var.environment.network_prefix}.0.0/16"

  azs             = ["${var.region}a", "${var.region}b", "${var.region}c"]
  private_subnets = ["${var.environment.network_prefix}.1.0/24", "${var.environment.network_prefix}.2.0/24", "${var.environment.network_prefix}.3.0/24"]
  public_subnets  = ["${var.environment.network_prefix}.101.0/24", "${var.environment.network_prefix}.102.0/24", "${var.environment.network_prefix}.103.0/24"]

  enable_nat_gateway = true
  enable_vpn_gateway = false

  tags = {
    Terraform   = "true"
    Environment = var.environment.name
  }
}

module "tomcat_test_project_alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "~> 9.0"

  name    = "${var.instance_name}-alb"
  vpc_id  = module.tomcat_test_project_vpc.vpc_id
  subnets = module.tomcat_test_project_vpc.public_subnets

  # Security Group
  security_groups = [module.tomcat_test_project_sg.security_group_id]

  tags = {
    Environment = var.environment.name
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = module.tomcat_test_project_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tomcat_test_project_target_group.arn
  }
}

module "autoscaling" {
  source  = "terraform-aws-modules/autoscaling/aws"
  version = "9.2.1"

  name = "${var.instance_name}-autoscaling"

  min_size = var.min_size
  max_size = var.max_size

  vpc_zone_identifier = module.tomcat_test_project_vpc.private_subnets

  launch_template_name = var.instance_name
  security_groups      = [module.tomcat_test_project_sg.security_group_id]

  instance_type = var.instance_type
  image_id      = data.aws_ami.app_ami.id

  iam_instance_profile_name = aws_iam_instance_profile.ec2_profile.name

  traffic_source_attachments = {
    tomcat-test-project-alb = {
      traffic_source_identifier = aws_lb_target_group.tomcat_test_project_target_group.arn
    }
  }
}

resource "aws_lb_target_group" "tomcat_test_project_target_group" {
  name     = "${var.instance_name}-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = module.tomcat_test_project_vpc.vpc_id

  health_check {
    enabled             = true
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    path                = "/"
    protocol            = "HTTP"
  }
}
