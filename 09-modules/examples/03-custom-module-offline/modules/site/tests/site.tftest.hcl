# Run from modules/site:  terraform init && terraform test
variables {
  name       = "demo"
  pages      = 3
  output_dir = "./test-out"
}

run "creates_requested_pages" {
  command = plan

  assert {
    condition     = length(local_file.page) == 3
    error_message = "Expected 3 pages."
  }
}

run "rejects_too_many_pages" {
  command = plan
  variables {
    pages = 99
  }
  expect_failures = [var.pages]
}
