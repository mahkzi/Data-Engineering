
variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
}

variable "env" {
  description = "Entorno de despliegue"
  type        = string
}

variable "tags" {
  description = "Etiquetas adicionales del bucket"
  type        = map(string)
  default     = {}
}

variable "force_destroy" {
  description = "Permite eliminar el bucket aunque tenga objetos"
  type        = bool
  default     = false
}
