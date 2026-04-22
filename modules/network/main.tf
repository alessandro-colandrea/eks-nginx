# 1. Definizione della VPC
resource "aws_vpc" "this" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true # Fondamentale: permette ai nodi di risolversi tra loro
  enable_dns_support   = true # Permette l'uso del DNS interno di AWS

  tags = {
    Name = "eks-vpc-project"
  }
}

# 2. Recupero delle Availability Zones disponibili nella regione
data "aws_availability_zones" "available" {}

# 3. Subnet Pubbliche
resource "aws_subnet" "public" {
  count                   = 2
  vpc_id                  = aws_vpc.this.id
  cidr_block              = "10.0.${count.index}.0/24" # Crea 10.0.0.0/24 e 10.0.1.0/24
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true # Assegna IP pubblico alle risorse qui dentro (es. NAT Gateway)

  tags = {
    Name                     = "eks-public-${count.index}"
    "kubernetes.io/role/elb" = "1" # Segnale per K8s: "Usa queste per i Load Balancer esterni"
  }
}

# 4. Subnet Private
resource "aws_subnet" "private" {
  count             = 2
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.0.${count.index + 10}.0/24" # Crea 10.0.10.0/24 e 10.0.11.0/24
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name                              = "eks-private-${count.index}"
    "kubernetes.io/role/internal-elb" = "1"        # Segnale per K8s: "Usa queste per LB interni"
    "kubernetes.io/cluster/my-cluster" = "shared"  # Aiuta EKS a identificare le sue risorse
  }
}

# 5. Internet Gateway (per permettere l'uscita su internet alla VPC)
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "eks-igw" }
}

# 6. NAT Gateway (per far uscire i nodi privati su internet senza essere esposti)
resource "aws_eip" "nat" {
  domain = "vpc"
  tags = { Name = "nat-eip" }
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id # Deve stare in una subnet pubblica
  tags          = { Name = "eks-nat" }
}

# 7. Route Table per Subnet Pubbliche
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

resource "aws_route_table_association" "public" {
  count          = 2
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# 8. Route Table per Subnet Private (passa dal NAT Gateway)
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }
}

resource "aws_route_table_association" "private" {
  count          = 2
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}
