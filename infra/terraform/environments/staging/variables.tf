variable "aws_region" {
  description = "AWS region for the staging environment"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name of the project for the staging deployment"
  type        = string
  default     = "enterprise-staging"
}
