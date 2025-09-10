resource "azurerm_kubernetes_cluster" "aks-ilyas" {
  name                = var.aks_name
  location            = var.location
  resource_group_name = var.rg_name
  dns_prefix          = var.aks_name

  default_node_pool {
    name       = "default"
    node_count = var.node_count
    vm_size    = var.node_size
  }

  identity {
    type = "SystemAssigned"
  }
}

output "kube_config" {
  value     = azurerm_kubernetes_cluster.aks-ilyas.kube_config
  sensitive = true
}


# Infra-code/module/azure-kubernetes-service/k8s_deploy.tf
# Kubernetes Provider Config test
variable "kube_config" {
  type = any
  
}

provider "kubernetes" {
  host                   = azurerm_kubernetes_cluster.aks-ilyas.kube_config[0].host
  client_certificate     = base64decode(azurerm_kubernetes_cluster.aks-ilyas.kube_config[0].client_certificate)
  client_key             = base64decode(azurerm_kubernetes_cluster.aks-ilyas.kube_config[0].client_key)
  cluster_ca_certificate = base64decode(azurerm_kubernetes_cluster.aks-ilyas.kube_config[0].cluster_ca_certificate)
}



resource "kubernetes_namespace" "todo" {
  metadata {
    name = "todo-app-ilyas"
    
  }
}

# 1. Frontend Deployment + Service
resource "kubernetes_deployment" "frontend-todo" {
  metadata {
    name      = "microtodo-ui1"
    namespace = kubernetes_namespace.todo.metadata[0].name
  }
  spec {
    replicas = 1
    selector {
      match_labels = {
        app = "microtodo-ui1"
      }
    }
    template {
      metadata {
        labels = {
          app = "microtodo-ui1"
        }
      }
      spec {
        container {
          name  = "frontend-todo"
          image = "ilyasahmed2001/microtodoui:v1"
          port {
            container_port = 80
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "frontend_service-ilyas" {
  metadata {
    name      = "frontend-service1"
    namespace = kubernetes_namespace.todo.metadata[0].name
  }
  spec {
    selector = {
      app = "microtodo-ui1"
    }
    port {
      port        = 80
      target_port = 80
    }
    type = "LoadBalancer"
  }
}

# 2. Backend Microservices

locals {
  services = [
    {
      name  = "addtask-ilyas"
      image = "ilyasahmed2001/addtask:v1"
    },
    {
      name  = "gettask-ilyas"
      image = "ilyasahmed2001/gettask:v1"
    },
    {
      name  = "deltask-ilyas"
      image = "ilyasahmed2001/deletetask:v1"
    }
  ]
}

resource "kubernetes_deployment" "backend_services1" {
  for_each = { for svc in local.services : svc.name => svc }

  metadata {
    name      = "${each.key}-svc"
    namespace = kubernetes_namespace.todo.metadata[0].name
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = each.key
      }
    }

    template {
      metadata {
        labels = {
          app = each.key
        }
      }

      spec {
        container {
          name  = each.key
          image = each.value.image
          port {
            container_port = 5000
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "backend_services1" {
  for_each = kubernetes_deployment.backend_services1

  metadata {
    name      = "${each.key}-svc"
    namespace = kubernetes_namespace.todo.metadata[0].name
  }

  spec {
    selector = {
      app = each.key
    }

    port {
      port        = 5000
      target_port = 5000
    }

    type = "ClusterIP"
  }

}
