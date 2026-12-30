variable "aws_region" {
  description = "AWS region for the lab"
  type        = string
}

variable "aws_profile" {
  description = "AWS CLI profile name"
  type        = string
}

variable "aws_bucket_name" {
  description = "Globally unique AWS S3 bucket name"
  type        = string
}

variable "azure_subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "azure_location" {
  description = "Azure resource location"
  type        = string
}

variable "azure_storage_account_name" {
  description = "Globally unique Azure storage account name"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.azure_storage_account_name))
    error_message = "Use 3-24 characters, lowercase letters and numbers only."
  }
}

variable "gcp_project_id" {
  description = "GCP project ID"
  type        = string
}

variable "gcp_region" {
  description = "GCP region"
  type        = string
}

variable "gcp_bucket_name" {
  description = "Globally unique GCP bucket name"
  type        = string
}
