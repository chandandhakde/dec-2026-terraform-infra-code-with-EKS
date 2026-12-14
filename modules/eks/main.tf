#------------------------------------------------------------
# Allow EKS to use the Cluster IAM Role
# ------------------------------------------------------------

data "aws_iam_policy_document" "cluster_assume_role" {
  statement {
    effect = "Allow"

    principals {
         # EKS service can use this role
      type = "Service"
      identifiers = ["eks.amazonaws.com"]
    }

    # Allow EKS to assume the role
    actions = ["sts:AssumeRole"]
  }
}

# ------------------------------------------------------------
# Allow EC2 Worker Nodes to use the Node IAM Role
# ------------------------------------------------------------

data "aws_iam_policy_document" "node_assume_role" {
    statement {
     effect =  "Allow"

     principals {
         # EC2 instances can use this role
       type = "Service"
       identifiers = [ "ec2.amazonaws.com" ]
     }
     # Allow EC2 to assume the role
     actions = ["sts:AssumeRole"]
    }
}

# ------------------------------------------------------------
# EKS Cluster IAM Role
# ------------------------------------------------------------

resource "aws_iam_role" "cluster" {
     # Create IAM role for EKS cluster
    name = "${var.cluster_name}-cluster-role"

     # Allow EKS service to use this role
    assume_role_policy = data.aws_iam_policy_document.cluster_assume_role.json
}

# Give required permissions to EKS cluster
resource "aws_iam_role_policy_attachment" "cluster_policy" {
     # Attach policy to EKS cluster role
    role = aws_iam_role.cluster.id

     # EKS cluster permissions
    policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

    # ------------------------------------------------------------
    # EKS Worker Node IAM Role
    # ------------------------------------------------------------
resource "aws_iam_role" "nodes" {
    # Create IAM role for EKS worker nodes
  name = "${var.cluster_name}-nodes-role"

    # Allow EC2 nodes to use this role
  assume_role_policy = data.aws_iam_policy_document.node_assume_role.json
}

# IAM role for EBS CSI Driver
resource "aws_iam_role" "ebs_csi" {
  name = "${var.cluster_name}-ebs-csi-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "pods.eks.amazonaws.com"
      }

      Action = [
        "sts:AssumeRole",
        "sts:TagSession"
      ]
    }]
  })
}

# Permissions for EBS CSI Driver
resource "aws_iam_role_policy_attachment" "ebs_csi" {
  role       = aws_iam_role.ebs_csi.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEBSCSIDriverPolicyV2"
}

# Enables EKS Pod Identity
resource "aws_eks_addon" "pod_identity_agent" {
  cluster_name = aws_eks_cluster.this.name
  addon_name   = "eks-pod-identity-agent"

  depends_on = [
    aws_eks_node_group.general
  ]
}
# Gives EBS CSI controller the IAM role
resource "aws_eks_pod_identity_association" "ebs_csi" {
  cluster_name    = aws_eks_cluster.this.name
  namespace       = "kube-system"
  service_account = "ebs-csi-controller-sa"
  role_arn        = aws_iam_role.ebs_csi.arn

  depends_on = [
    aws_eks_addon.pod_identity_agent,
    aws_iam_role_policy_attachment.ebs_csi
  ]
}

# Allow worker nodes to work with EKS
resource "aws_iam_role_policy_attachment" "worker" {
   # Attach policy to node role
  role = aws_iam_role.nodes.name

  # Worker node permissions
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}


# Allow EKS nodes to manage VPC networking
resource "aws_iam_role_policy_attachment" "cni" {

  # Attach CNI policy to node role
  role = aws_iam_role.nodes.name

  # VPC CNI permissions
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

# Allow nodes to pull container images from ECR
resource "aws_iam_role_policy_attachment" "ecr" {

  # Attach ECR policy to node role
  role = aws_iam_role.nodes.name

  # ECR pull-only permission
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly"
}


 # ------------------------------------------------------------
 # EKS cluster
 # ------------------------------------------------------------

 #This creates the EKS control plane
resource "aws_eks_cluster" "this" {
  name = var.cluster_name

  #This gives the EKS control plane the IAM role we created earlier.
  role_arn = aws_iam_role.cluster.arn
  
 # This controls how users/roles authenticate to the EKS cluster.
  access_config {
    authentication_mode = "API_AND_CONFIG_MAP"
  }

  #EKS Networking
  #This tells EKS which VPC subnets to use and how the Kubernetes API endpoint can be accessed
  vpc_config {
    subnet_ids = var.subnet_ids

    #Allows resources inside the VPC to communicate with the EKS Kubernetes API privately.
    endpoint_private_access = true

    #Allows the EKS API endpoint to be accessed through the public endpoint.
    endpoint_public_access = true
  }

  #First attach the EKS cluster IAM policy, then create the EKS cluster.
  depends_on = [ aws_iam_role_policy_attachment.cluster_policy ]

  tags = {
    Name = var.cluster_name
  }

}

# Allows IAM user to access EKS and Add the EKS Access Entry
resource "aws_eks_access_entry" "admin" {
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = var.eks_admin_principal_arn

  depends_on = [
    aws_eks_cluster.this
  ]
}

# Gives IAM user cluster admin permissions
resource "aws_eks_access_policy_association" "admin" {
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = var.eks_admin_principal_arn

  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [
    aws_eks_access_entry.admin
  ]
}


 # ------------------------------------------------------------
 # Create EKS Worker Nodes
 # ------------------------------------------------------------ 

 #Now we create the worker machines.
 #The EKS cluster is the brain, while worker nodes are where your application actually runs.
 resource "aws_eks_node_group" "general" {
  #This connects the node group to the cluster we just created.
  cluster_name = aws_eks_cluster.this.name
  node_group_name = "${var.cluster_name}-nodes"

  #This gives the worker nodes the IAM role we created earlier.
  node_role_arn = aws_iam_role.nodes.arn

  #Places worker nodes in the specified subnets.
  #We use private subnets because worker nodes shouldn't need public IP addresses.
  subnet_ids = var.subnet_ids

  #Controls the size of worker EC2 instances.
  instance_types = [var.node_instance_type]

  #Controls how many worker nodes should exist.
  scaling_config {
    min_size = var.node_min_size
    max_size = var.node_max_size
    desired_size = var.node_desired_size
  }
  #Pay more for stability and simplicity.
  capacity_type = "ON_DEMAND"

  #Attach all required node IAM policies before creating the worker nodes.
  depends_on = [ 
    aws_iam_role_policy_attachment.worker,
    aws_iam_role_policy_attachment.cni,
    aws_iam_role_policy_attachment.ecr
   ]

    tags = {
      Name = "${var.cluster_name}-nodes"
    }
}

 # ------------------------------------------------------------
 # addons on eks
 # ------------------------------------------------------------ 

  #This installs the AWS VPC CNI add-on.
  #Its job is Kubernetes networking.
  #Without proper CNI networking, your Pods cannot properly communicate through the AWS VPC network.
 resource "aws_eks_addon" "vpc_cni" {
  cluster_name = aws_eks_cluster.this.name
  addon_name   = "vpc-cni"
}

#CoreDNS provides DNS inside Kubernetes.
#ex, when one application wants to communicate with a Kubernetes Service:

resource "aws_eks_addon" "coredns" {
  cluster_name = aws_eks_cluster.this.name
  addon_name   = "coredns"

  #Create CoreDNS after the worker node group.
  depends_on = [aws_eks_node_group.general]
}

#It helps route traffic from Kubernetes Services to the correct Pods.
resource "aws_eks_addon" "kube_proxy" {
  cluster_name = aws_eks_cluster.this.name
  addon_name   = "kube-proxy"
}

#This allows Kubernetes to use AWS EBS volumes for persistent storage.
resource "aws_eks_addon" "ebs_csi" {
  cluster_name = aws_eks_cluster.this.name
  addon_name   = "aws-ebs-csi-driver"

  depends_on = [
    aws_eks_node_group.general,
    aws_eks_addon.pod_identity_agent,
    aws_eks_pod_identity_association.ebs_csi
  ]
}