# Service connect namespace

resource "aws_service_discovery_http_namespace" "service_connect" {
  name        = "ecommerce-service-namespace" // ie if it represents ecommerce services
  description = "Service Connect Namespace for ecommerce services"

}


# ECS cluster with service connect enabled
resource "aws_ecs_cluster" "main" {
  name = "ecommerce-ecs-cluster"

  service_connect_defaults {
    namespace = aws_service_discovery_http_namespace.service_connect.arn
  }


}




# gRPC ECS Service with Service Connect
resource "aws_ecs_service" "grpc_service" {
  name            = "grpc-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.grpc_service.arn
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = [for subnet in aws_subnet.private : subnet.id]
    assign_public_ip = false
    security_groups  = [aws_security_group.service["grpc_service"].id]
  }

  service_connect_configuration {
    enabled   = true
    namespace = aws_service_discovery_http_namespace.service_connect.arn

    service {
      port_name      = "grpc-port"
      discovery_name = "grpc-service" # This is the DNS name used by clients

      client_alias {
        port     = 50051
        dns_name = "grpc-service" # REST API will use this name
      }

    }


  }

}


# REST API ECS Service with Service Connect (Client Only)
resource "aws_ecs_service" "rest_api_service" {
  name            = "rest-api-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.rest_api.arn
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = [for subnet in aws_subnet.private : subnet.id]
    assign_public_ip = false
    security_groups  = [aws_security_group.service["rest_api"].id]
  }

  #   TODO - configure ALB / NLB 
  # load_balancer {

  # }

  service_connect_configuration {
    enabled   = true
    namespace = aws_service_discovery_http_namespace.service_connect.arn

    # Client-only configuration - can discover other services
    service {
      port_name      = "http-port"
      discovery_name = "rest-api"

      client_alias {
        port     = 8080
        dns_name = "rest-api"
      }
    }

    # TODO- add depends on aws_lb_listener
    #   depends_on = [aws_lb_listener.rest_api]


  }


}
