resource "aws_athena_workgroup" "flood" {
  for_each = {
    prod    = 10
    nonprod = 5
  }
  name          = "floodetl-${each.key}"
  state         = "ENABLED"
  force_destroy = false
  configuration {
    enforce_workgroup_configuration    = false
    publish_cloudwatch_metrics_enabled = true
    bytes_scanned_cutoff_per_query     = each.value * 1024 * 1024 * 1024
    engine_version {
      selected_engine_version = "Athena engine version 3"
    }
    result_configuration {
      output_location = "s3://${aws_s3_bucket.lake.id}/athena-results/${each.key}/"
      encryption_configuration {
        encryption_option = "SSE_S3"
      }
    }
  }
}