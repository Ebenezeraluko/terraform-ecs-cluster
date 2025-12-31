# Terraform Infrastructure Documentation

## Table of Contents
1. [Overview](#overview)
2. [Architecture](#architecture)
3. [Components](#components)
4. [Variables](#variables)
5. [Setup Guide](#setup-guide)
6. [Deployment](#deployment)
7. [Maintenance](#maintenance)
8. [Security](#security)
9. [Troubleshooting](#troubleshooting)

---

## Overview

This Terraform configuration deploys a production-ready Django application on AWS ECS (Fargate) with the following features:

- **Container Orchestration**: AWS ECS with Fargate (serverless containers)
- **Load Balancing**: Application Load Balancer (ALB) with HTTP/HTTPS support
- **Networking**: VPC with public/private subnets, NAT Gateways, and VPC Endpoints
- **Secrets Management**: AWS Secrets Manager for sensitive data
- **Container Registry**: Amazon ECR for Docker images
- **Auto Scaling**: Dynamic scaling based on CPU utilization
- **Logging**: CloudWatch Logs for centralized logging
- **State Management**: S3 backend with DynamoDB locking

---

## Architecture

### High-Level Architecture

```
Internet
    |
    v
Application Load Balancer (ALB)
    |
    v
ECS Service (Web) - Nginx + Django/Gunicorn
    |
    +-- ECS Service (Worker) - Django-Q
    |
    +-- RDS PostgreSQL (External)
    |
    +-- Redis (External)
    |
    +-- S3 Bucket (Static/Media)
```

### Network Architecture

**Public Subnets**:
- ALB (Internet-facing)
- NAT Gateways (for private subnet egress)

**Private Subnets**:
- ECS Tasks (Web & Worker containers)
- VPC Endpoints (Secrets Manager, ECR, S3, CloudWatch Logs)

**VPC Endpoints** (reduce NAT costs):
- Secrets Manager (Interface)
- ECR API (Interface)
- ECR Docker (Interface)
- CloudWatch Logs (Interface)
- S3 (Gateway)

### Container Architecture

**Web Container (Multi-container Task)**:
1. **Django/Gunicorn Container**: 
   - Runs Django application on port 8000
   - Handles application logic
   - Connected to RDS and Redis

2. **Nginx Container**:
   - Front-facing web server on port 80
   - Proxies requests to Gunicorn
   - Serves static files
   - Registered with ALB target group

**Worker Container (Separate Task)**:
- Runs Django-Q cluster for background tasks
- Processes async jobs from Redis queue
- Same codebase as web container

---

## Components

### 1. VPC and Networking

**Resources**:
- `aws_vpc.main`: Main VPC (optional, can use existing)
- `aws_internet_gateway.main`: Internet gateway for public subnets
- `aws_subnet.public`: Public subnets for ALB
- `aws_subnet.private`: Private subnets for ECS tasks
- `aws_nat_gateway.main`: NAT gateways for private subnet internet access
- `aws_route_table.*`: Route tables for public/private subnets

**VPC Endpoints**:
- `aws_vpc_endpoint.secretsmanager`: Secrets Manager access without NAT
- `aws_vpc_endpoint.ecr_api`: ECR API access
- `aws_vpc_endpoint.ecr_dkr`: ECR Docker registry access
- `aws_vpc_endpoint.logs`: CloudWatch Logs access
- `aws_vpc_endpoint.s3`: S3 access (Gateway endpoint, no charge)

**Flexibility**:
- Can create new VPC or use existing VPC
- Can create public subnets in existing VPC
- Supports existing private subnets

### 2. Security Groups

**ALB Security Group** (`aws_security_group.alb`):
- Ingress: Port 80 (HTTP) and 443 (HTTPS) from anywhere
- Egress: All traffic

**ECS Tasks Security Group** (`aws_security_group.ecs_tasks`):
- Ingress: Port 80 from ALB security group only
- Egress: All traffic (for RDS, Redis, S3, etc.)

**VPC Endpoints Security Group** (`aws_security_group.vpc_endpoints`):
- Ingress: Port 443 from VPC CIDR
- Egress: All traffic

### 3. ECR Repositories

**Repositories**:
- `aws_ecr_repository.app`: Django application image
- `aws_ecr_repository.nginx`: Nginx image

**Lifecycle Policy**:
- Automatically deletes images older than the last 10
- Keeps repository clean and reduces storage costs

### 4. Secrets Manager

**Secret Resource**: `aws_secretsmanager_secret.app_secrets`
- Stores all sensitive configuration
- Prevents destruction with `prevent_destroy = true`
- 7-day recovery window

**Stored Secrets**:
- Django settings (SECRET_KEY, DATABASE_URL, REDIS_URL, etc.)
- AWS credentials
- Email configuration
- Payment API keys (RevenueCat)
- OneSignal push notification credentials
- System URLs
- Application settings

### 5. IAM Roles

**Task Execution Role** (`aws_iam_role.ecs_task_execution`):
- Used by ECS to pull images and fetch secrets
- Permissions:
  - Pull images from ECR
  - Fetch secrets from Secrets Manager
  - Write logs to CloudWatch

**Task Role** (`aws_iam_role.ecs_task`):
- Used by application code inside containers
- Permissions:
  - S3 bucket access (read/write/delete)
  - Limited to specific bucket

### 6. Application Load Balancer

**Components**:
- `aws_lb.main`: Internet-facing ALB
- `aws_lb_target_group.app`: Target group for ECS tasks
- `aws_lb_listener.http`: HTTP listener (port 80)
- `aws_lb_listener.https`: HTTPS listener (port 443, conditional)

**Health Checks**:
- Endpoint: `/health/`
- Interval: 30 seconds
- Healthy threshold: 2
- Unhealthy threshold: 3
- Timeout: 5 seconds

**HTTPS Support**:
- Optional HTTPS listener with SSL certificate
- HTTP redirects to HTTPS when enabled
- Direct HTTP forwarding when HTTPS disabled

### 7. ECS Cluster

**Cluster** (`aws_ecs_cluster.main`):
- Serverless (Fargate) cluster
- Container Insights enabled for monitoring

**Capacity Providers**:
- FARGATE (default, on-demand)
- FARGATE_SPOT (available for cost savings)

### 8. ECS Services

**Web Service** (`aws_ecs_service.app`):
- Runs Django + Nginx containers
- Desired count: 2 (configurable)
- Launch type: Fargate
- Registered with ALB target group
- Auto-scaling enabled (min: 2, max: 3)

**Worker Service** (`aws_ecs_service.worker`):
- Runs Django-Q cluster
- Desired count: 1 (configurable)
- Launch type: Fargate
- No load balancer

### 9. ECS Task Definitions

**Web Task** (`aws_ecs_task_definition.app`):
- CPU: 2048 units (2 vCPU)
- Memory: 4096 MB (4 GB)
- Containers:
  - **web**: Django/Gunicorn on port 8000
  - **nginx**: Front-facing proxy on port 80
- Shared volumes: static_volume, media_volume, logs_volume
- All secrets loaded from Secrets Manager

**Worker Task** (`aws_ecs_task_definition.worker`):
- CPU: 256 units (0.25 vCPU)
- Memory: 512 MB
- Container: Django-Q cluster
- Migrations and collectstatic disabled
- Same secrets as web task

### 10. Auto Scaling

**Auto Scaling Target** (`aws_appautoscaling_target.ecs`):
- Min capacity: 2 (matches desired_count)
- Max capacity: 3

**Scaling Policy** (`aws_appautoscaling_policy.ecs_cpu`):
- Type: Target Tracking
- Metric: CPU Utilization
- Target: 70%
- Scale-out cooldown: 60 seconds
- Scale-in cooldown: 300 seconds

### 11. CloudWatch Logs

**Log Group** (`aws_cloudwatch_log_group.app`):
- Name: `/ecs/memory-driver-backend-prod`
- Retention: 7 days
- Streams:
  - `web`: Django/Gunicorn logs
  - `nginx`: Nginx access/error logs
  - `worker`: Django-Q worker logs

### 12. State Management

**Backend Configuration**:
- **S3 Bucket**: `driver-tf-state-bucket`
- **Key**: `prod/ecs-alb/terraform.tfstate`
- **Region**: `us-west-2`
- **Encryption**: Enabled
- **DynamoDB Table**: `terraform-locks` (for state locking)

---

## Variables

### Infrastructure Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `project_name` | string | `memory-driver-backend` | Project name for resource naming |
| `environment` | string | `prod` | Environment (dev, staging, prod) |
| `aws_region` | string | `us-west-2` | AWS region |
| `vpc_id` | string | `""` | Existing VPC ID (empty to create new) |
| `create_vpc` | bool | `false` | Create new VPC |
| `create_public_subnets` | bool | `false` | Create public subnets in existing VPC |
| `vpc_cidr` | string | `10.0.0.0/16` | CIDR block for new VPC |
| `availability_zones` | list(string) | `["us-west-2a", "us-west-2b"]` | Availability zones |
| `public_subnet_ids` | list(string) | `[]` | Existing public subnet IDs |
| `private_subnet_ids` | list(string) | `[]` | Existing private subnet IDs |

### Container Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `container_port` | number | `80` | Public-facing port (nginx) |
| `web_container_port` | number | `8000` | Internal Django port |
| `desired_count` | number | `2` | Desired number of web tasks |
| `cpu` | string | `"2048"` | Task CPU units (2 vCPU) |
| `memory` | string | `"4096"` | Task memory (MB, 4 GB) |
| `worker_cpu` | string | `"2048"` | Worker task CPU units (2 vCPU) |
| `worker_memory` | string | `"4096"` | Worker task memory (MB, 4 GB) |
| `worker_desired_count` | number | `1` | Desired number of worker tasks |
| `worker_cpu` | string | `"256"` | Worker task CPU units |
| `worker_memory` | string | `"512"` | Worker task memory (MB) |

### Application Variables (Sensitive)

| Variable | Type | Sensitive | Description |
|----------|------|-----------|-------------|
| `allowed_hosts` | string | No | Django ALLOWED_HOSTS |
| `secret_key` | string | Yes | Django SECRET_KEY |
| `database_url` | string | Yes | PostgreSQL connection URL |
| `redis_url` | string | Yes | Redis connection URL |
| `debug` | string | No | Django DEBUG mode |
| `django_settings_module` | string | No | Django settings module |

### AWS Variables

| Variable | Type | Sensitive | Description |
|----------|------|-----------|-------------|
| `aws_access_key_id` | string | Yes | AWS access key for S3 |
| `aws_secret_access_key` | string | Yes | AWS secret key for S3 |
| `aws_storage_bucket_name` | string | No | S3 bucket name |
| `aws_s3_region_name` | string | No | S3 region |
| `s3direct_region` | string | No | S3 Direct region |
| `aws_secret_name` | string | No | AWS Secret Manager name |

### Gunicorn Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `gunicorn_workers` | number | `4` | Number of Gunicorn workers |
| `gunicorn_timeout` | number | `30` | Gunicorn timeout (seconds) |
| `gunicorn_log_level` | string | `info` | Gunicorn log level |

### Startup Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `run_migrations` | string | `"true"` | Run Django migrations on startup |
| `collect_static` | string | `"true"` | Run collectstatic on startup |
| `create_superuser` | string | `"false"` | Create Django superuser on startup |
| `django_superuser_username` | string | `"admin"` | Superuser username |
| `django_superuser_email` | string | `"admin@example.com"` | Superuser email |
| `django_superuser_password` | string | `""` | Superuser password |

### Payment/API Variables

| Variable | Type | Sensitive | Description |
|----------|------|-----------|-------------|
| `revenuecat_api_key` | string | Yes | RevenueCat API key |
| `revenuecat_webhook_secret` | string | Yes | RevenueCat webhook secret |

### Email Variables

| Variable | Type | Sensitive | Description |
|----------|------|-----------|-------------|
| `email_backend` | string | No | Django email backend |
| `email_host` | string | No | SMTP host |
| `email_port` | number | No | SMTP port |
| `email_host_user` | string | No | SMTP username |
| `email_host_password` | string | Yes | SMTP password |
| `email_use_tls` | string | No | Use TLS for SMTP |

### OneSignal Variables

| Variable | Type | Sensitive | Description |
|----------|------|-----------|-------------|
| `onesignal_app_id` | string | Yes | OneSignal App ID |
| `onesignal_api_key` | string | Yes | OneSignal API Key |

### System Variables

| Variable | Type | Description |
|----------|------|-------------|
| `system_support_url` | string | System support URL |
| `system_logo_url` | string | System logo URL |
| `cors_allowed_origins` | string | CORS allowed origins |
| `tz` | string | Container timezone |

### SSL/HTTPS Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `enable_https` | bool | `false` | Enable HTTPS listener |
| `ssl_certificate_arn` | string | `""` | ACM certificate ARN |
| `domain_name` | string | `""` | Primary domain name |

---

## Setup Guide

### Prerequisites

1. **AWS Account** with appropriate permissions
2. **Terraform** >= 1.0 installed
3. **AWS CLI** configured with credentials
4. **S3 Bucket** for Terraform state (`driver-tf-state-bucket`)
5. **DynamoDB Table** for state locking (`terraform-locks`)
6. **PostgreSQL Database** (RDS or external)
7. **Redis Instance** (ElastiCache or external)
8. **S3 Bucket** for static/media files
9. **Docker Images** pushed to ECR repositories

### Step 1: Create State Backend

```bash
# Create S3 bucket for Terraform state
aws s3api create-bucket \
  --bucket driver-tf-state-bucket \
  --region us-west-2 \
  --create-bucket-configuration LocationConstraint=us-west-2

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket driver-tf-state-bucket \
  --versioning-configuration Status=Enabled

# Enable encryption
aws s3api put-bucket-encryption \
  --bucket driver-tf-state-bucket \
  --server-side-encryption-configuration '{
    "Rules": [{
      "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "AES256"
      }
    }]
  }'

# Create DynamoDB table for locking
aws dynamodb create-table \
  --table-name terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-west-2
```

### Step 2: Configure Variables

1. Copy the example and edit `terraform.tfvars`:

```bash
# Already exists, just edit the values
vim terraform.tfvars
```

2. Fill in required values:
   - Database connection string
   - Redis connection string
   - Django secret key
   - AWS credentials
   - S3 bucket names
   - OneSignal credentials
   - Other API keys

### Step 3: Initialize Terraform

```bash
terraform init
```

This will:
- Download AWS provider
- Configure S3 backend
- Initialize state

### Step 4: Create ECR Repositories and Push Images

```bash
# Get ECR login credentials
aws ecr get-login-password --region us-west-2 | \
  docker login --username AWS --password-stdin <aws-account-id>.dkr.ecr.us-west-2.amazonaws.com

# Build and push Django app image
docker build -t memory-driver-backend-prod:latest .
docker tag memory-driver-backend-prod:latest \
  <aws-account-id>.dkr.ecr.us-west-2.amazonaws.com/memory-driver-backend-prod:latest
docker push <aws-account-id>.dkr.ecr.us-west-2.amazonaws.com/memory-driver-backend-prod:latest

# Build and push Nginx image
docker build -t memory-driver-backend-prod-nginx:latest -f Dockerfile.nginx .
docker tag memory-driver-backend-prod-nginx:latest \
  <aws-account-id>.dkr.ecr.us-west-2.amazonaws.com/memory-driver-backend-prod-nginx:latest
docker push <aws-account-id>.dkr.ecr.us-west-2.amazonaws.com/memory-driver-backend-prod-nginx:latest
```

### Step 5: Plan Infrastructure

```bash
terraform plan -out=tfplan
```

Review the plan carefully to ensure all resources are correct.

### Step 6: Apply Infrastructure

```bash
terraform apply tfplan
```

This will create all AWS resources. The process takes 5-10 minutes.

### Step 7: Verify Deployment

```bash
# Get ALB DNS name
terraform output alb_dns_name

# Test health endpoint
curl http://<alb-dns-name>/health/

# Check ECS services
aws ecs describe-services \
  --cluster memory-driver-backend-prod-cluster \
  --services memory-driver-backend-prod-service \
  --region us-west-2
```

---

## Deployment

### Initial Deployment

Follow the setup guide above for the first deployment.

### Application Updates

When you update your application code:

1. **Build and push new images**:
```bash
# Update version tag
docker build -t memory-driver-backend-prod:v1.0.1 .
docker tag memory-driver-backend-prod:v1.0.1 \
  <ecr-url>:latest
docker push <ecr-url>:latest
```

2. **Force new deployment**:
```bash
aws ecs update-service \
  --cluster memory-driver-backend-prod-cluster \
  --service memory-driver-backend-prod-service \
  --force-new-deployment \
  --region us-west-2

# Also update worker service
aws ecs update-service \
  --cluster memory-driver-backend-prod-cluster \
  --service memory-driver-backend-prod-worker-service \
  --force-new-deployment \
  --region us-west-2
```

### Infrastructure Updates

When you modify Terraform configuration:

1. **Update variables** in `terraform.tfvars` or `main.tf`
2. **Plan changes**:
```bash
terraform plan -out=tfplan
```
3. **Review plan** carefully
4. **Apply changes**:
```bash
terraform apply tfplan
```

### Secrets Updates

To update secrets without redeploying infrastructure:

1. **Update in Secrets Manager**:
```bash
aws secretsmanager put-secret-value \
  --secret-id memory-driver-backend-prod-secrets \
  --secret-string '{"KEY":"new-value"}' \
  --region us-west-2
```

2. **Force service restart** to pick up new secrets:
```bash
aws ecs update-service \
  --cluster memory-driver-backend-prod-cluster \
  --service memory-driver-backend-prod-service \
  --force-new-deployment \
  --region us-west-2
```

---

## Maintenance

### Monitoring

**CloudWatch Dashboards**:
- Container Insights automatically enabled
- View CPU, memory, network metrics
- Monitor task health

**Logs**:
```bash
# View web logs
aws logs tail /ecs/memory-driver-backend-prod \
  --follow --filter-pattern "web"

# View worker logs
aws logs tail /ecs/memory-driver-backend-prod \
  --follow --filter-pattern "worker"

# View nginx logs
aws logs tail /ecs/memory-driver-backend-prod \
  --follow --filter-pattern "nginx"
```

**Service Status**:
```bash
# Check service health
aws ecs describe-services \
  --cluster memory-driver-backend-prod-cluster \
  --services memory-driver-backend-prod-service \
  --region us-west-2

# List running tasks
aws ecs list-tasks \
  --cluster memory-driver-backend-prod-cluster \
  --service-name memory-driver-backend-prod-service \
  --region us-west-2
```

### Scaling

**Manual Scaling**:
```bash
# Scale web service
aws ecs update-service \
  --cluster memory-driver-backend-prod-cluster \
  --service memory-driver-backend-prod-service \
  --desired-count 3 \
  --region us-west-2

# Scale worker service
aws ecs update-service \
  --cluster memory-driver-backend-prod-cluster \
  --service memory-driver-backend-prod-worker-service \
  --desired-count 2 \
  --region us-west-2
```

**Update Auto Scaling**:
Edit `main.tf` and update:
```hcl
resource "aws_appautoscaling_target" "ecs" {
  max_capacity = 5  # Increase max
  min_capacity = 2  # Increase min
  # ...
}
```

Then apply:
```bash
terraform apply
```

### Cost Optimization

**VPC Endpoints**: Already configured to reduce NAT Gateway costs

**Fargate Spot**: Switch to spot instances for non-critical workloads:
```hcl
resource "aws_ecs_cluster_capacity_providers" "main" {
  # ...
  default_capacity_provider_strategy {
    capacity_provider = "FARGATE_SPOT"
    weight            = 100
    base              = 0
  }
}
```

**Right-sizing**: Monitor CPU/memory usage and adjust:
- Reduce CPU/memory if consistently under 50%
- Increase if consistently over 80%

**Log Retention**: Reduce retention period if not needed:
```hcl
resource "aws_cloudwatch_log_group" "app" {
  retention_in_days = 3  # Reduce from 7
}
```

### Backup and Recovery

**Database Backups**: Configure automated backups in RDS

**Secrets Backup**: Secrets Manager has automatic recovery (7 days)

**State Backup**: S3 versioning enabled for state file

**Disaster Recovery**:
1. State file in S3 (versioned and encrypted)
2. Infrastructure as Code (can recreate anytime)
3. Database and Redis need separate backup strategy

---

## Security

### Security Best Practices

**Implemented**:
- ✅ Secrets stored in Secrets Manager (encrypted at rest)
- ✅ TLS in transit (HTTPS support)
- ✅ IAM roles with least privilege
- ✅ Security groups with minimal access
- ✅ Private subnets for ECS tasks
- ✅ VPC endpoints to avoid public internet
- ✅ ECR image scanning enabled
- ✅ Container Insights for monitoring
- ✅ State file encrypted in S3

**Recommended Improvements**:
- [ ] Enable AWS WAF on ALB
- [ ] Implement AWS GuardDuty
- [ ] Use AWS Certificate Manager for SSL
- [ ] Implement CloudTrail for audit logs
- [ ] Enable VPC Flow Logs
- [ ] Implement AWS Config for compliance
- [ ] Use AWS KMS for Secrets Manager encryption
- [ ] Implement AWS Systems Manager Session Manager

### Secrets Management

**Never commit secrets to Git**:
- `terraform.tfvars` should be in `.gitignore`
- Use environment variables or AWS Secrets Manager

**Rotate secrets regularly**:
```bash
# Generate new Django secret key
python -c 'from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())'

# Update in Secrets Manager
aws secretsmanager put-secret-value \
  --secret-id memory-driver-backend-prod-secrets \
  --secret-string '{"SECRET_KEY":"new-key"}' \
  --region us-west-2

# Restart services
aws ecs update-service --force-new-deployment ...
```

### Network Security

**Security Group Rules**:
- ALB: Only ports 80/443 from internet
- ECS: Only port 80 from ALB
- VPC Endpoints: Only port 443 from VPC

**Private Subnets**:
- ECS tasks have no direct internet access
- All internet traffic goes through NAT Gateway
- VPC endpoints for AWS service access

### Compliance

**Data Encryption**:
- At rest: Secrets Manager, S3, EBS
- In transit: HTTPS, TLS

**Access Control**:
- IAM roles for service access
- Security groups for network access
- Secrets Manager for credential access

---

## Troubleshooting

### ECS Tasks Not Starting

**Symptoms**: Tasks fail to start or immediately stop

**Causes & Solutions**:

1. **Cannot pull ECR image**:
```bash
# Check ECR permissions
aws ecr get-login-password --region us-west-2

# Verify image exists
aws ecr describe-images \
  --repository-name memory-driver-backend-prod \
  --region us-west-2
```

2. **Cannot fetch secrets**:
```bash
# Verify secret exists
aws secretsmanager describe-secret \
  --secret-id memory-driver-backend-prod-secrets \
  --region us-west-2

# Check IAM permissions
aws iam get-role-policy \
  --role-name memory-driver-backend-prod-ecs-task-execution-role \
  --policy-name memory-driver-backend-prod-ecs-secrets-policy
```

3. **Application error**:
```bash
# Check CloudWatch logs
aws logs tail /ecs/memory-driver-backend-prod --follow
```

### Health Check Failures

**Symptoms**: Tasks start but are marked unhealthy

**Causes & Solutions**:

1. **Django not responding on /health/**:
```bash
# Exec into task
aws ecs execute-command \
  --cluster memory-driver-backend-prod-cluster \
  --task <task-id> \
  --container web \
  --interactive \
  --command "/bin/bash"

# Test endpoint
curl http://localhost:8000/health/
```

2. **Nginx not proxying correctly**:
```bash
# Check nginx logs
aws logs filter-pattern "nginx" \
  --log-group-name /ecs/memory-driver-backend-prod
```

3. **Database connection issues**:
```bash
# Test database connection
python manage.py dbshell
```

### ALB Returns 503

**Symptoms**: ALB returns 503 Service Unavailable

**Causes & Solutions**:

1. **No healthy targets**:
```bash
# Check target group health
aws elbv2 describe-target-health \
  --target-group-arn <target-group-arn>
```

2. **Security group blocking**:
```bash
# Verify security group rules
aws ec2 describe-security-groups \
  --group-ids <sg-id>
```

### High Costs

**Symptoms**: AWS bill higher than expected

**Investigation**:

1. **NAT Gateway costs**: Check VPC endpoints are working
2. **Fargate costs**: Check if tasks are right-sized
3. **Data transfer**: Check if unnecessary internet egress
4. **CloudWatch Logs**: Check log volume and retention

**Solutions**:
- Use VPC endpoints (already configured)
- Right-size CPU/memory
- Use FARGATE_SPOT for non-critical workloads
- Reduce log retention period

### Terraform State Lock

**Symptoms**: Terraform fails with "state locked" error

**Solution**:
```bash
# Force unlock (use with caution)
terraform force-unlock <lock-id>

# Or delete lock from DynamoDB
aws dynamodb delete-item \
  --table-name terraform-locks \
  --key '{"LockID":{"S":"driver-tf-state-bucket/prod/ecs-alb/terraform.tfstate"}}'
```

### Secrets Not Updating

**Symptoms**: Updated secrets not reflected in containers

**Solution**:
```bash
# Force service restart
aws ecs update-service \
  --cluster memory-driver-backend-prod-cluster \
  --service memory-driver-backend-prod-service \
  --force-new-deployment \
  --region us-west-2
```

---

## Outputs

After applying Terraform, these outputs are available:

```bash
terraform output
```

| Output | Description |
|--------|-------------|
| `ecr_repository_url` | Django app ECR repository URL |
| `ecr_repository_url_nginx` | Nginx ECR repository URL |
| `alb_dns_name` | ALB DNS name (use to access app) |
| `alb_url` | Full ALB URL (HTTP or HTTPS) |
| `alb_zone_id` | ALB Route53 zone ID (for DNS) |
| `ecs_cluster_name` | ECS cluster name |
| `ecs_service_name` | Web service name |
| `ecs_worker_service_name` | Worker service name |
| `secrets_manager_arn` | Secrets Manager ARN |
| `vpc_id` | VPC ID |
| `public_subnet_ids` | Public subnet IDs |
| `private_subnet_ids` | Private subnet IDs |

---

## Additional Resources

### AWS Documentation
- [ECS on Fargate](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/AWS_Fargate.html)
- [Application Load Balancer](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/)
- [Secrets Manager](https://docs.aws.amazon.com/secretsmanager/)
- [VPC Endpoints](https://docs.aws.amazon.com/vpc/latest/privatelink/vpc-endpoints.html)

### Terraform Documentation
- [AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [ECS Resources](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_service)

### Best Practices
- [ECS Best Practices](https://docs.aws.amazon.com/AmazonECS/latest/bestpracticesguide/)
- [Terraform Best Practices](https://www.terraform-best-practices.com/)

---

## License

This Terraform configuration is proprietary to the Memory Driver Backend project.

## Support

For issues or questions, contact the DevOps team or open an issue in the project repository.
