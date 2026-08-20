# storage/efs

Creates an encrypted EFS file system with mount targets, access points and lifecycle
transitions to Infrequent Access or Archive storage. An optional module-managed security
group opens NFS (TCP 2049) to the supplied source security groups and CIDR blocks, and a
file system policy denying non-TLS access is attached by default. The security group has
no egress rule by default, since mount targets only ever respond to inbound NFS requests;
set `egress_cidr_blocks` explicitly if outbound rules are required.

## Usage

```hcl
module "shared_state" {
  source = "git::https://github.com/chandan-itz-me/aws-iac.git//modules/storage/efs?ref=v1.0.0"

  name   = "prod-shared-state"
  vpc_id = module.vpc.vpc_id

  allowed_security_group_ids = [module.app_sg.id]

  mount_targets = {
    a = { subnet_id = module.vpc_subnets.private_subnet_ids["a"] }
    b = { subnet_id = module.vpc_subnets.private_subnet_ids["b"] }
  }

  access_points = {
    uploads = {
      posix_user = {
        uid = 1000
        gid = 1000
      }
      root_directory = {
        path = "/uploads"
        creation_info = {
          owner_uid   = 1000
          owner_gid   = 1000
          permissions = "0755"
        }
      }
    }
  }

  transition_to_ia = "AFTER_30_DAYS"

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Purpose

Creates an encrypted EFS file system, lifecycle policy, mount targets, optional access
points, security group rules, backup policy, and a file-system policy denying non-TLS
access by default.

## Prerequisites and permissions

Provide a VPC and one subnet per desired AZ. The deployer needs EFS, EC2 security-group,
network-interface, Backup, KMS, and tagging permissions as enabled. Clients need NFS
TCP 2049 access from approved security groups or CIDRs.

## Implementation steps and configuration

Set performance/throughput mode, encryption/KMS, lifecycle transitions, mount-target
map, access points, and backup policy. Prefer source security groups over broad CIDRs,
TLS mounts, multiple AZs, and access points with explicit POSIX ownership. Provisioned
throughput requires its matching mode. Empty mount/access-point maps create no child
resources.

## Composition and outputs

Pass `module.vpc.vpc_id`, private subnet IDs, and workload SG IDs. Use file-system ID,
ARN/DNS name, mount-target IPs, access-point IDs/ARNs, and created SG ID in EC2, ECS,
Lambda, or Kubernetes mounts.

## Operations

Plan/apply and mount from a test client. Drain clients before destroy and retain data
according to backup policy. Pin tags and review throughput/lifecycle changes. Troubleshoot
NFS ingress, DNS, AZ/subnet availability, KMS/file-system policy, POSIX ownership, and
mount-target deletion dependencies.

`terraform-docs` generates the variable/output tables in CI.
<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
