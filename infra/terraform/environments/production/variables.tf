variable "aws_region" {
  description = "AWS region for the production environment"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name of the project for the production deployment"
  type        = string
  default     = "enterprise-production"
}
