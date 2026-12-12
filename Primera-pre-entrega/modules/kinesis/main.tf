
locals {
  stream_name = "${var.project_name}-${var.env}-events"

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

# Clave KMS para cifrar el stream
resource "aws_kms_key" "kinesis" {
  description             = "KMS key for ${local.stream_name}"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = merge(
    local.common_tags,
    {
      Name = "${local.stream_name}-kms"
    }
  )
}

# Kinesis Data Stream
resource "aws_kinesis_stream" "events" {
  name             = local.stream_name
  shard_count      = var.shard_count
  retention_period = var.retention_period

  stream_mode_details {
    stream_mode = "PROVISIONED"
  }

  encryption_type = "KMS"
  kms_key_id      = aws_kms_key.kinesis.arn

  tags = local.common_tags
}


resource "aws_cloudwatch_metric_alarm" "read_throughput_exceeded" {
  alarm_name        = "${local.stream_name}-read-throughput-exceeded"
  alarm_description = "Detecta excedentes del throughput de lectura de Kinesis."

  namespace   = "AWS/Kinesis"
  metric_name = "ReadProvisionedThroughputExceeded"
  statistic   = "Sum"
  period      = 60

  dimensions = {
    StreamName = aws_kinesis_stream.events.name
  }

  comparison_operator = "GreaterThanThreshold"
  threshold           = 0
  evaluation_periods  = 1
  treat_missing_data  = "notBreaching"
}

resource "aws_cloudwatch_metric_alarm" "write_throughput_exceeded" {
  alarm_name        = "${local.stream_name}-write-throughput-exceeded"
  alarm_description = "Detecta excedentes del throughput de escritura de Kinesis."

  namespace   = "AWS/Kinesis"
  metric_name = "WriteProvisionedThroughputExceeded"
  statistic   = "Sum"
  period      = 60

  dimensions = {
    StreamName = aws_kinesis_stream.events.name
  }

  comparison_operator = "GreaterThanThreshold"
  threshold           = 0
  evaluation_periods  = 1
  treat_missing_data  = "notBreaching"
}
