terraform {
  backend "s3" {
    bucket       = "floodetl-tfstate-774667856934-eu-west-2"
    key          = "main/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = true
  }
}