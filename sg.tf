# Security Group for gRPC Service and rest api
resource "aws_security_group" "service" {

  for_each = local.sg_rules

  name        = each.value.name
  description = each.value.description
  vpc_id      = aws_vpc.main.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }


  dynamic "ingress" {
    for_each = each.value.ingress
    content {
      description = ingress.value.description
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      security_groups = ingress.sg_ids != null ? [
        for sg_name in ingress.value.security_groups :
        local.sg_ids[sg_name]
      ] : null
    }
  }


}
