locals {
  resource_name = "${var.project_name}-${var.environment}"
  az_names  = slice (data.aws_availability_zones.available.names,0,2)
  default_vpc_id = data.aws_vpc.default.id
  default_vpc_cidr = data.aws_vpc.default.cidr_block #adding
  }
/*

1. resource_name – Generates a dynamic project name.
2. az_names – Selects two available Availability Zones.
3. default_vpc_id – Retrieves the existing Default VPC ID.

*/

/*
1. locals { }
- Defines local values in Terraform.
- Local values are used to store calculated or reusable values.
2. resource_name
- Defines a local variable named resource_name.
- Used to create consistent names for AWS resources.
3. ${var.project_name}
- Gets the project name from the input variable.
- Your value is expense.
4. ${var.environment}
- Gets the environment from the input variable.
- Your value is dev.
5. -

- Joins the project name and environment with a hyphen.
*/