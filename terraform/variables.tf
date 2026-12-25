variable "region" { default = "us-east-2" }
variable "cluster_name" { default = "clothbank-eks" }
variable "k8s_version" { default = "1.37" }
variable "instance_type" { default = "c7i-flex.large" }
variable "my_ip_cidr" { description = "Your public IP with /32, allowed to use the EKS API" }
