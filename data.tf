# Declare the data source
data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_vpc" "default"{
    default = true
}


data "aws_route_table" "default" {
  vpc_id = local.default_vpc_id

  filter {
    name   = "association.main"
    values = ["true"]
  }
}



/*



data	Tells Terraform to read existing information
aws_availability_zones	AWS provider data source type
available	Your local name for this data source

- First data source → Finds available AZs so Terraform can distribute your six subnets.
- Second data source → Finds the existing Default VPC so Terraform can create a peering connection.

*/