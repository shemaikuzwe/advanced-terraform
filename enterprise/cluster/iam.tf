data "aws_iam_policy_document" "app" {
  statement {
    actions   = ["s3:ListBucket"]
    resources = [var.s3_bucket_arn]
  }
  statement {
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${var.s3_bucket_arn}/*"]
  }
  statement {
    actions   = ["secretsmanager:GetSecretValue"]
    resources = [var.db_secret_arn]
  }
}
# Same as
# resource "aws_iam_policy" "app" {
#   name = "${var.name}-app"
#   policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       { Effect = "Allow", Action = ["s3:ListBucket"], Resource = var.s3_bucket_arn },
#       { Effect = "Allow", Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"], Resource = "${var.s3_bucket_arn}/*" },
#       { Effect = "Allow", Action = ["secretsmanager:GetSecretValue"], Resource = var.db_secret_arn }
#     ]
#   })
# }

resource "aws_iam_policy" "app" {
  name   = "${var.name}-app"
  policy = data.aws_iam_policy_document.app.json
}

resource "aws_iam_role_policy_attachment" "app" {
  role       = module.eks.node_iam_role_name
  policy_arn = aws_iam_policy.app.arn
}