# modules/eks/main.tf
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.15.1"

  name               = "dev-eks"
  kubernetes_version = "1.32"

  vpc_id     = var.vpc_id
  subnet_ids = var.subnet_ids # env/dev/main.tf에서 private_subnets를 넘겨줄 예정입니다.

  endpoint_public_access  = true
  endpoint_private_access = true

  eks_managed_node_groups = {
    spot_nodes = {
      instance_types = ["t3.medium"]
      capacity_type  = "SPOT"

      min_size     = 1
      max_size     = 3
      desired_size = 2

      associate_public_ip_address = true

      iam_role_additional_policies = {
        AmazonEKS_CNI_Policy = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
      }

    }
  }

  addons = {
    coredns    = { most_recent = true }
    kube-proxy = { most_recent = true }
    vpc-cni = {
      most_recent    = true,
      before_compute = true, # 노드 그룹 생성 전에 CNI 애드온이 먼저 설치되도록 설정
    }
  }

  enable_cluster_creator_admin_permissions = true

  access_entries = {
    github_deployer = {
      # 1. 누구에게 권한을 줄 것인가? (Principal)
      principal_arn = var.github_deployer_arn

      policy_associations = {
        admin = {

          # AmazonEKSAdminPolicy는 클러스터 전체를 관리할 수 있는 가장 높은 권한입니다.
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSAdminPolicy"


          # 'cluster' 타입은 특정 네임스페이스가 아닌 클러스터 전체에 적용됨을 의미합니다.
          access_scope = {
            type = "cluster"
          }
        }
      }
    }
  }
}
