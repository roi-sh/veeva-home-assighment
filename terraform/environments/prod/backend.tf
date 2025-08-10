# terraform {
#   backend "s3" {
#     bucket         = "veeva-home-assignment-backet"
#     key            = "prod/vpc/terraform.tfstate"
#     region         = "eu-north-1"
#     encrypt        = true
#     dynamodb_table = "terraform-state-lock"
#   }
# }