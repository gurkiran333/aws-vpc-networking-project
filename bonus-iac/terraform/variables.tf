variable "region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Name prefix for resources"
  type        = string
  default     = "three-tier-vpc"
}

variable "my_ip_cidr" {
  description = "Your public IP for SSH, for example 203.0.113.10/32"
  type        = string
}
