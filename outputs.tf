# Outputs
output "grpc_service_discovery_name" {
  value       = "grpc-service:50051"
  description = "Service Connect DNS name for gRPC service"
}

output "rest_api_service_discovery_name" {
  value       = "rest-api:8080"
  description = "Service Connect DNS name for REST API"
}
