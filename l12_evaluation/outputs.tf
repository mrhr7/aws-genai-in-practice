output "bucket" {
  value = aws_s3_bucket.eval.id
}

output "role_arn" {
  value = aws_iam_role.eval.arn
}
