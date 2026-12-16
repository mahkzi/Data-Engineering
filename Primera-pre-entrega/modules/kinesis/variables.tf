
variable "project_name" {
  description = "Nombre base del proyecto"
  type        = string
}

variable "env" {
  description = "Entorno de despliegue"
  type        = string
}

variable "shard_count" {
  description = "Cantidad inicial de shards del stream"
  type        = number
  default     = 2

  validation {
    condition     = var.shard_count >= 2
    error_message = "El stream debe tener al menos 2 shards."
  }
}

variable "retention_period" {
  description = "Tiempo de retención de registros en horas"
  type        = number
  default     = 24
}

variable "tags" {
  description = "Etiquetas adicionales de los recursos"
  type        = map(string)
  default     = {}
}
