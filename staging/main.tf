# ==========================================
# variables.tf
# ==========================================

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "memory-driver-backend"
}

variable "environment" {
  description = "Environment (dev, staging, prod)"
  type        = string
  default     = "prod"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "vpc_id" {
  description = "Existing VPC ID (leave empty to create new VPC)"
  type        = string
  default     = ""
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs for ALB (leave empty if none exist)"
  type        = list(string)
  default     = []
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for ECS tasks"
  type        = list(string)
  default     = []
}

variable "create_public_subnets" {
  description = "Create public subnets in existing VPC if none exist"
  type        = bool
  default     = false
}

variable "create_vpc" {
  description = "Create new VPC and subnets"
  type        = bool
  default     = false
}

variable "vpc_cidr" {
  description = "CIDR block for VPC (if creating new)"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Availability zones (if creating new VPC)"
  type        = list(string)
  default     = ["us-west-2a", "us-west-2b"]
}

variable "container_port" {
  description = "Public-facing container port behind the ALB (nginx in front of Django)"
  type        = number
  default     = 80
}

variable "web_container_port" {
  description = "Internal Django/Gunicorn port (nginx proxies to this)"
  type        = number
  default     = 8000
}

variable "desired_count" {
  description = "Desired number of ECS tasks"
  type        = number
  default     = 2
}

variable "cpu" {
  description = "Task CPU units"
  type        = string
  default     = "2048"
}

variable "memory" {
  description = "Task memory (MB)"
  type        = string
  default     = "4096"
}

# Application variables
variable "allowed_hosts" {
  description = "Allowed hosts for Django"
  type        = string
}

variable "aws_access_key_id" {
  description = "AWS Access Key ID"
  type        = string
  sensitive   = true
}

variable "aws_secret_access_key" {
  description = "AWS Secret Access Key"
  type        = string
  sensitive   = true
}

variable "aws_storage_bucket_name" {
  description = "S3 bucket name (existing)"
  type        = string
}

variable "aws_s3_region_name" {
  description = "S3 region"
  type        = string
}

variable "database_url" {
  description = "PostgreSQL database URL"
  type        = string
  sensitive   = true
}

variable "redis_url" {
  description = "Redis connection URL"
  type        = string
  sensitive   = true
}

variable "secret_key" {
  description = "Django secret key"
  type        = string
  sensitive   = true
}

variable "debug" {
  description = "Debug mode"
  type        = string
  default     = "False"
}

variable "django_settings_module" {
  description = "Django settings module"
  type        = string
  default     = "core.settings.production"
}

# Gunicorn
variable "gunicorn_workers" {
  description = "Gunicorn worker count"
  type        = number
  default     = 4
}

variable "gunicorn_timeout" {
  description = "Gunicorn timeout (seconds)"
  type        = number
  default     = 30
}

variable "gunicorn_log_level" {
  description = "Gunicorn log level"
  type        = string
  default     = "info"
}

# App runtime toggles
variable "run_migrations" {
  description = "Run Django migrations on startup"
  type        = string
  default     = "true"
}

variable "collect_static" {
  description = "Run collectstatic on startup"
  type        = string
  default     = "true"
}

variable "create_superuser" {
  description = "Create a Django superuser on startup"
  type        = string
  default     = "false"
}

variable "django_superuser_username" {
  description = "Superuser username"
  type        = string
  default     = "admin"
}

variable "django_superuser_email" {
  description = "Superuser email"
  type        = string
  default     = "admin@example.com"
}

variable "django_superuser_password" {
  description = "Superuser password"
  type        = string
  sensitive   = true
  default     = ""
}

# Payment / API keys
variable "revenuecat_api_key" {
  description = "RevenueCat API key"
  type        = string
  sensitive   = true
  default     = ""
}

variable "revenuecat_webhook_secret" {
  description = "RevenueCat webhook secret"
  type        = string
  sensitive   = true
  default     = ""
}

# Email
variable "email_backend" {
  description = "Django email backend"
  type        = string
  default     = "django.core.mail.backends.console.EmailBackend"
}

variable "email_host" {
  description = "SMTP host"
  type        = string
  default     = ""
}

variable "email_port" {
  description = "SMTP port"
  type        = number
  default     = 587
}

variable "email_host_user" {
  description = "SMTP username"
  type        = string
  default     = ""
}

variable "email_host_password" {
  description = "SMTP password"
  type        = string
  sensitive   = true
  default     = ""
}

variable "email_use_tls" {
  description = "Whether to use TLS for SMTP"
  type        = string
  default     = "True"
}

# CORS
variable "cors_allowed_origins" {
  description = "Allowed CORS origins"
  type        = string
  default     = "http://localhost:3000"
}

# Timezone
variable "tz" {
  description = "Container timezone"
  type        = string
  default     = "UTC"
}

# Worker scaling
variable "worker_desired_count" {
  description = "Desired number of Django-Q worker tasks"
  type        = number
  default     = 1
}

variable "worker_cpu" {
  description = "Worker task CPU units"
  type        = string
  default     = "2048"
}

variable "worker_memory" {
  description = "Worker task memory (MB)"
  type        = string
  default     = "4096"
}

variable "s3direct_region" {
  description = "S3 Direct region"
  type        = string
}

variable "onesignal_app_id" {
  description = "OneSignal App ID"
  type        = string
  sensitive   = true
  default     = ""
}

variable "onesignal_api_key" {
  description = "OneSignal API Key"
  type        = string
  sensitive   = true
  default     = ""
}

variable "system_support_url" {
  description = "System support URL"
  type        = string
  default     = ""
}

variable "system_logo_url" {
  description = "System logo URL"
  type        = string
  default     = ""
}

variable "aws_secret_name" {
  description = "AWS Secret Name"
  type        = string
  default     = ""
}

variable "ssl_certificate_arn" {
  description = "ARN of SSL certificate in ACM (leave empty to skip HTTPS)"
  type        = string
  default     = ""
}

variable "domain_name" {
  description = "Primary domain name for SSL certificate"
  type        = string
  default     = ""
}

variable "enable_https" {
  description = "Enable HTTPS listener (requires ssl_certificate_arn)"
  type        = bool
  default     = false
}

variable "create_vpc_endpoints" {
  description = "Create VPC endpoints (S3, ECR, SecretsManager, Logs) in this environment"
  type        = bool
  default     = true
}

variable "create_alb" {
  description = "Create a new ALB in this environment"
  type        = bool
  default     = true
}

# If create_alb is false, this configuration assumes the ALB is managed elsewhere.
# The staging configuration can still create its own target groups and ECS services.

# ==========================================
# main.tf
# ==========================================

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "driver-tf-state-bucket" # Create this first
    key            = "staging/ecs-alb/terraform.tfstate"
    region         = "us-west-2"
    encrypt        = true
    dynamodb_table = "terraform-locks" # For state locking
  }

}


provider "aws" {
  region = var.aws_region
}

# ==========================================
# VPC and Networking (Optional)
# ==========================================

# Create VPC if requested
resource "aws_vpc" "main" {
  count = var.create_vpc ? 1 : 0

  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name        = "${var.project_name}-${var.environment}-vpc"
    Environment = var.environment
  }
}

# Internet Gateway (only create for new VPC, use existing for existing VPC)
resource "aws_internet_gateway" "main" {
  count = var.create_vpc ? 1 : 0

  vpc_id = aws_vpc.main[0].id

  tags = {
    Name        = "${var.project_name}-${var.environment}-igw"
    Environment = var.environment
  }
}

# Public Subnets (create new or use existing VPC)
resource "aws_subnet" "public" {
  count = var.create_vpc || var.create_public_subnets ? length(var.availability_zones) : 0

  vpc_id                  = var.create_vpc ? aws_vpc.main[0].id : var.vpc_id
  cidr_block              = cidrsubnet(var.create_vpc ? var.vpc_cidr : data.aws_vpc.existing[0].cidr_block, 8, count.index + 100)
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name        = "${var.project_name}-${var.environment}-public-${var.availability_zones[count.index]}"
    Environment = var.environment
  }
}

# Data source to get existing VPC CIDR when creating public subnets
data "aws_vpc" "existing" {
  count = var.create_public_subnets && !var.create_vpc ? 1 : 0
  id    = var.vpc_id
}

# Data source to get existing Internet Gateway when using existing VPC
data "aws_internet_gateway" "existing" {
  count = !var.create_vpc && var.create_public_subnets ? 1 : 0

  filter {
    name   = "attachment.vpc-id"
    values = [var.vpc_id]
  }
}

# Private Subnets
resource "aws_subnet" "private" {
  count = var.create_vpc ? length(var.availability_zones) : 0

  vpc_id            = aws_vpc.main[0].id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index + 10)
  availability_zone = var.availability_zones[count.index]

  tags = {
    Name        = "${var.project_name}-${var.environment}-private-${var.availability_zones[count.index]}"
    Environment = var.environment
  }
}

# Elastic IPs for NAT Gateways
resource "aws_eip" "nat" {
  count = var.create_vpc ? length(var.availability_zones) : 0

  domain = "vpc"

  tags = {
    Name        = "${var.project_name}-${var.environment}-eip-${var.availability_zones[count.index]}"
    Environment = var.environment
  }
}

# NAT Gateways
resource "aws_nat_gateway" "main" {
  count = var.create_vpc ? length(var.availability_zones) : 0

  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id

  tags = {
    Name        = "${var.project_name}-${var.environment}-nat-${var.availability_zones[count.index]}"
    Environment = var.environment
  }

  depends_on = [aws_internet_gateway.main]
}

# Public Route Table
resource "aws_route_table" "public" {
  count = var.create_vpc || var.create_public_subnets ? 1 : 0

  vpc_id = var.create_vpc ? aws_vpc.main[0].id : var.vpc_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = var.create_vpc ? aws_internet_gateway.main[0].id : data.aws_internet_gateway.existing[0].id
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-public-rt"
    Environment = var.environment
  }
}

# Private Route Tables
resource "aws_route_table" "private" {
  count = var.create_vpc ? length(var.availability_zones) : 0

  vpc_id = aws_vpc.main[0].id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main[count.index].id
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-private-rt-${var.availability_zones[count.index]}"
    Environment = var.environment
  }
}

# Public Route Table Associations
resource "aws_route_table_association" "public" {
  count = var.create_vpc || var.create_public_subnets ? length(var.availability_zones) : 0

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public[0].id
}

# Private Route Table Associations
resource "aws_route_table_association" "private" {
  count = var.create_vpc ? length(var.availability_zones) : 0

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}

# Local variables to use either existing or created VPC/subnets
locals {
  vpc_id             = var.create_vpc ? aws_vpc.main[0].id : var.vpc_id
  public_subnet_ids  = length(var.public_subnet_ids) > 0 ? var.public_subnet_ids : (var.create_vpc || var.create_public_subnets ? aws_subnet.public[*].id : [])
  private_subnet_ids = length(var.private_subnet_ids) > 0 ? var.private_subnet_ids : (var.create_vpc ? aws_subnet.private[*].id : [])
}

# ==========================================
# VPC Endpoints
# ==========================================

# VPC Endpoint for Secrets Manager
resource "aws_vpc_endpoint" "secretsmanager" {
  count               = var.create_vpc_endpoints ? 1 : 0
  vpc_id              = local.vpc_id
  service_name        = "com.amazonaws.${var.aws_region}.secretsmanager"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = length(var.private_subnet_ids) > 0 ? var.private_subnet_ids : aws_subnet.private[*].id
  security_group_ids = [aws_security_group.vpc_endpoints.id]

  tags = {
    Name        = "${var.project_name}-${var.environment}-secretsmanager-endpoint"
    Environment = var.environment
  }
}

# VPC Endpoint for ECR API
resource "aws_vpc_endpoint" "ecr_api" {
  count               = var.create_vpc_endpoints ? 1 : 0
  vpc_id              = local.vpc_id
  service_name        = "com.amazonaws.${var.aws_region}.ecr.api"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = length(var.private_subnet_ids) > 0 ? var.private_subnet_ids : aws_subnet.private[*].id
  security_group_ids = [aws_security_group.vpc_endpoints.id]

  tags = {
    Name        = "${var.project_name}-${var.environment}-ecr-api-endpoint"
    Environment = var.environment
  }
}

# VPC Endpoint for ECR Docker
resource "aws_vpc_endpoint" "ecr_dkr" {
  count               = var.create_vpc_endpoints ? 1 : 0
  vpc_id              = local.vpc_id
  service_name        = "com.amazonaws.${var.aws_region}.ecr.dkr"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = length(var.private_subnet_ids) > 0 ? var.private_subnet_ids : aws_subnet.private[*].id
  security_group_ids = [aws_security_group.vpc_endpoints.id]

  tags = {
    Name        = "${var.project_name}-${var.environment}-ecr-dkr-endpoint"
    Environment = var.environment
  }
}

# VPC Endpoint for S3 (Gateway endpoint - no extra charge)
resource "aws_vpc_endpoint" "s3" {
  count             = var.create_vpc_endpoints ? 1 : 0
  vpc_id            = local.vpc_id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = var.create_vpc ? aws_route_table.private[*].id : data.aws_route_tables.existing[0].ids

  tags = {
    Name        = "${var.project_name}-${var.environment}-s3-endpoint"
    Environment = var.environment
  }
}

# VPC Endpoint for CloudWatch Logs
resource "aws_vpc_endpoint" "logs" {
  count               = var.create_vpc_endpoints ? 1 : 0
  vpc_id              = local.vpc_id
  service_name        = "com.amazonaws.${var.aws_region}.logs"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true

  subnet_ids         = length(var.private_subnet_ids) > 0 ? var.private_subnet_ids : aws_subnet.private[*].id
  security_group_ids = [aws_security_group.vpc_endpoints.id]

  tags = {
    Name        = "${var.project_name}-${var.environment}-logs-endpoint"
    Environment = var.environment
  }
}

# Data source to get all route tables in VPC
data "aws_route_tables" "existing" {
  count = !var.create_vpc ? 1 : 0

  filter {
    name   = "vpc-id"
    values = [local.vpc_id]
  }
}

# ==========================================
# Security Groups
# ==========================================

# Security group for VPC endpoints
resource "aws_security_group" "vpc_endpoints" {
  name        = "${var.project_name}-${var.environment}-vpc-endpoints-sg"
  description = "Security group for VPC endpoints"
  vpc_id      = local.vpc_id

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.existing_for_cidr.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-vpc-endpoints-sg"
    Environment = var.environment
  }
}

# Data source to get VPC CIDR
data "aws_vpc" "existing_for_cidr" {
  id = local.vpc_id
}

# ==========================================
# Security Groups
# ==========================================

resource "aws_security_group" "alb" {
  name        = "${var.project_name}-${var.environment}-alb-sg"
  description = "Security group for ALB"
  vpc_id      = local.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-alb-sg"
    Environment = var.environment
  }
}

resource "aws_security_group" "ecs_tasks" {
  name        = "${var.project_name}-${var.environment}-ecs-tasks-sg"
  description = "Security group for ECS tasks"
  vpc_id      = local.vpc_id

  ingress {
    from_port       = var.container_port
    to_port         = var.container_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-ecs-tasks-sg"
    Environment = var.environment
  }
}

# ==========================================
# ECR Repository
# ==========================================

resource "aws_ecr_repository" "app" {
  name                 = "${var.project_name}-${var.environment}"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}"
    Environment = var.environment
  }
}

resource "aws_ecr_lifecycle_policy" "app" {
  repository = aws_ecr_repository.app.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep last 10 images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 10
      }
      action = {
        type = "expire"
      }
    }]
  })
}

resource "aws_ecr_repository" "nginx" {
  name                 = "${var.project_name}-${var.environment}-nginx"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-nginx"
    Environment = var.environment
  }
}

resource "aws_ecr_lifecycle_policy" "nginx" {
  repository = aws_ecr_repository.nginx.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep last 10 images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 10
      }
      action = {
        type = "expire"
      }
    }]
  })
}

# ==========================================
# Secrets Manager
# ==========================================

resource "aws_secretsmanager_secret" "app_secrets" {
  name                    = "${var.project_name}-${var.environment}-secrets"
  recovery_window_in_days = 7

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-secrets"
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "app_secrets" {
  secret_id = aws_secretsmanager_secret.app_secrets.id
  secret_string = jsonencode({
    # Django
    DJANGO_SETTINGS_MODULE = var.django_settings_module
    DEBUG                  = var.debug
    ALLOWED_HOSTS          = var.allowed_hosts
    SECRET_KEY             = var.secret_key
    DATABASE_URL           = var.database_url
    REDIS_URL              = var.redis_url

    # Gunicorn
    GUNICORN_WORKERS   = tostring(var.gunicorn_workers)
    GUNICORN_BIND      = "0.0.0.0:${var.web_container_port}"
    GUNICORN_LOG_LEVEL = var.gunicorn_log_level
    GUNICORN_TIMEOUT   = tostring(var.gunicorn_timeout)

    # Startup behavior
    RUN_MIGRATIONS            = var.run_migrations
    COLLECT_STATIC            = var.collect_static
    CREATE_SUPERUSER          = var.create_superuser
    DJANGO_SUPERUSER_USERNAME = var.django_superuser_username
    DJANGO_SUPERUSER_EMAIL    = var.django_superuser_email
    DJANGO_SUPERUSER_PASSWORD = var.django_superuser_password

    # Payment/API
    REVENUECAT_API_KEY        = var.revenuecat_api_key
    REVENUECAT_WEBHOOK_SECRET = var.revenuecat_webhook_secret

    # Email
    EMAIL_BACKEND       = var.email_backend
    EMAIL_HOST          = var.email_host
    EMAIL_PORT          = tostring(var.email_port)
    EMAIL_HOST_USER     = var.email_host_user
    EMAIL_HOST_PASSWORD = var.email_host_password
    EMAIL_USE_TLS       = var.email_use_tls

    # AWS
    AWS_ACCESS_KEY_ID       = var.aws_access_key_id
    AWS_SECRET_ACCESS_KEY   = var.aws_secret_access_key
    AWS_STORAGE_BUCKET_NAME = var.aws_storage_bucket_name
    AWS_S3_REGION_NAME      = var.aws_s3_region_name
    S3DIRECT_REGION         = var.s3direct_region

    # CORS
    CORS_ALLOWED_ORIGINS = var.cors_allowed_origins

    # OneSignal
    ONESIGNAL_APP_ID  = var.onesignal_app_id
    ONESIGNAL_API_KEY = var.onesignal_api_key

    # System URLs
    SYSTEM_SUPPORT_URL = var.system_support_url
    SYSTEM_LOGO_URL    = var.system_logo_url

    # AWS Secret
    AWS_SECRET_NAME = var.aws_secret_name

    # Environment
    ENVIRONMENT = var.environment
    TZ          = var.tz
  })
}

# ==========================================
# IAM Roles
# ==========================================

resource "aws_iam_role" "ecs_task_execution" {
  name = "${var.project_name}-${var.environment}-ecs-task-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })

  tags = {
    Name        = "${var.project_name}-${var.environment}-ecs-task-execution-role"
    Environment = var.environment
  }
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution" {
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role_policy" "ecs_secrets" {
  name = "${var.project_name}-${var.environment}-ecs-secrets-policy"
  role = aws_iam_role.ecs_task_execution.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "secretsmanager:GetSecretValue"
      ]
      Resource = [aws_secretsmanager_secret.app_secrets.arn]
    }]
  })
}

resource "aws_iam_role" "ecs_task" {
  name = "${var.project_name}-${var.environment}-ecs-task-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })

  tags = {
    Name        = "${var.project_name}-${var.environment}-ecs-task-role"
    Environment = var.environment
  }
}

resource "aws_iam_role_policy" "ecs_task_s3" {
  name = "${var.project_name}-${var.environment}-ecs-task-s3-policy"
  role = aws_iam_role.ecs_task.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject",
        "s3:ListBucket"
      ]
      Resource = [
        "arn:aws:s3:::${var.aws_storage_bucket_name}",
        "arn:aws:s3:::${var.aws_storage_bucket_name}/*"
      ]
    }]
  })
}

# ==========================================
# Application Load Balancer
# ==========================================

resource "aws_lb" "main" {
  count              = var.create_alb ? 1 : 0
  name               = "${var.project_name}-${var.environment}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = local.public_subnet_ids

  enable_deletion_protection = false

  tags = {
    Name        = "${var.project_name}-${var.environment}-alb"
    Environment = var.environment
  }
}

resource "aws_lb_target_group" "app" {
  name        = "${var.project_name}-${var.environment}-tg"
  port        = var.container_port
  protocol    = "HTTP"
  vpc_id      = local.vpc_id
  target_type = "ip"

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200"
    path                = "/health/"
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 3
  }

  deregistration_delay = 30

  tags = {
    Name        = "${var.project_name}-${var.environment}-tg"
    Environment = var.environment
  }
}

# HTTP Listener - Forward directly or redirect based on HTTPS availability
resource "aws_lb_listener" "http" {
  count             = var.create_alb ? 1 : 0
  load_balancer_arn = aws_lb.main[0].arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = var.enable_https ? "redirect" : "forward"

    dynamic "redirect" {
      for_each = var.enable_https ? [1] : []
      content {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }

    target_group_arn = var.enable_https ? null : aws_lb_target_group.app.arn
  }
}

# HTTPS Listener - Only created when enabled
resource "aws_lb_listener" "https" {
  count = var.enable_https && var.create_alb ? 1 : 0

  load_balancer_arn = aws_lb.main[0].arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.ssl_certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}

# ==========================================
# ECS Cluster
# ==========================================

resource "aws_ecs_cluster" "main" {
  name = "${var.project_name}-${var.environment}-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-cluster"
    Environment = var.environment
  }
}

resource "aws_ecs_cluster_capacity_providers" "main" {
  cluster_name = aws_ecs_cluster.main.name

  capacity_providers = ["FARGATE", "FARGATE_SPOT"]

  default_capacity_provider_strategy {
    base              = 1
    weight            = 100
    capacity_provider = "FARGATE"
  }
}

# ==========================================
# CloudWatch Log Group
# ==========================================

resource "aws_cloudwatch_log_group" "app" {
  name              = "/ecs/${var.project_name}-${var.environment}"
  retention_in_days = 7

  tags = {
    Name        = "${var.project_name}-${var.environment}-logs"
    Environment = var.environment
  }
}

# ==========================================
# ECS Task Definition
# ==========================================

resource "aws_ecs_task_definition" "app" {
  family                   = "${var.project_name}-${var.environment}"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn
  task_role_arn            = aws_iam_role.ecs_task.arn

  volume {
    name = "static_volume"
  }

  volume {
    name = "media_volume"
  }

  volume {
    name = "logs_volume"
  }

  container_definitions = jsonencode([
    {
      name      = "web"
      image     = "${aws_ecr_repository.app.repository_url}:latest"
      essential = true

      entryPoint = ["deployment/scripts/entrypoint.sh"]
      command = [
        "bash",
        "-c",
        "python manage.py migrate --noinput && python manage.py collectstatic --noinput --clear && gunicorn core.wsgi:application --bind 0.0.0.0:${var.web_container_port} --workers $${GUNICORN_WORKERS:-4} --timeout $${GUNICORN_TIMEOUT:-30} --access-logfile - --error-logfile -"
      ]

      portMappings = [
        {
          containerPort = var.web_container_port
          protocol      = "tcp"
        }
      ]

      mountPoints = [
        { sourceVolume = "static_volume", containerPath = "/core/staticfiles", readOnly = false },
        { sourceVolume = "media_volume", containerPath = "/core/media", readOnly = false },
        { sourceVolume = "logs_volume", containerPath = "/core/logs", readOnly = false }
      ]

      secrets = [
        { name = "DJANGO_SETTINGS_MODULE", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:DJANGO_SETTINGS_MODULE::" },
        { name = "DEBUG", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:DEBUG::" },
        { name = "ALLOWED_HOSTS", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:ALLOWED_HOSTS::" },
        { name = "SECRET_KEY", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:SECRET_KEY::" },
        { name = "DATABASE_URL", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:DATABASE_URL::" },
        { name = "REDIS_URL", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:REDIS_URL::" },

        { name = "GUNICORN_WORKERS", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:GUNICORN_WORKERS::" },
        { name = "GUNICORN_BIND", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:GUNICORN_BIND::" },
        { name = "GUNICORN_LOG_LEVEL", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:GUNICORN_LOG_LEVEL::" },
        { name = "GUNICORN_TIMEOUT", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:GUNICORN_TIMEOUT::" },

        { name = "RUN_MIGRATIONS", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:RUN_MIGRATIONS::" },
        { name = "COLLECT_STATIC", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:COLLECT_STATIC::" },
        { name = "CREATE_SUPERUSER", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:CREATE_SUPERUSER::" },
        { name = "DJANGO_SUPERUSER_USERNAME", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:DJANGO_SUPERUSER_USERNAME::" },
        { name = "DJANGO_SUPERUSER_EMAIL", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:DJANGO_SUPERUSER_EMAIL::" },
        { name = "DJANGO_SUPERUSER_PASSWORD", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:DJANGO_SUPERUSER_PASSWORD::" },

        { name = "REVENUECAT_API_KEY", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:REVENUECAT_API_KEY::" },
        { name = "REVENUECAT_WEBHOOK_SECRET", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:REVENUECAT_WEBHOOK_SECRET::" },

        { name = "EMAIL_BACKEND", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:EMAIL_BACKEND::" },
        { name = "EMAIL_HOST", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:EMAIL_HOST::" },
        { name = "EMAIL_PORT", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:EMAIL_PORT::" },
        { name = "EMAIL_HOST_USER", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:EMAIL_HOST_USER::" },
        { name = "EMAIL_HOST_PASSWORD", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:EMAIL_HOST_PASSWORD::" },
        { name = "EMAIL_USE_TLS", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:EMAIL_USE_TLS::" },

        { name = "AWS_ACCESS_KEY_ID", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:AWS_ACCESS_KEY_ID::" },
        { name = "AWS_SECRET_ACCESS_KEY", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:AWS_SECRET_ACCESS_KEY::" },
        { name = "AWS_STORAGE_BUCKET_NAME", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:AWS_STORAGE_BUCKET_NAME::" },
        { name = "AWS_S3_REGION_NAME", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:AWS_S3_REGION_NAME::" },
        { name = "S3DIRECT_REGION", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:S3DIRECT_REGION::" },

        { name = "CORS_ALLOWED_ORIGINS", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:CORS_ALLOWED_ORIGINS::" },

        { name = "ONESIGNAL_APP_ID", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:ONESIGNAL_APP_ID::" },
        { name = "ONESIGNAL_API_KEY", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:ONESIGNAL_API_KEY::" },
        { name = "SYSTEM_SUPPORT_URL", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:SYSTEM_SUPPORT_URL::" },
        { name = "SYSTEM_LOGO_URL", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:SYSTEM_LOGO_URL::" },
        { name = "AWS_SECRET_NAME", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:AWS_SECRET_NAME::" },

        { name = "ENVIRONMENT", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:ENVIRONMENT::" },
        { name = "TZ", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:TZ::" }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.app.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "web"
        }
      }
    },
    {
      name      = "nginx"
      image     = "${aws_ecr_repository.nginx.repository_url}:latest"
      essential = true

      dependsOn = [{ containerName = "web", condition = "START" }]

      portMappings = [
        {
          containerPort = var.container_port
          protocol      = "tcp"
        }
      ]

      mountPoints = [
        { sourceVolume = "static_volume", containerPath = "/app/static", readOnly = false },
        { sourceVolume = "media_volume", containerPath = "/app/media", readOnly = false }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.app.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "nginx"
        }
      }
    }
  ])

  tags = {
    Name        = "${var.project_name}-${var.environment}-task"
    Environment = var.environment
  }
}

# ==========================================
# ECS Service
# ==========================================

resource "aws_ecs_service" "app" {
  name            = "${var.project_name}-${var.environment}-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  network_configuration {
    security_groups  = [aws_security_group.ecs_tasks.id]
    subnets          = local.public_subnet_ids
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.app.arn
    container_name   = "nginx"
    container_port   = var.container_port
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-service"
    Environment = var.environment
  }
}

resource "aws_ecs_task_definition" "worker" {
  family                   = "${var.project_name}-${var.environment}-worker"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.worker_cpu
  memory                   = var.worker_memory
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn
  task_role_arn            = aws_iam_role.ecs_task.arn

  volume {
    name = "logs_volume"
  }

  container_definitions = jsonencode([
    {
      name      = "worker"
      image     = "${aws_ecr_repository.app.repository_url}:latest"
      essential = true

      entryPoint = ["deployment/scripts/entrypoint.sh"]
      command    = ["python", "manage.py", "qcluster"]

      environment = [
        { name = "RUN_MIGRATIONS", value = "false" },
        { name = "COLLECT_STATIC", value = "false" }
      ]

      mountPoints = [
        { sourceVolume = "logs_volume", containerPath = "/core/logs", readOnly = false }
      ]

      secrets = [
        { name = "DJANGO_SETTINGS_MODULE", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:DJANGO_SETTINGS_MODULE::" },
        { name = "DEBUG", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:DEBUG::" },
        { name = "ALLOWED_HOSTS", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:ALLOWED_HOSTS::" },
        { name = "SECRET_KEY", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:SECRET_KEY::" },
        { name = "DATABASE_URL", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:DATABASE_URL::" },
        { name = "REDIS_URL", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:REDIS_URL::" },

        { name = "AWS_ACCESS_KEY_ID", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:AWS_ACCESS_KEY_ID::" },
        { name = "AWS_SECRET_ACCESS_KEY", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:AWS_SECRET_ACCESS_KEY::" },
        { name = "AWS_STORAGE_BUCKET_NAME", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:AWS_STORAGE_BUCKET_NAME::" },
        { name = "AWS_S3_REGION_NAME", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:AWS_S3_REGION_NAME::" },
        { name = "S3DIRECT_REGION", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:S3DIRECT_REGION::" },

        { name = "ONESIGNAL_APP_ID", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:ONESIGNAL_APP_ID::" },
        { name = "ONESIGNAL_API_KEY", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:ONESIGNAL_API_KEY::" },
        { name = "SYSTEM_SUPPORT_URL", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:SYSTEM_SUPPORT_URL::" },
        { name = "SYSTEM_LOGO_URL", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:SYSTEM_LOGO_URL::" },
        { name = "AWS_SECRET_NAME", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:AWS_SECRET_NAME::" },

        { name = "ENVIRONMENT", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:ENVIRONMENT::" },
        { name = "TZ", valueFrom = "${aws_secretsmanager_secret.app_secrets.arn}:TZ::" }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.app.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "worker"
        }
      }
    }
  ])

  tags = {
    Name        = "${var.project_name}-${var.environment}-worker-task"
    Environment = var.environment
  }
}

resource "aws_ecs_service" "worker" {
  name            = "${var.project_name}-${var.environment}-worker-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.worker.arn
  desired_count   = var.worker_desired_count
  launch_type     = "FARGATE"

  network_configuration {
    security_groups  = [aws_security_group.ecs_tasks.id]
    subnets          = local.public_subnet_ids
    assign_public_ip = true
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-worker-service"
    Environment = var.environment
  }
}

# ==========================================
# Auto Scaling
# ==========================================

resource "aws_appautoscaling_target" "ecs" {
  max_capacity       = 3
  min_capacity       = var.desired_count
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.app.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "ecs_cpu" {
  name               = "${var.project_name}-${var.environment}-cpu-autoscaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ecs.resource_id
  scalable_dimension = aws_appautoscaling_target.ecs.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs.service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value       = 70.0
    scale_in_cooldown  = 300
    scale_out_cooldown = 60
  }
}

# ==========================================
# outputs.tf
# ==========================================

output "ecr_repository_url" {
  description = "ECR repository URL (Django app + worker image)"
  value       = aws_ecr_repository.app.repository_url
}

output "ecr_repository_url_nginx" {
  description = "ECR repository URL (nginx image)"
  value       = aws_ecr_repository.nginx.repository_url
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = var.create_alb ? aws_lb.main[0].dns_name : ""
}

output "alb_url" {
  description = "ALB URL (HTTP or HTTPS based on configuration)"
  value       = var.create_alb ? (var.enable_https ? "https://${var.domain_name}" : "http://${aws_lb.main[0].dns_name}") : ""
}

output "alb_zone_id" {
  description = "ALB zone ID"
  value       = var.create_alb ? aws_lb.main[0].zone_id : ""
}

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  description = "ECS web service name"
  value       = aws_ecs_service.app.name
}

output "ecs_worker_service_name" {
  description = "ECS worker service name"
  value       = aws_ecs_service.worker.name
}

output "staging_target_group_arn" {
  description = "ARN of the staging target group for wiring into existing ALB"
  value       = aws_lb_target_group.app.arn
}

output "secrets_manager_arn" {
  description = "Secrets Manager ARN"
  value       = aws_secretsmanager_secret.app_secrets.arn
}

output "vpc_id" {
  description = "VPC ID (created or existing)"
  value       = local.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = local.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = local.private_subnet_ids
}