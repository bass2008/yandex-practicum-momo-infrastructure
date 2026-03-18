module "network" {
  source              = "./modules/tf-yc-network"
  network_name        = var.network_name
  network_description = var.network_description
  subnets             = var.subnets
}

locals {
  cluster_subnet_id = module.network.subnet_ids[var.yc_zone]
  cluster_roles = [
    "k8s.clusters.agent",
    "vpc.publicAdmin",
    "load-balancer.admin",
  ]
  node_roles = [
    "container-registry.images.puller",
  ]
}

resource "yandex_iam_service_account" "k8s_cluster" {
  name        = var.cluster_service_account_name
  description = "Service account for Yandex Managed Kubernetes control plane"
}

resource "yandex_iam_service_account" "k8s_node" {
  name        = var.node_service_account_name
  description = "Service account for Yandex Managed Kubernetes worker nodes"
}

resource "yandex_resourcemanager_folder_iam_member" "cluster_roles" {
  for_each  = toset(local.cluster_roles)
  folder_id = var.yc_folder_id
  role      = each.value
  member    = "serviceAccount:${yandex_iam_service_account.k8s_cluster.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "node_roles" {
  for_each  = toset(local.node_roles)
  folder_id = var.yc_folder_id
  role      = each.value
  member    = "serviceAccount:${yandex_iam_service_account.k8s_node.id}"
}

resource "yandex_kubernetes_cluster" "this" {
  name                    = var.cluster_name
  description             = var.cluster_description
  network_id              = module.network.network_id
  service_account_id      = yandex_iam_service_account.k8s_cluster.id
  node_service_account_id = yandex_iam_service_account.k8s_node.id
  release_channel         = var.cluster_release_channel
  network_policy_provider = var.network_policy_provider
  cluster_ipv4_range      = var.cluster_ipv4_range
  service_ipv4_range      = var.service_ipv4_range
  labels                  = var.labels

  master {
    version   = var.kubernetes_version
    public_ip = true

    zonal {
      zone      = var.yc_zone
      subnet_id = local.cluster_subnet_id
    }

    maintenance_policy {
      auto_upgrade = true

      maintenance_window {
        start_time = var.maintenance_start_time
        duration   = var.maintenance_duration
      }
    }
  }

  depends_on = [
    yandex_resourcemanager_folder_iam_member.cluster_roles,
    yandex_resourcemanager_folder_iam_member.node_roles,
  ]
}

resource "yandex_kubernetes_node_group" "this" {
  cluster_id  = yandex_kubernetes_cluster.this.id
  name        = var.node_group_name
  description = var.node_group_description
  version     = var.kubernetes_version
  labels      = var.labels

  instance_template {
    platform_id = var.node_platform_id

    network_interface {
      nat        = var.node_nat
      subnet_ids = [local.cluster_subnet_id]
    }

    resources {
      cores  = var.node_cores
      memory = var.node_memory
    }

    boot_disk {
      type = var.node_disk_type
      size = var.node_disk_size
    }

    scheduling_policy {
      preemptible = var.node_preemptible
    }

    metadata = {
      ssh-keys = "ubuntu:${trimspace(var.ssh_public_key)}"
    }
  }

  scale_policy {
    fixed_scale {
      size = var.node_count
    }
  }

  allocation_policy {
    location {
      zone = var.yc_zone
    }
  }

  maintenance_policy {
    auto_upgrade = true
    auto_repair  = true
  }
}

output "kubernetes_cluster_id" {
  value = yandex_kubernetes_cluster.this.id
}

output "kubernetes_cluster_name" {
  value = yandex_kubernetes_cluster.this.name
}

output "kubernetes_cluster_external_v4_endpoint" {
  value = yandex_kubernetes_cluster.this.master[0].external_v4_endpoint
}

output "kubernetes_node_group_id" {
  value = yandex_kubernetes_node_group.this.id
}
