# ======================================
# AWS: S3 STORAGE
# ======================================
resource "aws_s3_bucket" "primary" {
  bucket = var.aws_bucket_name

  tags = {
    Name        = "Terraform-MultiCloud-Lab"
    Environment = "Training"
    ManagedBy   = "Terraform"
    CostCenter  = "Training"
  }
}

# Block all public access to the S3 bucket
resource "aws_s3_bucket_public_access_block" "primary" {
  bucket = aws_s3_bucket.primary.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

# Enable default server-side encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "primary" {
  bucket = aws_s3_bucket.primary.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Enable bucket versioning
resource "aws_s3_bucket_versioning" "primary" {
  bucket = aws_s3_bucket.primary.id

  versioning_configuration {
    status = "Enabled"
  }
}

# ======================================
# AZURE: RESOURCE GROUP + STORAGE ACCOUNT
# ======================================
resource "azurerm_resource_group" "lab" {
  name     = "rg-tf-multicloud-lab"
  location = var.azure_location

  tags = {
    Environment = "Training"
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_storage_account" "lab" {
  name                = var.azure_storage_account_name
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location

  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  tags = {
    Environment = "Training"
    ManagedBy   = "Terraform"
  }
}

# ======================================
# GCP: CLOUD STORAGE BUCKET
# ======================================
resource "google_storage_bucket" "lab" {
  name          = var.gcp_bucket_name
  location      = var.gcp_region
  storage_class = "STANDARD"

  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false

  labels = {
    environment = "training"
    managedby   = "terraform"
  }
}
