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
data "aws_iam_policy_document" "app_pods_assume" {
  statement {
    actions = ["sts:AssumeRole", "sts:TagSession"]

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "app_pods" {
  name               = "${var.name}-app-pods"
  assume_role_policy = data.aws_iam_policy_document.app_pods_assume.json
}

resource "aws_iam_policy" "app_pods" {
  name   = "${var.name}-app-pods"
  policy = data.aws_iam_policy_document.app.json
}

resource "aws_iam_role_policy_attachment" "app_pods" {
  role       = aws_iam_role.app_pods.name
  policy_arn = aws_iam_policy.app_pods.arn
}

resource "aws_eks_pod_identity_association" "app" {
  cluster_name    = module.eks.cluster_name
  namespace       = "app"
  service_account = "initech"
  role_arn        = aws_iam_role.app_pods.arn
}