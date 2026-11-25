variable "name" {
  description = "Site name"
  type        = string
}

variable "pages" {
  description = "How many pages to generate (1-20)"
  type        = number
  default     = 1

  validation {
    condition     = var.pages >= 1 && var.pages <= 20
    error_message = "pages must be between 1 and 20."
  }
}

variable "output_dir" {
  description = "Where to write the files"
  type        = string
}
