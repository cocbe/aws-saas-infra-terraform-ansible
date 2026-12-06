variable "app" {
    description = "The name of the application"
    type = string
    default = "app"
}

variable "keypair" {
    description = "The name of the keypair"
    type = string
}


variable "backend_instance_type" {
    description = "The instance type of the backend ec2 instance"
    type        = string
    default     = "t3.micro"
}

variable "backend_ami" {
    description = "The ami type of the backend ec2 instance"
    type        = string
    default     = "ami-03ac8627e3c4ddf31" # ubuntu 26.04, amd64 resolute image
}

variable "database_instance_type" {
    description = "The instance type of the database ec2 instance"
    type        = string
    default     = "t3.micro"
}

variable "database_ami" {
    description = "The ami of the database ec2 instance"
    type        = string
    default     = "ami-03ac8627e3c4ddf31"  # ubuntu 26.04, amd64 resolute image
}

