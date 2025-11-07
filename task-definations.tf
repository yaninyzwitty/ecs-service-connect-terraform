# gRPC Service Task Definition

resource "aws_ecs_task_definition" "grpc_service" {
  family                   = "grpc-service"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecs_execution_role.arn
  task_role_arn            = aws_iam_role.ecs_task_role.arn

  container_definitions = jsonencode([
    {
      name      = "grpc-server"
      image     = "${aws_ecr_repository.grpc_service.repository_url}:latest"
      cpu       = 256
      memory    = 512
      essential = true
      portMappings = [
        {
          name          = "grpc-port"
          containerPort = 50051
          protocol      = "tcp"
          appProtocol   = "grpc" # Important for gRPC
        }
      ]
      #   logConfiguration = {
      #     logDriver = "awslogs"
      #     options = {
      #       "awslogs-group"         = aws_cloudwatch_log_group.grpc_service.name
      #       "awslogs-region"        = data.aws_region.current.name
      #       "awslogs-stream-prefix" = "grpc"
      #     }
      #   }
    }
  ])

}


# REST API Task Definition
resource "aws_ecs_task_definition" "rest_api" {
  family                   = "rest-api"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecs_execution_role.arn
  task_role_arn            = aws_iam_role.ecs_task_role.arn

  container_definitions = jsonencode([
    {
      name      = "rest-api"
      image     = "${aws_ecr_repository.rest_api.repository_url}:latest"
      cpu       = 256
      memory    = 512
      essential = true
      portMappings = [
        {
          name          = "http-port"
          containerPort = 8080
          protocol      = "tcp"
          appProtocol   = "http"
        }
      ]
      environment = [
        {
          name  = "GRPC_SERVER_ADDRESS"
          value = "grpc-service:50051" # Service Connect DNS name
        }
      ]
      #   logConfiguration = {
      #     logDriver = "awslogs"
      #     options = {
      #       "awslogs-group"         = aws_cloudwatch_log_group.rest_api.name
      #       "awslogs-region"        = data.aws_region.current.name
      #       "awslogs-stream-prefix" = "rest"
      #     }
      #   }
    }
  ])
}
