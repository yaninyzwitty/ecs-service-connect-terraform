locals {
  env = "dev"

  region = "us-east-1"
  #   az1    = "us-east-1a"
  #   az2    = "us-east-1b"

  azs = ["us-east-1a", "us-east-1b"]

  vpc_cidr = "10.0.0.0/16"

  #   private_subnet_az1_cidr = "10.0.0.0/19"
  #   private_subnet_az2_cidr = "10.0.32.0/19"

  private_subnets = {
    private_1 = {
      cidr = cidrsubnet(local.vpc_cidr, 3, 0)
      az   = local.azs[0]
    }
    private_2 = {
      cidr = cidrsubnet(local.vpc_cidr, 3, 1)
      az   = local.azs[1]
    }
  }


  #   public_subnet_az1_cidr = "10.0.64.0/19"
  #   public_subnet_az2_cidr = "10.0.96.0/19"

  public_subnets = {
    public_1 = {
      cidr = cidrsubnet(local.vpc_cidr, 3, 4)
      az   = local.azs[0]
    }
    public_2 = {
      cidr = cidrsubnet(local.vpc_cidr, 3, 5)
      az   = local.azs[1]
    }
  }

  # eks_cluster_name = "main"
  # eks_version      = "1.34"

  sg_rules = {
    grpc_service = {
      name        = "grpc-service-sg"
      description = "Security group for gRPC service"
      ingress = [
        {
          description     = "gRPC from REST API"
          from_port       = 50051
          to_port         = 50051
          protocol        = "tcp"
          security_groups = ["rest_api"]
        }
      ]
    }

    rest_api = {
      name        = "rest-api-sg"
      description = "Security group for REST API"
      ingress = [
        {
          description     = "HTTP from ALB"
          from_port       = 8080
          to_port         = 8080
          protocol        = "tcp"
          security_groups = ["alb"]
        }
      ]
    }
  }

  sg_ids = {
    for sg_name, sg in local.sg_rules :
    sg_name => aws_security_group[sg_name].id
  }



}



