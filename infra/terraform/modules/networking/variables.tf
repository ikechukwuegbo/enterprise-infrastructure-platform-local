variable "project_name" {
  description = "The project name used in naming resources"
  type        = string
}

variable "aws_region" {
  description = "AWS region for networking resources"
  type        = string
}

variable "cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.10.0.0/16"
}

variable "availability_zones" {
  description = "Availability zones to place subnets into"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}
