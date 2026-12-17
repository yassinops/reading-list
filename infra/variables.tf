variable "location" {
  description = "Azure region (must be one allowed by the Azure for Students policy)"
  type        = string
  default     = "spaincentral"
}

variable "prefix" {
  description = "Used in the name of every resource"
  type        = string
  default     = "reading-list-tf"
}

variable "vm_size" {
  description = "VM size (2 vCPU, 1 GiB, available in Spain Central)"
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "admin_public_key_path" {
  description = "PUBLIC key of the admin user (azureuser)"
  type        = string
  default     = "~/.ssh/azure_vm.pub"
}

variable "deploy_public_key_path" {
  description = "PUBLIC key used by the GitHub pipeline (deploy user)"
  type        = string
  default     = "~/.ssh/github_deploy.pub"
}
