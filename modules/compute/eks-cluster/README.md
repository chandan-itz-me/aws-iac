# compute/eks-cluster

Creates an EKS control plane with private-only API access by default, optional cluster
and node IAM roles, access entries, managed add-ons, managed node groups and Fargate
profiles. Control plane logs go to a module-managed log group and an IAM OIDC provider
can be created for IRSA. Secrets envelope encryption is on by default; the module creates
its own KMS key when `encryption_kms_key_arn` is not supplied. The control plane security
group's outbound rule targets `egress_cidr_blocks` (default `0.0.0.0/0`, since the control
plane must reach AWS API endpoints with non-fixed IP ranges); narrow it or use VPC
endpoints where feasible. VPC and subnets are supplied by other modules.

## Usage

```hcl
module "eks_cluster" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/compute/eks-cluster?ref=v1.0.0"

  name               = "prod-platform"
  kubernetes_version = "1.30"
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.subnets.private_subnet_ids

  encryption_kms_key_arn = module.kms.key_arn

  access_entries = {
    platform_admins = {
      principal_arn = aws_iam_role.platform_admin.arn

      policy_associations = {
        admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
        }
      }
    }
  }

  addons = {
    vpc-cni    = {}
    coredns    = {}
    kube-proxy = {}
  }

  node_groups = {
    general = {
      instance_types = ["m6i.large"]
      min_size       = 2
      max_size       = 6
      desired_size   = 2
    }
  }

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates an EKS control plane, cluster IAM role, encryption/logging configuration, and
optional access, add-on, and identity settings declared by the inputs. Worker node
groups, networking, and Kubernetes workloads may be separate resources.

## Prerequisites and permissions

Provide VPC and subnet IDs, cluster role inputs, and a supported Kubernetes version.
The deployer needs EKS, EC2, IAM, CloudWatch Logs, and KMS permissions for enabled
features, including PassRole. Configure the Kubernetes provider only after the cluster
exists and its endpoint/CA are available.

## Implementation and configuration

Set `name`, `kubernetes_version`, `subnet_ids`, endpoint access controls, logging,
encryption, and `access_entries` as appropriate. Prefer private endpoint access with
explicit administrative CIDRs, enable control-plane logs, and use a customer KMS key
for regulated data. Version upgrades can be disruptive; check add-on compatibility.

## Composition and outputs

Feed VPC private subnets and security groups into the cluster, then use the cluster
name, ARN, endpoint, certificate authority, and OIDC outputs to configure node groups,
IRSA roles, and Kubernetes providers. This module does not validate application charts.

## Operations and troubleshooting

Run init, validate, plan, and apply; wait for ACTIVE status before configuring the
Kubernetes provider. Destroy node groups and workloads before the cluster. Pin tags and
upgrade one Kubernetes minor version at a time. Check IAM trust, subnet/AZ coverage,
endpoint routing, KMS policy, quotas, and version support when creation fails.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
