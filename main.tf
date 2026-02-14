module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"
  name               = "cpinedaCluster"
  kubernetes_version = "1.33"
  endpoint_public_access = true
  enable_cluster_creator_admin_permissions = true
  compute_config = {
    enabled    = false 
  }
  addons = {
    coredns                = {}
    eks-pod-identity-agent = {
      before_compute = true
    }
    kube-proxy             = {}
    vpc-cni                = {
      before_compute = true
    }
  }
  eks_managed_node_groups = {
    cpineda_nodes = {
      instance_types = ["t3.medium"]
      capacity_type  = "ON_DEMAND" 
      min_size     = 1
      max_size     = 2
      desired_size = 2
      disk_size = 20
      subnet_ids = ["subnet-049d7a666d356a962", "subnet-0b105d75c4d689d74"]
    }
  }
  node_security_group_additional_rules = {
    ingress_self_all = {
      description = "Node to node all ports/protocols"
      protocol    = "-1"      
      from_port   = 0
      to_port     = 0
      type        = "ingress"
      self        = true      
    }
    ingress_istio_webhook = {
      description                   = "Cluster API to Istio Webhook"
      protocol                      = "tcp"
      from_port                     = 15017
      to_port                       = 15017
      type                          = "ingress"
      source_cluster_security_group = true
    }
    ingress_vm_istiod_xds = {
      description              = "VM to Istiod XDS"
      protocol                 = "tcp"
      from_port                = 15012
      to_port                  = 15012
      type                     = "ingress"
      source_security_group_id = "sg-0380c01d92c77b876" 
    }
    ingress_vm_istiod_webhook = {
      description              = "VM to Istiod Webhook"
      protocol                 = "tcp"
      from_port                = 15017
      to_port                  = 15017
      type                     = "ingress"
      source_security_group_id = "sg-0380c01d92c77b876" 
    }
    ingress_vm_to_apps = {
      description              = "VM to Cluster Services"
      protocol                 = "tcp"
      from_port                = 80
      to_port                  = 80 # Puedes ajustar este rango o poner puertos especificos
      type                     = "ingress"
      source_security_group_id = "sg-0380c01d92c77b876" 
    }
  }
  vpc_id     = "vpc-05a169fb5929fb344"
  subnet_ids = ["subnet-049d7a666d356a962", "subnet-0b105d75c4d689d74"]
  control_plane_subnet_ids = ["subnet-049d7a666d356a962", "subnet-0b105d75c4d689d74"]

  tags = {
    Environment = "dev"
    Terraform   = "true"
  }
}