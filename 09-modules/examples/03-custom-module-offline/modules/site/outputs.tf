output "page_files" {
  description = "Paths of all generated pages"
  value       = sort([for f in local_file.page : f.filename])
}

output "page_count" {
  description = "Number of pages"
  value       = length(local_file.page)
}
