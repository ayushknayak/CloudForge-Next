variable "project_prefix" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "alert_email" {
  type    = string
  default = ""
}

variable "staging_bucket_name" {
  type = string
}

variable "production_bucket_name" {
  type = string
}
