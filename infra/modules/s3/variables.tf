variable "env" {
  description = "Environment name: dev, staging, prod"
  type        = string
}

variable "project" {
  description = "Project name for tagging"
  type        = string
  default     = "swarasa"
}

variable "phase" {
  description = "Project phase for tagging"
  type        = string
  default     = "phase1"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "cors_allowed_origins" {
  description = "Browser origins allowed to POST photo uploads to the media bucket (the app's origins, e.g. the Amplify URL)"
  type        = list(string)
}
