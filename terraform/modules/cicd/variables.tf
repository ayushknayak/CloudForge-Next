variable "project_prefix" {
  type = string
}

variable "github_repo" {
  type = string
}

variable "github_branch" {
  type = string
}

variable "artifact_bucket_id" {
  type = string
}

variable "artifact_bucket_arn" {
  type = string
}

variable "staging_bucket_id" {
  type = string
}

variable "staging_bucket_arn" {
  type = string
}

variable "production_bucket_id" {
  type = string
}

variable "production_bucket_arn" {
  type = string
}

variable "log_group_name" {
  type = string
}

variable "log_group_arn" {
  type = string
}

variable "sns_topic_arn" {
  type = string
}
