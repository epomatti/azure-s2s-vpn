resource "aws_flow_log" "main" {
  iam_role_arn    = var.iam_role_arn
  log_destination = var.log_group_arn
  traffic_type    = "ALL"
  vpc_id          = var.vpc_id

  tags = {
    Name = "flowlog-${var.workload}"
  }
}
