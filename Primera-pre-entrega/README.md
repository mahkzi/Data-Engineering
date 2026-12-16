# Data Lakehouse — Infraestructura e ingesta de datos

Proyecto de Data Engineering desarrollado con Terraform, LocalStack, AWS Kinesis, Amazon Data Firehose y Amazon S3.

El objetivo es construir una infraestructura modular como código y desarrollar un flujo de ingesta de eventos en tiempo real, desde su producción hasta su almacenamiento en un Data Lake.

## Contenido

- [1. Arquitectura del proyecto](#1-arquitectura-del-proyecto)
- [2. Tecnologías utilizadas](#2-tecnologías-utilizadas)
- [3. Estructura del repositorio](#3-estructura-del-repositorio)
- [4. Requisitos previos](#4-requisitos-previos)
- [5. Configuración del entorno](#5-configuración-del-entorno)
- [6. Infraestructura con Terraform](#6-infraestructura-con-terraform)
- [7. Ingesta de eventos con Kinesis](#7-ingesta-de-eventos-con-kinesis)
- [8. Entrega de datos con Firehose](#8-entrega-de-datos-con-firehose)
- [9. Productor Python](#9-productor-python)
- [10. Monitoreo con CloudWatch](#10-monitoreo-con-cloudwatch)
- [11. Evidencias de ejecución](#11-evidencias-de-ejecución)
- [12. Comandos de referencia](#12-comandos-de-referencia)

---

## 1. Arquitectura del proyecto

El proyecto se desarrolla en dos etapas.

### Primera entrega: infraestructura base

Se implementa una infraestructura modular con Terraform que contempla:

- VPC y subredes privadas.
- Disponibilidad en distintas zonas.
- S3 Gateway Endpoint.
- Roles y políticas IAM.
- Backend remoto de Terraform en S3.
- Bloqueo del estado mediante DynamoDB.

### Segunda entrega: ingesta en tiempo real

Se incorpora una arquitectura de streaming mediante:

- Amazon Kinesis Data Streams como servicio de recepción de eventos.
- Amazon Kinesis Data Firehose como servicio de entrega.
- Amazon S3 como destino de almacenamiento.
- AWS KMS para cifrado del stream.
- AWS IAM para permisos entre servicios.
- Amazon CloudWatch para monitoreo de throughput.
- Python y Boto3 para producir eventos.

### Flujo de datos

```text
Productor Python (Boto3)
          |
          v
Kinesis Data Streams
  lakehouse-dev-events
       2 shards
          |
          v
Kinesis Data Firehose
  lakehouse-dev-firehose
          |
          v
Amazon S3
  lakehouse-dev-data
          |
          v
streaming/events/
```

Terraform administra la infraestructura y sus dependencias.

---

## 2. Tecnologías utilizadas

| Tecnología | Función |
|---|---|
| Terraform | Infraestructura como código |
| LocalStack | Simulación local de servicios AWS |
| Docker Compose | Orquestación del entorno |
| AWS CLI | Administración y verificación de recursos |
| Python | Desarrollo del productor |
| Boto3 | Comunicación con servicios AWS |
| Kinesis Data Streams | Recepción de eventos |
| Kinesis Data Firehose | Entrega de eventos a S3 |
| Amazon S3 | Almacenamiento de datos |
| AWS KMS | Cifrado de Kinesis |
| AWS IAM | Gestión de identidades y permisos |
| CloudWatch | Monitoreo y alarmas |

---

## 3. Estructura del repositorio

```text
Primera-pre-entrega/
│
├── environments/
│   └── dev/
│       ├── backend.tf
│       ├── main.tf
│       ├── outputs.tf
│       ├── providers.tf
│       ├── terraform.tfvars
│       └── variables.tf
│
├── modules/
│   ├── network/
│   ├── identity/
│   ├── s3_data_lake/
│   ├── kinesis/
│   └── firehose/
│
├── producers/
│   ├── producer.py
│   └── requirements.txt
│
├── docker-compose.yml
├── .gitignore
├── PLAN_OUTPUT.md
└── README.md
```

### Descripción de los módulos

| Módulo | Responsabilidad |
|---|---|
| `network` | VPC, subredes privadas, tablas de rutas y endpoint S3 |
| `identity` | Roles y políticas IAM generales |
| `s3_data_lake` | Bucket de datos, versionado, cifrado y bloqueo de acceso público |
| `kinesis` | Stream Provisioned, shards, clave KMS y alarmas CloudWatch |
| `firehose` | Delivery Stream, rol IAM, permisos y logs |

---

## 4. Requisitos previos

Instalar las siguientes herramientas:

- Docker Desktop.
- Docker Compose.
- Terraform.
- Terraform Local (`tflocal`) o una alternativa compatible con LocalStack.
- AWS CLI.
- Python 3.
- Git.

El entorno utilizado durante el desarrollo incluye:

- Terraform 1.17.1.
- LocalStack 2026.10.8.
- Python 3.13.
- Boto3 1.43.87.

Las versiones pueden variar según el entorno de ejecución.

## 5. Configuración del entorno

### 5.1. Variables de entorno

LocalStack utiliza un token de autenticación cuando la configuración o edición lo requiere.

Configurar `LOCALSTACK_AUTH_TOKEN` en el entorno local, sin publicar su valor en el repositorio.

Para trabajar con AWS CLI contra LocalStack:

```bash
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
```

Estas credenciales son ficticias y se utilizan exclusivamente para el entorno local.

### 5.2. Levantar LocalStack

Desde la raíz del proyecto:

```bash
docker compose up -d localstack jobmanager taskmanager
```

Se levantan los servicios necesarios para trabajar con LocalStack y Flink.

**Importante:** si PostgreSQL ya está utilizando el puerto 5432 por otro proyecto, no ejecutar indiscriminadamente `docker compose up -d`, ya que puede producir un conflicto de puertos. Tampoco detener contenedores pertenecientes a otros proyectos.

Verificar LocalStack:

```bash
curl.exe http://localhost:4566/_localstack/health
```

Endpoint utilizado:

```text
http://localhost:4566
```

### 5.3. Backend remoto de Terraform

El backend utiliza:

- Bucket: `tf-state-dev`
- Key: `infra-base/dev/terraform.tfstate`
- Región: `us-east-1`
- Tabla DynamoDB: `tf-state-lock-dev`

Estos recursos deben existir antes de inicializar Terraform.

El bucket del estado es independiente del bucket de datos del Data Lake.

---

## 6. Infraestructura con Terraform

Ingresar al entorno de desarrollo:

```bash
cd environments/dev
```

Inicializar Terraform:

```bash
tflocal init
```

Formatear los archivos:

```bash
tflocal fmt -recursive
```

Validar la configuración:

```bash
tflocal validate
```

Revisar los cambios:

```bash
tflocal plan
```

Aplicar los cambios después de revisar el plan:

```bash
tflocal apply
```

Para consultar los recursos administrados:

```bash
tflocal state list
```

### Consideraciones

El entorno utiliza un backend remoto para mantener el estado de Terraform.

No se debe confundir:

- `tf-state-dev`: almacenamiento del estado de infraestructura.
- `lakehouse-dev-data`: almacenamiento de los eventos procesados por Firehose.

---

## 7. Ingesta de eventos con Kinesis

Se implementa un Kinesis Data Stream denominado:

```text
lakehouse-dev-events
```

Configuración:

| Parámetro | Valor |
|---|---|
| Stream mode | PROVISIONED |
| Cantidad de shards | 2 |
| Retención | 24 horas |
| Cifrado | KMS |
| Región | us-east-1 |

### ¿Qué es un shard?

Un shard es una unidad de capacidad dentro de Kinesis Data Streams.

Cada registro se asigna a un shard mediante el hash de su `PartitionKey`.

La utilización de distintas claves permite distribuir los registros entre los shards y reducir la concentración de carga.

### Verificar el stream

```bash
aws --endpoint-url=http://localhost:4566 kinesis describe-stream-summary \
  --stream-name lakehouse-dev-events \
  --region us-east-1
```

---

## 8. Entrega de datos con Firehose

Se implementa un delivery stream denominado:

```text
lakehouse-dev-firehose
```

Firehose consume registros desde Kinesis Data Streams y los entrega automáticamente al bucket S3.

Configuración:

| Parámetro | Valor |
|---|---|
| Delivery Stream | lakehouse-dev-firehose |
| Origen | Kinesis Data Streams |
| Destino | Amazon S3 |
| Bucket | lakehouse-dev-data |
| Prefijo | streaming/events/ |
| Buffer size | 5 MB |
| Buffer interval | 60 segundos |
| Compresión | UNCOMPRESSED |
| CloudWatch Logs | Habilitado |

### Rol IAM

Se crea un rol específico para Firehose con permisos para:

- Leer registros de Kinesis.
- Consultar shards.
- Desencriptar registros mediante KMS.
- Escribir objetos en S3.
- Consultar información del bucket.
- Publicar logs en CloudWatch.

### Verificar Firehose

```bash
aws --endpoint-url=http://localhost:4566 firehose describe-delivery-stream \
  --delivery-stream-name lakehouse-dev-firehose \
  --region us-east-1
```

El estado esperado es:

```text
DeliveryStreamStatus: ACTIVE
```

---

## 9. Productor Python

Se desarrolla un productor mediante Python y Boto3.

Ubicación:

```text
producers/producer.py
```

Instalar dependencias:

```bash
python -m pip install -r producers/requirements.txt
```

Ejecutar:

```bash
python producers/producer.py
```

### Funcionamiento

El productor genera 100 eventos sintéticos de compra.

Cada registro contiene:

- `event_id`: identificador del evento.
- `event_type`: tipo de evento.
- `customer_id`: identificador del cliente.
- `amount`: importe del evento.
- `timestamp`: fecha y hora de generación.

Se utilizan 20 identificadores de clientes diferentes como `PartitionKey`.

El productor utiliza `PutRecord` para enviar los eventos individualmente y captura el `ShardId` devuelto por Kinesis.

Esto permite medir la distribución real de los registros entre los shards.

---

## 10. Monitoreo con CloudWatch

Se implementan dos alarmas:

| Alarma | Métrica |
|---|---|
| `lakehouse-dev-events-read-throughput-exceeded` | `ReadProvisionedThroughputExceeded` |
| `lakehouse-dev-events-write-throughput-exceeded` | `WriteProvisionedThroughputExceeded` |

Configuración:

- Namespace: `AWS/Kinesis`.
- Período: 60 segundos.
- Estadística: Sum.
- Umbral: mayor que 0.
- Evaluaciones: 1.
- Datos faltantes: `notBreaching`.

Las alarmas permiten identificar excesos de capacidad de lectura y escritura del stream.

Verificar:

```bash
aws --endpoint-url=http://localhost:4566 cloudwatch describe-alarms \
  --alarm-name-prefix lakehouse-dev-events \
  --region us-east-1
```

Las alarmas se encuentran configuradas para detectar incumplimientos. No se configuraron notificaciones SNS.

---

## 11. Evidencias de ejecución

### 11.1. Distribución de registros por shard

Resultado real de la ejecución del productor:

| ShardId | Registros | Distribución |
|---|---:|---:|
| `shardId-000000000000` | 50 | 50 % |
| `shardId-000000000001` | 50 | 50 % |
| **Total** | **100** | **100 %** |

Resultado:

```text
Registros enviados: 100
Registros fallidos: 0
```

La distribución observada fue equitativa para esta ejecución. No representa una garantía de distribución idéntica en futuras ejecuciones.

### 11.2. Verificación de archivos en S3

Comando utilizado:

```bash
aws --endpoint-url=http://localhost:4566 s3 ls \
  s3://lakehouse-dev-data/ --recursive
```

Resultado: se generaron 10 archivos bajo el prefijo:

```text
streaming/events/
```

Los archivos se organizan mediante particiones temporales de año, mes, día y hora.

### 11.3. Verificación de integridad

Se inspeccionó el contenido de los objetos S3 mediante Python y Boto3.

Resultado real:

```text
--- VERIFICACIÓN DE S3 ---
Archivos encontrados: 10
Registros encontrados: 100
Event IDs únicos: 100
Errores de lectura: 0

VERIFICACIÓN EXITOSA: se encontraron los 100 registros.
```

Esta comprobación confirma que los 100 eventos enviados fueron recuperados desde los archivos almacenados en S3, sin duplicados de `event_id` ni errores de lectura.

### 11.4. Envío de un registro mediante AWS CLI

Se realizó una prueba adicional enviando un evento individual
directamente a Kinesis mediante AWS CLI:

```bash
aws --endpoint-url=http://localhost:4566 kinesis put-record \
  --stream-name lakehouse-dev-events \
  --partition-key customer-cli \
  --data '{"event_id":"cli-001","event_type":"purchase","customer_id":"customer-cli","amount":150.50}' \
  --cli-binary-format raw-in-base64-out \
  --region us-east-1
```

La respuesta devuelve el `ShardId` y el `SequenceNumber` del registro.

{
    "ShardId": "shardId-000000000000",
    "SequenceNumber": "49681086844724276305771520466112798190402108002544910338",
    "EncryptionType": "KMS"
}

Este comando es una prueba adicional independiente del productor Python.

Posteriormente, se localizó el objeto generado por Firehose
en S3 y se recuperó su contenido:

```bash
aws --endpoint-url=http://localhost:4566 s3 cp \
  s3://lakehouse-dev-data/streaming/events/2026/12/12/21/lakehouse-dev-firehose-2026-12-12-21-07-31-c56e87b2-3787-4a4c-ace7-1295f8a4613e \
  -
```
Contenido recuperado:
{"event_id":"cli-001","event_type":"purchase","customer_id":"customer-cli","amount":150.50}
---

## 12. Comandos de referencia

| Acción | Comando |
|---|---|
| Inicializar Terraform | `tflocal init` |
| Formatear Terraform | `tflocal fmt -recursive` |
| Validar Terraform | `tflocal validate` |
| Revisar infraestructura | `tflocal plan` |
| Aplicar infraestructura | `tflocal apply` |
| Consultar estado | `tflocal state list` |
| Ejecutar productor | `python producers/producer.py` |
| Listar objetos S3 | `aws --endpoint-url=http://localhost:4566 s3 ls s3://lakehouse-dev-data/ --recursive` |
| Consultar Kinesis | `aws --endpoint-url=http://localhost:4566 kinesis describe-stream-summary --stream-name lakehouse-dev-events --region us-east-1` |
| Consultar Firehose | `aws --endpoint-url=http://localhost:4566 firehose describe-delivery-stream --delivery-stream-name lakehouse-dev-firehose --region us-east-1` |
| Consultar alarmas | `aws --endpoint-url=http://localhost:4566 cloudwatch describe-alarms --alarm-name-prefix lakehouse-dev-events --region us-east-1` |

---

## Consideraciones finales

- El proyecto utiliza LocalStack para ejecutar y probar los servicios de manera local.
- Los recursos se administran mediante Terraform.
- El bucket de datos tiene versionado, cifrado SSE-S3 y bloqueo de acceso público.
- Kinesis utiliza cifrado KMS.
- Los eventos se almacenan en S3 mediante Firehose.
- Las evidencias documentadas corresponden a ejecuciones reales del entorno local.