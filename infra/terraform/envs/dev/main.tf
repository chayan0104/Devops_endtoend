locals {
  name = "${var.project_name}-${var.environment}"
  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

module "vpc" {
  source = "../../modules/vpc"

  name                = local.name
  cidr_block          = var.vpc_cidr
  public_subnet_cidrs = var.public_subnet_cidrs
  availability_zones  = var.availability_zones
  tags                = local.tags
}

module "artifacts_bucket" {
  source = "../../modules/s3"

  bucket_name        = "${local.name}-artifacts-${random_id.bucket_suffix.hex}"
  force_destroy      = false
  versioning_enabled = true
  tags               = local.tags
}

module "jenkins_host" {
  source = "../../modules/ec2"

  name             = "${local.name}-jenkins"
  ami_id           = var.ami_id
  instance_type    = var.jenkins_instance_type
  subnet_id        = module.vpc.public_subnet_ids[0]
  vpc_id           = module.vpc.vpc_id
  key_name         = var.key_name
  allowed_ports    = [22, 8080, 8081, 9000]
  root_volume_size = 30
  user_data        = file("${path.module}/userdata/jenkins-tools.sh")
  tags             = local.tags
}

module "k3s_host" {
  source = "../../modules/ec2"

  name             = "${local.name}-k3s"
  ami_id           = var.ami_id
  instance_type    = var.k3s_instance_type
  subnet_id        = module.vpc.public_subnet_ids[1]
  vpc_id           = module.vpc.vpc_id
  key_name         = var.key_name
  allowed_ports    = [22, 80, 443, 6443, 30080]
  root_volume_size = 25
  user_data        = file("${path.module}/userdata/k3s.sh")
  tags             = local.tags
}

module "public_alb" {
  source = "../../modules/alb"

  name              = local.name
  vpc_id            = module.vpc.vpc_id
  subnet_ids        = module.vpc.public_subnet_ids
  target_port       = 30080
  health_check_path = "/healthz"
  tags              = local.tags
}

resource "aws_lb_target_group_attachment" "k3s_node" {
  target_group_arn = module.public_alb.target_group_arn
  target_id        = module.k3s_host.instance_id
  port             = 30080
}
