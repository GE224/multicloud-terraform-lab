output "aws_bucket_name" {
  description = "AWS S3 bucket name"
  value       = aws_s3_bucket.primary.bucket
}

output "aws_bucket_arn" {
  description = "AWS S3 bucket ARN"
  value       = aws_s3_bucket.primary.arn
}

output "azure_resource_group" {
  description = "Azure Resource Group name"
  value       = azurerm_resource_group.lab.name
}

output "azure_storage_account" {
  description = "Azure Storage Account name"
  value       = azurerm_storage_account.lab.name
}

output "gcp_bucket_name" {
  description = "GCP Cloud Storage bucket name"
  value       = google_storage_bucket.lab.name
}
