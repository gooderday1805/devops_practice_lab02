variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "vpc_cidr" {
  description = "Dai IP cua VPC, dung cho egress SSH cua bastion"
  type        = string
}

variable "my_ip_cidr" {
  description = "IP duoc phep SSH vao bastion, dang x.x.x.x/32"
  type        = list(string)

  validation {
    condition     = alltrue([for c in var.my_ip_cidr : c != "0.0.0.0/0"])
    error_message = "Khong duoc mo SSH cho 0.0.0.0/0, hay dung IP/32."
  }
}