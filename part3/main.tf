/* ---------------------- *
 * Security Configuration *
 * ---------------------- */

// create the activity's task execution role
resource "aws_iam_role" "prj_03_task_execution_role" {
  name = "prj_03_task_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        },
        Action = "sts:AssumeRole"
      }
    ]
  })
}

// attach the task execution policy to the role
resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_policy" {
  role       = aws_iam_role.prj_03_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

// attach the CloudWatch Logs policy to the task execution role
resource "aws_iam_role_policy_attachment" "task_execution_cloudwatch_policy" {
  role       = aws_iam_role.prj_03_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
}

resource "aws_iam_role" "prj_03_task_role" {
  name = "prj_03_task_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        },
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "prj_03_rds_access_policy" {
  name        = "prj_03_rds_access_policy"
  description = "Allow ECS tasks to access RDS"
  
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect   = "Allow",
        Action   = [
          "rds-db:connect"
        ],
        Resource = var.postgres_arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "prj_03_task_role_policy_attachment" {
  role       = aws_iam_role.prj_03_task_role.name
  policy_arn = aws_iam_policy.prj_03_rds_access_policy.arn
}

data "aws_security_group" "prj_03_sg" {
  name = "prj_03_sg"  // <-- Change this to prj_03_sg
  vpc_id = var.vpc_id
}

/* ---------------------- *
 * Services Configuration *
 * ---------------------- */

resource "aws_ecs_task_definition" "task_definition" {
  family                   = "prj-03-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.prj_03_task_execution_role.arn
  task_role_arn            = aws_iam_role.prj_03_task_role.arn

  container_definitions = jsonencode([
    {
      name      = "prj-03-container"
      image     = var.docker_image_uri
      essential = true
      
      portMappings = [
        {
          containerPort = 5000
          hostPort      = 5000
        }
      ]
      
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/prj-03-task"
          "awslogs-region"        = "us-west-1"
          "awslogs-stream-prefix" = "prj-03"
          "awslogs-create-group"  = "true"
        }
      }
      
      environment = [
        {
          name  = "DB_HOST"
          value = var.db_host
        },
        {
          name  = "DB_PORT"
          value = var.db_port
        },
        {
          name  = "DB_USER"
          value = var.db_username
        },
        {
          name  = "DB_PASSWORD"
          value = var.db_password
        },
        {
          name  = "DB_NAME"
          value = var.db_name
        }
      ]
    }
  ])
}

resource "aws_ecs_cluster" "cluster" {
  name = "prj-03-cluster"
}

resource "aws_ecs_service" "service" {
  name            = "prj-03-service"
  cluster         = aws_ecs_cluster.cluster.id
  task_definition = aws_ecs_task_definition.task_definition.arn
  launch_type     = "FARGATE"
  desired_count   = 1

  network_configuration {
    subnets          = [var.subnet_id]
    security_groups  = [data.aws_security_group.prj_03_sg.id]
    assign_public_ip = true
  }
}

resource "aws_cloudwatch_log_group" "prj_03_logs" {
  name = "/ecs/prj-03-task"
  retention_in_days = 7
}