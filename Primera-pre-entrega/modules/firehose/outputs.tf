
output "delivery_stream_name" {
  description = "Nombre del delivery stream de Firehose"
  value       = aws_kinesis_firehose_delivery_stream.events.name
}

output "delivery_stream_arn" {
  description = "ARN del delivery stream de Firehose"
  value       = aws_kinesis_firehose_delivery_stream.events.arn
}

output "firehose_role_arn" {
  description = "ARN del rol IAM de Firehose"
  value       = aws_iam_role.firehose.arn
}

output "log_group_name" {
  description = "Nombre del grupo de logs de Firehose"
  value       = aws_cloudwatch_log_group.firehose.name
}
