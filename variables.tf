variable "name_prefix" {
  description = "Prefix for all resource names"
  type        = string
  default     = "demo"

  validation {
    condition     = length(var.name_prefix) <= 16 && can(regex("^[a-z]([a-z0-9]|-[a-z0-9])+$", var.name_prefix))
    error_message = "Use 2-16 lowercase letters, digits or hyphens, starting with a letter. No hyphen at the end and no two hyphens in a row."
  }
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-central-1"
}

# Grouped so the StackGuardian form can show them in one "Advanced Settings" section.
variable "advanced_settings" {
  description = "Settings most deployments keep at their defaults"
  type = object({
    vpc_cidr              = optional(string, "10.0.0.0/16")  # CIDR block of the VPC
    engine_version        = optional(string, "17")           # PostgreSQL major version
    instance_class        = optional(string, "db.t4g.micro") # RDS instance class
    allocated_storage     = optional(number, 20)             # Storage in GiB, autoscaling up to twice the size
    database_name         = optional(string, "app")          # Name of the initial database. Set at creation only, a change replaces the database.
    master_username       = optional(string, "dbadmin")      # Master user name. Set at creation only, a change replaces the database. The password is generated and stored in Secrets Manager.
    multi_az              = optional(bool, false)            # Run a standby in a second AZ
    backup_retention_days = optional(number, 7)              # Days to keep automated backups
    deletion_protection   = optional(bool, false)            # Protect the instance from deletion. Off by default so the demo can be destroyed.
    skip_final_snapshot   = optional(bool, true)             # Skip the final snapshot on destroy
    log_retention_days    = optional(number, 90)             # Retention of database and flow logs in CloudWatch
    tags                  = optional(map(string), {})        # Additional tags for all resources
  })
  default  = {}
  nullable = false

  validation {
    condition     = can(cidrnetmask(var.advanced_settings.vpc_cidr))
    error_message = "Must be a valid IPv4 CIDR block."
  }

  # The two subnets are 8 bits smaller than the VPC, and AWS subnets must be at least /28.
  validation {
    condition     = try(tonumber(split("/", var.advanced_settings.vpc_cidr)[1]) >= 16 && tonumber(split("/", var.advanced_settings.vpc_cidr)[1]) <= 20, false)
    error_message = "Use a VPC CIDR with a prefix length between /16 and /20, so that the subnets are at least /28."
  }

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9_]{0,62}$", var.advanced_settings.database_name))
    error_message = "The database name must start with a letter and contain only letters, digits and underscores (up to 63 characters)."
  }

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9_]{0,62}$", var.advanced_settings.master_username))
    error_message = "The master username must start with a letter and contain only letters, digits and underscores (up to 63 characters)."
  }

  validation {
    condition     = var.advanced_settings.backup_retention_days >= 1 && var.advanced_settings.backup_retention_days <= 35
    error_message = "Automated backups must be kept between 1 and 35 days."
  }

  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.advanced_settings.log_retention_days)
    error_message = "CloudWatch Logs accepts only fixed retention values, for example 30, 90 or 365."
  }
}
