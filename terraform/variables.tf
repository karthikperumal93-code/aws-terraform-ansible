variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-southeast-2"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "allowed_ssh_cidr" {
  description = "Your public IP in CIDR form, for example 203.0.113.10/32"
  type        = string
}

variable "public_key_path" {
  description = "Path to the SSH public key to upload"
  type        = string
  default     = "~/.ssh/tf-flask-key.pub"
}

variable "project_name" {
  description = "Prefix used in resource names and tags"
  type        = string
  default     = "flask-iac"
}