variable "project_name" {

}

variable "environment" {

}

variable "vpc_cidr_block"{

}


variable "enable_dns_hostnames" {
  default = true
}
#mandatory
#Common and VPC tags
variable"common_tags" {
    type = map
  #  default ={}

  
  }

  variable"vpc_tags" {
   default ={}
  }
  variable"igw_tags" {
   default ={}
  }

  #public
#Public subnet variables
variable "public_subnet_cidrs" {
  type = list
   validation {
    # Ensures the user provides at least 2 subnets but no more than 5
    condition     = length(var.public_subnet_cidrs) >= 2 
    error_message = "Please provide 2 public subnet CIDR ."
  }
}
variable "public_subnet_tags" {
  default = {}
}

#private
#Private subnet variables
variable "private_subnet_cidrs" {
  type = list
   validation {
    # Ensures the user provides at least 2 subnets but no more than 5
    condition     = length(var.private_subnet_cidrs) >= 2 
    error_message = "Please provide 2 private subnet CIDR ."
  }
}
variable "private_subnet_tags" {
  default = {}
}


#database
#Database subnet variables
variable "database_subnet_cidrs" {
  type = list
   validation {
    # Ensures the user provides at least 2 subnets but no more than 5
    condition     = length(var.database_subnet_cidrs) >= 2 
    error_message = "Please provide 2 database subnet CIDR ."
  }
}
#database_subnet_tagstags
variable "database_subnet_tags" {
  default = {}
}
#NAT Gateway tags
variable "nat_gateway_tags" {
  default = {}
}

#Route table tags
variable "public_route_table_tags" {
  default = {}
}

variable "private_route_table_tags" {
  default = {}
}

variable "database_route_table_tags" {
  default = {}
}

#peering
#VPC Peering variables

variable "is_peering_required" {
  default = false
}
#VPC Peering tags
variable "vpc_peering_tags" {
  default = {}
  
}