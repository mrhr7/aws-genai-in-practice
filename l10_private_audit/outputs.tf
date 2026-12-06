output "function_name" {
  value = aws_lambda_function.ask.function_name
}

output "endpoint_id" {
  value = one(aws_vpc_endpoint.bedrock_runtime[*].id)
}
