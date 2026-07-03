resource "aws_cloudwatch_log_group" "default" {
  name         = "flowlog-${var.workload}"
  skip_destroy = false
}
