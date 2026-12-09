

variable "cloudfront-domain" {
  type        = string
  description = "the only url allowed to make requests to API gateway"
  default     = "https://d22pgojs6tpmfk.cloudfront.net/"
}


variable "s3-bucket-name" {
  type        = string
  description = "the s3 bucket that holds receipts"
  default     = "amzn-s3-faloonj-expensebucket-us-east-1"
}
