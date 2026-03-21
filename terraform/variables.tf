variable "yc_token" {
  type        = string
  description = "Yandex Cloud IAM token"
  sensitive   = true
}

variable "yc_cloud_id" {
  type        = string
  description = "Yandex Cloud cloud id"
}

variable "yc_folder_id" {
  type        = string
  description = "Yandex Cloud folder id"
}

variable "yc_zone" {
  type        = string
  description = "Default availability zone"
  default     = "ru-central1-a"
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key for Kubernetes worker nodes"
}

variable "network_name" {
  type        = string
  description = "Name of VPC network"
  default     = "momo-store-network"
}

variable "network_description" {
  type        = string
  description = "Description of VPC network"
  default     = "Managed network for Momo Store Kubernetes cluster"
}

variable "subnets" {
  type = map(object({
    name        = string
    description = string
    zone        = string
    cidr        = string
  }))
  description = "Map of subnets to create"
  default = {
    ru-central1-a = {
      name        = "momo-store-subnet-a"
      description = "Subnet for Momo Store in ru-central1-a"
      zone        = "ru-central1-a"
      cidr        = "10.10.0.0/24"
    }
  }
}

variable "cluster_name" {
  type        = string
  description = "Name of Managed Kubernetes cluster"
  default     = "momo-store-cluster"
}

variable "cluster_description" {
  type        = string
  description = "Description of Managed Kubernetes cluster"
  default     = "Managed Kubernetes cluster for Momo Store"
}

variable "cluster_service_account_name" {
  type        = string
  description = "Service account name for Managed Kubernetes control plane"
  default     = "momo-store-k8s-cluster-sa"
}

variable "node_service_account_name" {
  type        = string
  description = "Service account name for Managed Kubernetes worker nodes"
  default     = "momo-store-k8s-node-sa"
}

variable "kubernetes_version" {
  type        = string
  description = "Kubernetes version for control plane and node group"
  default     = "1.33"
}

variable "cluster_release_channel" {
  type        = string
  description = "Managed Kubernetes release channel"
  default     = "REGULAR"
}

variable "network_policy_provider" {
  type        = string
  description = "Network policy provider for cluster"
  default     = "CALICO"
}

variable "cluster_ipv4_range" {
  type        = string
  description = "CIDR for Kubernetes pods"
  default     = "10.112.0.0/16"
}

variable "service_ipv4_range" {
  type        = string
  description = "CIDR for Kubernetes services"
  default     = "10.96.0.0/16"
}

variable "maintenance_start_time" {
  type        = string
  description = "Start time of maintenance window in HH:MM format"
  default     = "03:00"
}

variable "maintenance_duration" {
  type        = string
  description = "Maintenance window duration in hours"
  default     = "3h"
}

variable "node_group_name" {
  type        = string
  description = "Name of Kubernetes node group"
  default     = "momo-store-nodes"
}

variable "node_group_description" {
  type        = string
  description = "Description of Kubernetes node group"
  default     = "Worker nodes for Momo Store cluster"
}

variable "node_platform_id" {
  type        = string
  description = "Platform ID for node group instances"
  default     = "standard-v3"
}

variable "node_cores" {
  type        = number
  description = "Number of vCPU cores per node"
  default     = 2
}

variable "node_memory" {
  type        = number
  description = "Memory size in GB per node"
  default     = 4
}

variable "node_disk_size" {
  type        = number
  description = "Boot disk size in GB for nodes"
  default     = 64
}

variable "node_disk_type" {
  type        = string
  description = "Boot disk type for nodes"
  default     = "network-ssd"
}

variable "node_count" {
  type        = number
  description = "Number of nodes in the fixed-size node group"
  default     = 1
}

variable "node_preemptible" {
  type        = bool
  description = "Use preemptible instances for node group"
  default     = false
}

variable "node_nat" {
  type        = bool
  description = "Assign public IPs to node group instances"
  default     = true
}


variable "labels" {
  type        = map(string)
  description = "Common labels for cluster resources"
  default = {
    project = "momo-store"
    managed = "terraform"
  }
}
