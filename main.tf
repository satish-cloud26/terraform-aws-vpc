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


/*
resource "aws_vpc" "main" {
- resource: Tells Terraform to create an AWS resource.
- aws_vpc: Specifies the AWS VPC resource type.
- main: Terraform's local name for this VPC.

cidr_block = var.vpc_cidr_block

- cidr_block: Defines the IP address range for the VPC.
- var.vpc_cidr_block: Gets the CIDR value from the input variable.
- In your project, the value is 10.0.0.0/16.


enable_dns_hostnames = var.enable_dns_hostnames

- Enables DNS hostnames for instances launched in the VPC.
- var.enable_dns_hostnames: Gets the value from the variable.
- Your variable's default value is true.

instance_tenancy = "default"

- Specifies the tenancy option for EC2 instances launched in the VPC.
- "default" means instances use shared AWS hardware rather than dedicated hardware.

tags = merge(
  var.common_tags,
  var.vpc_tags,
  {
    Name = local.resource_name
  }
)

- tags: Assigns tags to the VPC.
- merge(): Combines multiple maps into one map.
- var.common_tags: Adds common project tags.
- var.vpc_tags: Adds VPC-specific tags.
- Name = local.resource_name: Assigns the VPC name using the local value.
- In your project, local.resource_name evaluates to expense-dev.

}
Closes the VPC resource block.
Result: Terraform creates a VPC with CIDR 10.0.0.0/16, enables DNS hostnames, uses default tenancy, and applies the combined tags.


resource "aws_internet_gateway" "main" {

- resource: Tells Terraform to create an AWS resource.
- aws_internet_gateway: Specifies the AWS Internet Gateway resource type.
- main: Terraform's local name for this Internet Gateway.
vpc_id = aws_vpc.main.id


- vpc_id: Specifies which VPC the Internet Gateway should attach to.
- aws_vpc.main.id: Retrieves the ID of the VPC resource named main.
- Terraform automatically creates the VPC before attaching the Internet Gateway.
tags = merge(
  var.common_tags,
  var.igw_tags,
  {
    Name = local.resource_name
  }
)


- tags: Assigns tags to the Internet Gateway.
- merge(): Combines multiple maps into one.
- var.common_tags: Adds common project tags.
- var.igw_tags: Adds Internet Gateway-specific tags.
- Name = local.resource_name: Sets the Internet Gateway's Name tag using the local value.
- In your project, local.resource_name evaluates to expense-dev.
Result: Terraform creates an Internet Gateway, attaches it to your expense-dev VPC, and assigns the combined tags.


1. Subnet resource
resource "aws_subnet" "public" {


- resource: Tells Terraform to create an AWS resource.
- aws_subnet: Specifies the AWS subnet resource type.
- public: Terraform's local name for this subnet resource.
2. Count
count = length(var.public_subnet_cidrs)


- count: Specifies how many subnet resources Terraform should create.
- length(): Calculates the number of items in a list.
- var.public_subnet_cidrs: Gets the public subnet CIDR list from your variables file.
In your project, the list contains two CIDRs:
["10.0.1.0/24", "10.0.2.0/24"]


Therefore, length() returns 2, and Terraform creates two public subnets.
3. VPC ID
vpc_id = aws_vpc.main.id


- vpc_id: Specifies which VPC will contain the subnet.
- aws_vpc.main.id: Retrieves the ID of the VPC named main.
Both public subnets will be created inside this VPC.
4. Subnet CIDR block
cidr_block = var.public_subnet_cidrs[count.index]


- cidr_block: Defines the IP address range for the subnet.
- var.public_subnet_cidrs: Contains the list of public subnet CIDRs.
- count.index: Identifies the current subnet's position in the list.
Terraform starts indexing from 0.
Subnet	count.index	CIDR
First subnet	0	10.0.1.0/24
Second subnet	1	10.0.2.0/24

5. Availability Zone
availability_zone = local.az_names[count.index]


- availability_zone: Specifies the AWS Availability Zone in which to create the subnet.
- local.az_names: Gets the list of Availability Zones from your locals.tf.
- count.index: Selects the corresponding Availability Zone.
For your project:
Subnet	Availability Zone
First public subnet	us-east-1a
Second public subnet	us-east-1b

6. Automatically assign public IPv4 addresses
map_public_ip_on_launch = true


- Enables automatic assignment of a public IPv4 address to eligible instances launched in this subnet.
- true: Enables this setting.
- false: Disables this setting.

8. Tags
tags = merge(
  var.common_tags,
  var.public_subnet_tags,
  {
    Name = "${local.resource_name}-public-${local.az_names[count.index]}"
  }
)


- tags: Assigns tags to the subnet.
- merge(): Combines multiple maps into one.
- var.common_tags: Adds common project tags.
- var.public_subnet_tags: Adds public-subnet-specific tags.
- Name: Sets the subnet's name.
- local.resource_name: Supplies expense-dev.
- local.az_names[count.index]: Supplies the corresponding Availability Zone.
The resulting subnet names will be:
expense-dev-public-us-east-1a
expense-dev-public-us-east-1b


9. Closing brace
}


Closes the subnet resource block.

Final result: Terraform creates two public subnets inside your expense-dev VPC.
Property	Public subnet 1	Public subnet 2
Name	expense-dev-public-us-east-1a	expense-dev-public-us-east-1b
CIDR	10.0.1.0/24	10.0.2.0/24
Availability Zone	us-east-1a	us-east-1b
Auto-assign public IPv4	Enabled	Enabled






*/

