# ==========================================
# CloudWatch Log Group
# ==========================================

resource "aws_cloudwatch_log_group" "ecs" {
  name = "/ecs/${var.name_prefix}"

  retention_in_days = var.log_retention_days

  tags = {
    Name = "${var.name_prefix}-logs"
  }
}