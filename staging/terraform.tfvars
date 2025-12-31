# Infrastructure - Use existing VPC with only private subnets
project_name = "memory-driver-backend"
environment  = "staging"
aws_region   = "us-west-2"

# Existing VPC and private subnets (shared with prod)
create_vpc         = false
vpc_id             = "vpc-0a5b933197f0e81e7"
private_subnet_ids = ["subnet-08d059db6f1c5d5a8", "subnet-0b057bb6a16a3ec4d", "subnet-0f6929f71f9b82447", "subnet-00e1c87ceeb6f3f53"]

# Create public subnets in existing VPC
create_public_subnets = true
public_subnet_ids     = []                           # Leave empty since you don't have public subnets
availability_zones    = ["us-west-2a", "us-west-2b"] # Match your private subnet AZs

# HTTPS - Leave disabled initially for staging
enable_https        = false
create_alb          = false
create_vpc_endpoints = false

domain_name         = ""
ssl_certificate_arn = ""

# Application secrets
allowed_hosts           = 
aws_access_key_id       = ""
aws_secret_access_key   = ""
aws_storage_bucket_name = "memory-driver-bucket"
aws_s3_region_name      = "us-west-2"
database_url            = ""
redis_url               = ""
secret_key              = ""
debug                   = 1
s3direct_region         = "us-west-2"

// # HTTPS (ALB terminates TLS)
// enable_https        = true
// domain_name         = "api.yourdomain.com"
// ssl_certificate_arn = "arn:aws:acm:us-west-2:123456789012:certificate/xxxxxx"

# Ports (defaults are fine, only override if you changed them)
container_port     = 
web_container_port = 

# Django / Gunicorn
django_settings_module = "core.settings.production"
gunicorn_workers       = 4
gunicorn_timeout       = 30
gunicorn_log_level     = "info"

# Startup toggles
run_migrations  = "true"
collect_static  = "true"
create_superuser = "false"
django_superuser_username = "admin"
django_superuser_email    = "admin@example.com"
django_superuser_password = ""  # optional

# CORS / TZ
cors_allowed_origins = "http://localhost:3000"
tz                  = "UTC"

# Worker scaling
worker_desired_count = 1
worker_cpu           = "2048"
worker_memory        = "4096"

# OneSignal
onesignal_app_id  = ""  # Add your OneSignal App ID
onesignal_api_key = ""  # Add your OneSignal API Key

# System URLs
system_support_url = ""  # Add your system support URL
system_logo_url    = ""  # Add your system logo URL

# AWS Secret Name
aws_secret_name = ""  # Add your AWS secret name if needed

// # Optional secrets (can be empty)
// revenuecat_api_key        = ""
// revenuecat_webhook_secret = ""
// email_backend             = "django.core.mail.backends.console.EmailBackend"
// email_host                = ""
// email_port                = 587
// email_host_user           = ""
// email_host_password       = ""
// email_use_tls             = "True"
