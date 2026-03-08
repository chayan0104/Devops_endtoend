variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name prefix"
  type        = string
  default     = "devsecops"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
  default     = "10.10.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs"
  type        = list(string)
  default     = ["10.10.1.0/24", "10.10.2.0/24"]
}

variable "availability_zones" {
  description = "Two AZs for high availability of ALB"
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]
}

variable "jenkins_instance_type" {
  type    = string
  default = "t3.medium"
}

variable "k3s_instance_type" {
  type    = string
  default = "t3.small"
}

variable "ami_id" {
  description = "Amazon Linux 2023 AMI ID for your region"
  type        = string
}

variable "key_name" {
  description = "Existing EC2 key pair name"
  type        = string
}
