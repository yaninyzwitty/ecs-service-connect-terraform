variable "region" {
  type        = string
  description = "AWS region to provision infrastructure."
  default     = "us-east-1"
}

# variable "bucket" {
#   type        = string
#   description = "S3 bucket for terraform state."
# }

variable "github_repos" {
  type        = list(string)
  description = "GitHub repositories."
  default     = ["yaninyzwitty/repo1", "yaninyzwitty/repo2"]
}
