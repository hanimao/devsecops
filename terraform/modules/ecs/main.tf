resource "aws_ecs_cluster" "main" {
  name = "${var.project}-cluster"

    setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

resource "aws_cloudwatch_log_group" "app" {
  name              = "/ecs/${var.project}-app"
  retention_in_days = 30
}


resource "aws_ecs_task_definition" "app" {
  family                   = "${var.project}-app"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.task_cpu
  memory                   = var.task_memory
  execution_role_arn       = var.execution_role_arn
  task_role_arn            = var.task_role_arn

  container_definitions = jsonencode([{
    name      = "app"
    image     = "${var.repository_url}:${var.image_tag}"
    essential = true

    portMappings = [{
      containerPort = var.container_port
    }]

   #  Lets the non-root user bind port 80
    systemControls = [{
      namespace = "net.ipv4.ip_unprivileged_port_start"
      value     = "0"
    }]

    secrets = [
      { name = "SECRET_KEY", valueFrom = "${var.secret_arn}:SECRET_KEY::" },
      { name = "DEMO_PASSWORD", valueFrom = "${var.secret_arn}:DEMO_PASSWORD::" }
    ]

    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.app.name
        awslogs-region        = "eu-west-2"
        awslogs-stream-prefix = "app"
      }
    }
  }])
}

resource "aws_ecs_service" "app" {
  name            = "${var.project}-app"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = "1"
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [var.ecs_sg_id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = "app"
    container_port   = var.container_port
  }
}

