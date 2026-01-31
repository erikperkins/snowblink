variable "cidr_block" {
  type        = string
  description = "CIDR block"
  default     = "10.0.0.0/16"
}


variable "region" {
  type        = string
  description = "AWS region"
  default     = "us-east-1"
}


variable "availability_zone_1" {
  type        = string
  description = "AWS availability zone 1"
  default     = "us-east-1c"
}


variable "availability_zone_2" {
  type        = string
  description = "AWS availability zone 2"
  default     = "us-east-1d"
}


variable fcknat {
  type = string
  default = "t3.small"
}