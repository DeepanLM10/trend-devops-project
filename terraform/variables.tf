variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "trend"
}

variable "key_name" {
  description = "EC2 key pair name"
  type        = string
}

variable "jenkins_instance_type" {
  description = "Jenkins EC2 instance type"
  type        = string
  default     = "t3.medium"
}

variable "eks_cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "trend-eks-cluster"
}

variable "node_instance_type" {
  description = "EKS node instance type"
  type        = string
  default     = "t3.medium"
}

