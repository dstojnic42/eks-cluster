# AWS EKS Cluster Infrastructure

This project provisions a highly available Amazon EKS cluster with complete VPC networking, IAM roles, and node group setup. It’s designed for production-grade environments where isolation, scalability, and security are key priorities.

---

## Overview

The infrastructure includes:

### Networking Layer

- **VPC** with custom CIDR block  
- **Internet Gateway (IGW)** for public subnet internet access  
- **3 NAT Gateways**, each with a dedicated **Elastic IP (EIP)** for private subnet outbound traffic  
- **3 Public Subnets** for load balancers and public-facing components  
- **3 Private Subnets** for worker nodes and internal workloads  
- **3 Public Route Tables** with default routes through the IGW  
- **3 Private Route Tables** with routes through the corresponding NAT Gateways  
- **Subnet associations** for both private and public subnets  

This structure enables multi-AZ deployment, fault tolerance, and clear separation between public and private resources.

---

### EKS Layer

- **EKS Cluster Role**  
  - Minimal IAM permissions to manage cluster operations.  

- **Node Role**  
  - `AmazonEKSWorkerNodePolicy`  
  - `AmazonEC2ContainerRegistryReadOnly`  
  - `AmazonEKS_CNI_Policy`  

- **EKS Cluster**  
  - Deployed into the private subnets for enhanced security.  

- **EKS Managed Node Group**  
  - Worker nodes deployed in private subnets.  
  - IAM role attached for container runtime, ECR access, and CNI networking.  
  - Auto-scaling enabled for node management.  

---

## Deployment


```bash
terraform init
terraform plan
terraform apply
```

---

## Architecture Diagram (Conceptual)

```
                     +---------------------------+
                     |        Internet           |
                     +------------+--------------+
                                  |
                           [Internet Gateway]
                                  |
                   +--------------+--------------+
                   |      Public Subnets (x3)     |
                   |  - ALBs / NLBs               |
                   |  - NAT Gateways (x3)         |
                   +--------------+--------------+
                                  |
                          [Private Routes]
                                  |
                   +--------------+--------------+
                   |     Private Subnets (x3)     |
                   |  - EKS Worker Nodes           |
                   |  - Internal Services          |
                   +------------------------------+
```

---

## Security Considerations

- Private subnets host all critical workloads; only load balancers reside in public subnets.  
- NAT gateways provide outbound-only internet for private workloads.  
- IAM roles adhere to least privilege.  
- Cluster endpoint can be private (recommended for production).  
