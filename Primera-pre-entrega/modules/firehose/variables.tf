
variable "project_name" {
  description = "Nombre base del proyecto"
  type        = string
}

variable "env" {
  description = "Entorno de despliegue"
  type        = string
}

variable "kinesis_stream_arn" {
  description = "ARN del Kinesis Data Stream de origen"
  type        = string
}

variable "kms_key_arn" {
  description = "ARN de la clave KMS del stream"
  type        = string
}

variable "bucket_arn" {
  description = "ARN del bucket S3 de destino"
  type        = string
}

variable "s3_prefix" {
  description = "Prefijo de almacenamiento dentro del bucket"
  type        = string
}

variable "buffering_size" {
  description = "Tamaño del buffer en MB"
  type        = number
  default     = 5
}

variable "buffering_interval" {
  description = "Intervalo del buffer en segundos"
  type        = number
  default     = 60
}

variable "tags" {
  description = "Etiquetas adicionales"
  type        = map(string)
  default     = {}
}
