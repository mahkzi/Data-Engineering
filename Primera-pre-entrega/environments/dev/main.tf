module "network" {
  source = "../../modules/network"

  project_name         = var.project_name
  env                  = var.env
  aws_region           = var.aws_region
  vpc_cidr             = var.vpc_cidr
  private_subnet_cidrs = var.private_subnet_cidrs
  azs                  = var.azs
}

module "identity" {
  source = "../../modules/identity"

  project_name          = var.project_name
  env                   = var.env
  lakehouse_bucket_name = module.s3_data_lake.bucket_name
  lakehouse_prefix      = var.lakehouse_prefix
}

module "s3_data_lake" {
  source = "../../modules/s3_data_lake"

  project_name = var.project_name
  env          = var.env

  tags = {
    Environment = var.env
    Project     = var.project_name
  }
}


module "kinesis" {
  source = "../../modules/kinesis"

  project_name = var.project_name
  env          = var.env

  shard_count      = 2
  retention_period = 24

  tags = {
    Environment = var.env
    Project     = var.project_name
  }
}



module "firehose" {
  source = "../../modules/firehose"

  project_name = var.project_name
  env          = var.env

  kinesis_stream_arn = module.kinesis.stream_arn
  kms_key_arn        = module.kinesis.kms_key_arn

  bucket_arn = module.s3_data_lake.bucket_arn
  s3_prefix  = var.lakehouse_prefix

  buffering_size     = 5
  buffering_interval = 60

  tags = {
    Environment = var.env
    Project     = var.project_name
  }
}
