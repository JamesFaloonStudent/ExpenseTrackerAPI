## Code by James Faloon Dec 2026 
## Make Sure the frontend is deployed before the backend 


# get the data from the S3 Bucket 
# In the API's Terraform
data "aws_s3_bucket" "frontend" {
  bucket = var.s3-bucket-name
}


# make the dyanmodb table 
resource "aws_dynamodb_table" "expenses" {
  name         = "expenses"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }
}

# code to hold the main docker image 
resource "aws_ecr_repository" "expense-docker" {
  name                 = "expense-api"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}


# IaM Role for lambda api access lambda uses S3 and DyanmoDB so they must be included 
data "aws_iam_policy_document" "api-access" {
  statement {
    sid       = "S3Objects"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${var.s3-bucket-name}/*"]
  }

  statement {
    sid       = "S3List"
    actions   = ["s3:ListBucket"]
    resources = [data.aws_s3_bucket.frontend.arn]
  }

  statement {
    sid = "DynamoDB"
    actions = [
      "dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:UpdateItem",
      "dynamodb:DeleteItem", "dynamodb:Query", "dynamodb:Scan"
    ]
    resources = [
      aws_dynamodb_table.expenses.arn,
      "${aws_dynamodb_table.expenses.arn}/index/*"
    ]
  }
}

resource "aws_iam_role" "api-access" {
  name               = "lambda_execution_role"
  assume_role_policy = data.aws_iam_policy_document.api-access.json
}



resource "aws_lambda_function" "api" {
  function_name = "expense-api"
  role          = aws_iam_role.api-access.arn
  package_type  = "Image"
  image_uri     = "${aws_ecr_repository.expense-docker.repository_url}:latest"

  image_config {
    entry_point = ["/lambda-entrypoint.sh"]
    command     = ["app.handler"]
  }

  memory_size = 512
  timeout     = 30

  architectures = ["arm64"] # Graviton support for better price/performance
}



## API Gateway V2 Creation 

resource "aws_apigatewayv2_api" "expense-api" {
  name          = "expense-http-api"
  protocol_type = "HTTP"
  cors_configuration {
    allow_origins = [var.cloudfront-domain]
    allow_methods = ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
    allow_headers = ["content-type", "authorization"]
  }
}


resource "aws_apigatewayv2_integration" "lambda" {
  api_id                 = aws_apigatewayv2_api.expense-api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.api.invoke_arn
  payload_format_version = "2.0"
}

# One catch-all route; your Lambda does the routing.
# Or define specific ones like "GET /expenses".
resource "aws_apigatewayv2_route" "proxy" {
  api_id    = aws_apigatewayv2_api.api.id
  route_key = "ANY /{proxy+}"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.api.id
  name        = "$default"
  auto_deploy = true
}

# Let API Gateway invoke the Lambda (easy to forget, and the cause of 500 errors)
resource "aws_lambda_permission" "apigw" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.api.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.api.execution_arn}/*/*"
}

output "api_url" {
  value = aws_apigatewayv2_stage.default.invoke_url
}






