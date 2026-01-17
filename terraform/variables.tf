variable "aws_region" {
  description = "AWS Region to deploy to"
  default     = "us-east-1"
}

variable "ami_id" {
  description = "AMI ID for Amazon Linux 2. If empty, will use data source."
  default     = ""
}
