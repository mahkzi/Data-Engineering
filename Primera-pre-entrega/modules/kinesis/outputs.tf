
output "stream_name" {
  description = "Nombre del Kinesis Data Stream"
  value       = aws_kinesis_stream.events.name
}

output "stream_arn" {
  description = "ARN del Kinesis Data Stream"
  value       = aws_kinesis_stream.events.arn
}

output "shard_count" {
  description = "Cantidad de shards configurados"
  value       = aws_kinesis_stream.events.shard_count
}

output "kms_key_arn" {
  description = "ARN de la clave KMS utilizada por Kinesis"
  value       = aws_kms_key.kinesis.arn
}
