variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "ap-south-1"
}

variable "environment" {
  description = "Deployment environment name."
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR range for the VPC."
  type        = string
  default     = "10.30.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR ranges for the two public subnets."
  type        = list(string)
  default     = ["10.30.1.0/24", "10.30.2.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == 2
    error_message = "Exactly two public subnet CIDRs are required."
  }
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "Optional Amazon Linux 2023 AMI ID. Leave empty to use the latest regional SSM parameter."
  type        = string
  default     = ""
}

variable "allowed_http_cidrs" {
  description = "IPv4 CIDR ranges allowed to access the web server."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "bucket_name_prefix" {
  description = "Prefix for the globally unique application S3 bucket."
  type        = string
  default     = "guvi-project03"
}
