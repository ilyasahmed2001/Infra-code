variable "aks_name" {
  description = "The name of the AKS cluster"
  type        = string
}

variable "location" {
  description = "The Azure region where the AKS cluster will be deployed"
  type        = string
}

variable "rg_name" {
  description = "The name of the resource group"
  type        = string
}

variable "node_count" {
  description = "The number of nodes in the default node pool"
  type        = number
  default     = 1
}

variable "node_size" {
  description = "The size of the Virtual Machine for the default node pool"
  type        = string
  default     = "Standard_DS2_v2"
}
