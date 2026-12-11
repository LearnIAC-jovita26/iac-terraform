variable "kortnavn" {
  type        = string
  description = "Student short name, used in all resource names"
}

variable "project" {
  type        = string
  description = "Project and environment part of the names, for example bryg-dev"
}

variable "location" {
  type        = string
  description = "Azure region (one of the four allowed regions)"
}

variable "miljo" {
  type        = string
  description = "Environment name (dev or prod), used in the remote state key"
}
