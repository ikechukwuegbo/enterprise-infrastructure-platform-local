output "vpc_id" {
  description = "The ID of the VPC created for the environment"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs used by the EKS cluster"
  value       = aws_subnet.public[*].id
}
