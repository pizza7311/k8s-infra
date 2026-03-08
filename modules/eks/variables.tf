# modules/eks/variables.tf
variable "vpc_id" {
  description = "VPC ID from VPC module"
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs from VPC module"
  type        = list(string)
}

variable "github_deployer_arn" {
  description = "GitHub Actions iam use ARN"
  type        = string
}
