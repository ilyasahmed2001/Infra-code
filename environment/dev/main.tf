module "rg-ilyas" {
  source      = "../../module/resource-group"
  rg_name     = "rg-dev-todoapp-ilyas"
  rg_location = "eastus"

}


module "aks" {
   
  source     = "../../module/azure-kubernetes-service"
  rg_name    = module.rg-ilyas.rg_name
  aks_name   = "aks-dev-todoapp-ilyas"
  location   = "eastus"
  node_count = 1
  node_size  = "Standard_a2_v2"
  kube_config = "module.aks.kube_config" # Provide the appropriate kube_config value or reference

}

# module "k8s_deploy" {
#   #depends_on = [module.aks]
#   source     = "../../module/azure-kubernetes-service"
#   aks_name   = "aks-dev-todoapp"
#   rg_name    = "rg-dev-todoapp"
#   location   = "eastus"
#   kube_config = module.aks.kube_config
# }