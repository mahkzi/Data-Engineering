
import json
from collections import Counter
from datetime import datetime, timezone

import boto3
from botocore.exceptions import BotoCoreError, ClientError


# Configuración
AWS_ENDPOINT = "http://localhost:4566"
AWS_REGION = "us-east-1"
STREAM_NAME = "lakehouse-dev-events"
TOTAL_RECORDS = 100

# Cliente Kinesis conectado a LocalStack
kinesis = boto3.client(
    "kinesis",
    endpoint_url=AWS_ENDPOINT,
    region_name=AWS_REGION,
    aws_access_key_id="test",
    aws_secret_access_key="test",
)


def generate_record(record_id):
    """Genera un registro de evento sintético."""

    return {
        "event_id": record_id,
        "event_type": "purchase",
        "customer_id": f"customer-{record_id % 20}",
        "amount": round(100 + record_id * 1.5, 2),
        "timestamp": datetime.now(timezone.utc).isoformat(),
    }


def main():
    shard_distribution = Counter()
    successful_records = 0
    failed_records = 0

    print(f"Enviando {TOTAL_RECORDS} registros a {STREAM_NAME}...\n")

    for i in range(1, TOTAL_RECORDS + 1):
        record = generate_record(i)

        # Utilizamos distintos clientes como PartitionKey.
        partition_key = record["customer_id"]

        try:
            response = kinesis.put_record(
                StreamName=STREAM_NAME,
                Data=json.dumps(record).encode("utf-8"),
                PartitionKey=partition_key,
            )

            shard_id = response["ShardId"]
            shard_distribution[shard_id] += 1
            successful_records += 1

        except (BotoCoreError, ClientError) as error:
            failed_records += 1
            print(f"Error enviando registro {i}: {error}")

    print("\n--- RESULTADO DE LA INGESTA ---")
    print(f"Registros enviados: {successful_records}")
    print(f"Registros fallidos: {failed_records}")

    print("\n--- DISTRIBUCIÓN POR SHARD ---")

    if successful_records:
        for shard_id, count in sorted(shard_distribution.items()):
            percentage = count / successful_records * 100
            print(f"{shard_id}: {count} registros ({percentage:.2f}%)")
    else:
        print("No se enviaron registros correctamente.")

    print("\nProceso finalizado.")


if __name__ == "__main__":
    main()
