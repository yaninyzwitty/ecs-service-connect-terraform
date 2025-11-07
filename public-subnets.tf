resource "aws_subnet" "public" {
  count = length(local.public_subnets)

  vpc_id            = aws_vpc.main.id
  cidr_block        = local.public_subnets[count.index]
  availability_zone = local.azs[count.index]

  map_public_ip_on_launch = true

  tags = {
    Name = "${local.env}-public-${local.azs[count.index]}"
    # "kubernetes.io/role/elb"            = "1"     # Correct ELB tag for public subnet
    # "kubernetes.io/cluster/${local.eks_cluster_name}" = "owned" # Tag for cluster ownership
  }
}
