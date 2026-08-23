variable "project_name" {
  description = "Project name used in naming resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the EKS cluster"
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs for the EKS cluster"
  type        = list(string)
}

variable "aws_region" {
  description = "AWS region for the EKS cluster"
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version for EKS"
  type        = string
  default     = "1.30"
}

variable "node_group_desired_size" {
  description = "Desired number of EKS managed nodes"
  type        = number
  default     = 2
}

variable "node_group_max_size" {
  description = "Maximum number of EKS managed nodes"
  type        = number
  default     = 3
}

variable "node_group_min_size" {
  description = "Minimum number of EKS managed nodes"
  type        = number
  default     = 1
}

variable "instance_type" {
  description = "EC2 instance type for the worker nodes"
  type        = string
  default     = "t3.medium"
}
