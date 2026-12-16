# ==========================================
# ECS Fargate Service
# ==========================================

resource "aws_ecs_service" "app" {
  name = "${var.name_prefix}-service"

  cluster = aws_ecs_cluster.main.id

  task_definition = aws_ecs_task_definition.app.arn

  desired_count = var.desired_count

  launch_type = "FARGATE"

  platform_version = "LATEST"

  health_check_grace_period_seconds = 60

  deployment_minimum_healthy_percent = 100
  deployment_maximum_percent         = 200

  wait_for_steady_state = true


  # Network Configuration

  network_configuration {
    subnets = var.private_subnet_ids

    security_groups = [
      var.ecs_security_group_id
    ]

    assign_public_ip = false
  }


  # Load Balancer Configuration

  load_balancer {
    target_group_arn = aws_lb_target_group.app.arn

    container_name = "${var.name_prefix}-container"

    container_port = var.container_port
  }


  # Automatic Deployment Rollback

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }


  # Resource Dependencies

  depends_on = [
    aws_lb_listener.http
  ]


  tags = {
    Name = "${var.name_prefix}-service"
  }
}