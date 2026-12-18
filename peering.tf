resource "aws_vpc_peering_connection" "default" {
    count = var.is_peering_required ? 1: 0
    vpc_id        = aws_vpc.main.id #requestor
     peer_vpc_id        = local.default_vpc_id #acceptor
     auto_accept = true

     tags = merge (
        var.common_tags,
        var.vpc_peering_tags,
        {
            Name = "${local.resource_name}-default"
        }

     )
}

#adding 
#igw
  resource "aws_route" "public_peering" {
  count = var.is_peering_required ? 1: 0
  route_table_id            = aws_route_table.public.id
  destination_cidr_block    = local.default_vpc_cidr
  #gateway_id = aws_internet_gateway.main.id
  vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id
}

  resource "aws_route" "private_peering" {
  count = var.is_peering_required ? 1: 0
  route_table_id            = aws_route_table.private.id
  destination_cidr_block    = local.default_vpc_cidr
  #gateway_id = aws_internet_gateway.main.id
  vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id
}


  resource "aws_route" "database_peering" {
  count = var.is_peering_required ? 1: 0
  route_table_id            = aws_route_table.database.id
  destination_cidr_block    = local.default_vpc_cidr
  #gateway_id = aws_internet_gateway.main.id
  vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id
}


  resource "aws_route" "default_peering" {
  count = var.is_peering_required ? 1: 0
  #route_table_id            = data.aws_route_table.main.route_table_id
  route_table_id = data.aws_route_table.default.id
  destination_cidr_block    = var.vpc_cidr_block
  #gateway_id = aws_internet_gateway.main.id
  vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id
}


























/*


VPC Peering Connection – Code Explanation
1. Resource declaration
resource "aws_vpc_peering_connection" "foo" {


- resource: Creates an AWS resource.
- aws_vpc_peering_connection: AWS VPC peering resource type.
- foo: Terraform's local name for this resource.
2. Conditional creation
count = var.is_peering_required ? 1 : 0


- Checks the value of is_peering_required.
- true → Creates one peering connection.
- false → Creates zero peering connections.
- ? : is Terraform's conditional operator.
3. Requester VPC
vpc_id = aws_vpc.main.id


Gets the ID of your Expense VPC. This is the requester VPC.

4. Accepter VPC
peer_vpc_id = local.default_vpc_id


Gets the Default VPC ID from the local value default_vpc_id. This is the accepter VPC.

5. Automatically accept
auto_accept = true


Automatically accepts the peering request when the VPCs are in the same AWS account and Region.

6. Resource tags
tags = merge(
  var.common_tags,
  var.vpc_peering_tags,
  {
    Name = "${local.resource_name}-default"
  }
)


- merge(): Combines multiple tag maps.
- var.common_tags: Adds common tags.
- var.vpc_peering_tags: Adds peering-specific tags.
- Name: Sets the peering connection name.
- ${local.resource_name}: Uses the local resource name, expense-dev.
Final resource name: expense-dev-default.

Overall: This code conditionally creates a VPC peering connection between your Expense VPC and the AWS Default VPC.


*/