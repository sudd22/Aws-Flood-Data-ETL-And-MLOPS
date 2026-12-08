resource "aws_glue_catalog_database" "flood" {
  for_each = toset([
    "flood_raw",
    "flood_analytics",
    "flood_ci",
    "flood_dev",
    "flood_ml"
  ])
  name = each.value
}