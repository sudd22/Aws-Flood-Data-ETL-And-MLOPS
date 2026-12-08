data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "lake" {
  bucket        = "floodetl-lake-${data.aws_caller_identity.current.account_id}-eu-west-2"
  force_destroy = false
}

resource "aws_s3_bucket_public_access_block" "lake" {
  bucket = aws_s3_bucket.lake.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "lake" {
  bucket = aws_s3_bucket.lake.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_policy" "lake_tls" {
  bucket = aws_s3_bucket.lake.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "DenyInsecureTransport"
      Effect    = "Deny"
      Principal = "*"
      Action    = "s3:*"
      Resource = [
        aws_s3_bucket.lake.arn,
        "${aws_s3_bucket.lake.arn}/*"
      ]
      Condition = {
        Bool = {
          "aws:SecureTransport"       = "false"
          "aws:PrincipalIsAWSService" = "false"
        }
      }
    }]
  })
}

resource "aws_s3_bucket_lifecycle_configuration" "lake" {
  bucket = aws_s3_bucket.lake.id

  dynamic "rule" {
    for_each = {
      "raw/readings_latest/"  = { days = 120, id = "expire-raw-readings-latest" }
      "raw/readings_archive/" = { days = 120, id = "expire-raw-readings-archive" }
      "raw/stations/"         = { days = 120, id = "expire-raw-stations" }
      "raw/measures/"         = { days = 120, id = "expire-raw-measures" }
      "raw_rejects/"          = { days = 14, id = "expire-raw-rejects" }
      "athena-results/"       = { days = 14, id = "expire-athena-results" }
      "dbt-artifacts/"        = { days = 30, id = "expire-dbt-artifacts" }
    }

    content {
      id     = rule.value.id
      status = "Enabled"

      filter {
        prefix = rule.key
      }

      expiration {
        days = rule.value.days
      }
    }
  }

  rule {
    id     = "abort-incomplete-uploads"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 1
    }
  }
}

output "lake_bucket" {
  description = "S3 bucket for flood data and query results."
  value       = aws_s3_bucket.lake.id
}