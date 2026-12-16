
locals {
  stream_name = "${var.project_name}-${var.env}-firehose"

  clean_prefix = trim(var.s3_prefix, "/")

  log_group_name = "/aws/kinesisfirehose/${local.stream_name}"

  common_tags = merge(
    var.tags,
    {
      Name        = local.stream_name
      Environment = var.env
      Project     = var.project_name
      ManagedBy   = "terraform"
    }
  )
}

# --------------------------------------------------
# IAM Role
# --------------------------------------------------

data "aws_iam_policy_document" "firehose_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "firehose" {
  name               = "${local.stream_name}-role"
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role.json

  tags = local.common_tags
}

# --------------------------------------------------
# IAM Permissions
# --------------------------------------------------

data "aws_iam_policy_document" "firehose_permissions" {
  statement {
    sid    = "ReadKinesisStream"
    effect = "Allow"

    actions = [
      "kinesis:DescribeStream",
      "kinesis:DescribeStreamSummary",
      "kinesis:GetRecords",
      "kinesis:GetShardIterator",
      "kinesis:ListShards"
    ]

    resources = [var.kinesis_stream_arn]
  }

  statement {
    sid    = "DecryptKinesisRecords"
    effect = "Allow"

    actions = [
      "kms:Decrypt",
      "kms:DescribeKey"
    ]

    resources = [var.kms_key_arn]
  }

  statement {
    sid    = "WriteToS3Bucket"
    effect = "Allow"

    actions = [
      "s3:GetBucketLocation",
      "s3:ListBucket",
      "s3:ListBucketMultipartUploads"
    ]

    resources = [var.bucket_arn]
  }

  statement {
    sid    = "WriteToS3Objects"
    effect = "Allow"

    actions = [
      "s3:AbortMultipartUpload",
      "s3:PutObject"
    ]

    resources = ["${var.bucket_arn}/*"]
  }

  statement {
    sid    = "WriteCloudWatchLogs"
    effect = "Allow"

    actions = [
      "logs:CreateLogStream",
      "logs:DescribeLogStreams",
      "logs:PutLogEvents"
    ]

    resources = [
      "${aws_cloudwatch_log_group.firehose.arn}:*"
    ]
  }
}

resource "aws_iam_role_policy" "firehose" {
  name   = "${local.stream_name}-policy"
  role   = aws_iam_role.firehose.id
  policy = data.aws_iam_policy_document.firehose_permissions.json
}

# --------------------------------------------------
# CloudWatch Logs
# --------------------------------------------------

resource "aws_cloudwatch_log_group" "firehose" {
  name              = local.log_group_name
  retention_in_days = 7

  tags = local.common_tags
}

resource "aws_cloudwatch_log_stream" "firehose" {
  name           = "S3Delivery"
  log_group_name = aws_cloudwatch_log_group.firehose.name
}

# --------------------------------------------------
# Kinesis Data Firehose
# --------------------------------------------------

resource "aws_kinesis_firehose_delivery_stream" "events" {
  name        = local.stream_name
  destination = "extended_s3"

  kinesis_source_configuration {
    kinesis_stream_arn = var.kinesis_stream_arn
    role_arn           = aws_iam_role.firehose.arn
  }

  extended_s3_configuration {
    role_arn   = aws_iam_role.firehose.arn
    bucket_arn = var.bucket_arn

    prefix = "${local.clean_prefix}/"

    error_output_prefix = "${local.clean_prefix}/errors/!{firehose:error-output-type}/"

    buffering_size     = var.buffering_size
    buffering_interval = var.buffering_interval

    compression_format = "UNCOMPRESSED"

    cloudwatch_logging_options {
      enabled         = true
      log_group_name  = aws_cloudwatch_log_group.firehose.name
      log_stream_name = aws_cloudwatch_log_stream.firehose.name
    }
  }

  depends_on = [
    aws_iam_role_policy.firehose
  ]

  tags = local.common_tags
}
