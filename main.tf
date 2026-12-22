resource "aws_vpc" "main" {
  cidr_block       = var.vpc_cidr_block
  enable_dns_hostnames = var.enable_dns_hostnames
  instance_tenancy = "default"

  tags = merge(
    var.common_tags,
    var.vpc_tags,
    {
        Name = local.resource_name   

    }

  )
    
 }
 # internet gateway
 resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.common_tags,
    var.igw_tags,
    {
      Name = local.resource_name
    }
  )  
  
}
 # subnet
 # expense-dev-public-us-east-1a
 resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.public_subnet_cidrs[count.index]
  availability_zone = local.az_names[count.index]
    # Automatically assign public IPv4 addresses
  map_public_ip_on_launch = true

  #map_customer_owned_ip_on_launch = true
/*   tags = {
    Name = "Main"
  } */
  tags = merge(
  var.common_tags,
  var.public_subnet_tags,
  {
    Name = "${local.resource_name}-public-${local.az_names[count.index]}"
  }
)
}
 
  # subnet
 # expense-dev-private-us-east-1a
 resource "aws_subnet" "private" {
  count = length(var.private_subnet_cidrs)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.private_subnet_cidrs[count.index]
  availability_zone = local.az_names[count.index]
  tags = merge(
  var.common_tags,
  var.private_subnet_tags,
  {
    Name = "${local.resource_name}-private-${local.az_names[count.index]}"
  }
)
}

  # subnet -database
 # expense-dev-private-us-east-1a
 resource "aws_subnet" "database" {
  count = length(var.database_subnet_cidrs)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.database_subnet_cidrs[count.index]
  availability_zone = local.az_names[count.index]
  tags = merge(
  var.common_tags,
  var.database_subnet_tags,
  {
    Name = "${local.resource_name}-database-${local.az_names[count.index]}"
  }
)
}


# elastic IP
resource "aws_eip" "nat_gateway" {

  domain   = "vpc"
}
 
#Resource: aws_nat_gateway

 resource "aws_nat_gateway" "example" {
  allocation_id = aws_eip.nat_gateway.id
  subnet_id     = aws_subnet.public[0].id

  tags = merge(
    var.common_tags,
    var.nat_gateway_tags,
    {
      Name = local.resource_name
    }
  )
    


  # To ensure proper ordering, it is recommended to add an explicit dependency
  # on the Internet Gateway for the VPC.
  depends_on = [aws_internet_gateway.main]
}
  resource "aws_route_table" "public" {
    vpc_id = aws_vpc.main.id

    tags = merge(
      var.common_tags,
      var.public_route_table_tags,
      {
        Name = "${local.resource_name}-public"
      }

    )
    
  }

    resource "aws_route_table" "private" {
    vpc_id = aws_vpc.main.id

    tags = merge(
      var.common_tags,
      var.private_route_table_tags,
      {
        Name = "${local.resource_name}-private"
      }

    )
    
  }

      resource "aws_route_table" "database" {
    vpc_id = aws_vpc.main.id

    tags = merge(
      var.common_tags,
      var.database_route_table_tags,
      {
        Name = "${local.resource_name}-database"
      }

    )
    
  }
#igw
  resource "aws_route" "public" {
  route_table_id            = aws_route_table.public.id
  destination_cidr_block    = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.main.id
}

#NAT gateway
  resource "aws_route" "private" {
  route_table_id            = aws_route_table.private.id
  destination_cidr_block    = "0.0.0.0/0"
  gateway_id = aws_nat_gateway.example.id
}

#NAT gateway
  resource "aws_route" "database" {
  route_table_id            = aws_route_table.database.id
  destination_cidr_block    = "0.0.0.0/0"
  gateway_id = aws_nat_gateway.example.id
}

# aws_route_table_association 

resource "aws_route_table_association" "public" {
  count = length(var.public_subnet_cidrs)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  count = length(var.private_subnet_cidrs)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "database" {
  count = length(var.database_subnet_cidrs)
  subnet_id      = aws_subnet.database[count.index].id
  route_table_id = aws_route_table.database.id
}


