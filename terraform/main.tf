terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_key_pair" "dsn" {
  key_name   = "dsn-laboratorios"
  public_key = file("${path.module}/../../aws-keys/dsn-laboratorios.pub")
}
