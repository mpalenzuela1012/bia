# Infrastructure Rules - BIA Project

## Base Architecture
- **Platform:** ECS with a cluster of EC2 instances
- **Evolution:** Start without ALB → Evolve to include ALB

## Instance Types
- **RDS (Database):** t3.micro
- **EC2 (ECS Cluster) — Scenario 1 and 2:** t3.micro
- **EC2 (ECS Cluster) — Scenario 3 (awsvpc):** t3.small (required because of the ENI limit in awsvpc mode)

## Simplicity Philosophy
- **Target audience:** Students who are learning
- **Approach:** Simplicity over complexity
- **Goal:** Make things easy to understand for people at the beginning of the journey

## Advanced Resources - DO NOT INCLUDE
- **Secrets Manager:** It is a more advanced stage of the learning path
- **Multi-AZ deployments:** Keep the configuration simple
- **Complex Auto Scaling:** Use basic settings

## Availability Zones (Scenario with ALB)
- **Zones used:** Only zone A and zone B of the region
- **ALB:** Configured in the subnets of zone A and zone B
- **EC2 (ECS):** 1 instance in zone A + 1 instance in zone B
- **Reason:** Simplicity for the student, minimum high availability with 2 zones, and lower cost for public IPv4 on the ALB

## Naming Standard

### Default Prefix
- **Prefix:** `bia` (project name)

### ECS Resource Naming
- **Cluster with ALB:** `cluster-bia-alb`
- **Cluster without ALB:** `cluster-bia`
- **Task Definition with ALB:** `task-def-bia-alb` (task-def prefix and -alb suffix)
- **Task Definition without ALB:** `task-def-bia` (task-def prefix)
- **Service:** `service-bia` (without ALB)
- **Service:** `service-bia-alb` (with ALB)

### Container Configuration (Task Definition)
- **Memory Soft Limit:** 400 MB
- **CPU:** 1 vCPU (1024 units)
- **Note:** Set this in the container section, NOT in the Fargate/Task size section

### Deploy Strategy (ECS Service)
- **Type:** Rolling Update
- **Minimum healthy percent:** 50%
- **Maximum percent:** 100%
- **AZ Rebalancing:** Disabled

### Target Group (ALB)
- **Deregistration Delay:** 30 seconds
- **Scenario 2 (with ALB):** `tg-bia-alb` — type instance
- **Scenario 3 (with ALB + Cache):** `tg-bia-app` — type ip (required for awsvpc)

### Security Group Suffixes

#### Scenario 1: Without ALB (Initial)
- **Database (RDS):** `bia-db`
- **EC2 (ECS Cluster):** `bia-web`

#### Scenario 2: With ALB (Evolution)
- **Database (RDS):** `bia-db`
- **Application Load Balancer:** `bia-alb`
- **EC2 (ECS Cluster):** `bia-ec2`

#### Scenario 3: With ALB + Cache (Evolution with Cache)
- **Database (RDS):** `bia-db`
- **Application Load Balancer:** `bia-alb`
- **EC2 (ECS Cluster):** `bia-cluster`
- **Application service (ECS):** `bia-app`
- **Cache service (ECS):** `bia-cache`

## ECS Service Naming (Scenario 3: With ALB + Cache)
- **Cluster:** `cluster-bia-app`
- **Application service:** `service-bia-app`
- **Cache service:** `service-bia-cache`

### Network Mode (Scenario 3)
- **Mode:** `awsvpc` — each task gets its own ENI with a dedicated private IP
- **Impact:** Security Groups are applied directly to the task ENI, not to the EC2 instance
- **EC2 (bia-cluster):** empty inbound — access control is done in the task SGs

### Service Discovery — Cache (Scenario 3)
- **Service:** `service-bia-cache` registered in AWS Cloud Map
- **Access:** `service-bia-app` resolves the cache address through internal DNS (Cloud Map)
- **Benefit:** No need to hardcode the cache IP as an environment variable
- **Possible alternative:** Instead of running the cache as an ECS service, **Amazon ElastiCache** (managed Redis/Memcached) could be used. It offers high availability and automatic management — but it is a more advanced stage of the learning path

## Security Group Rules

### Inbound Rule Description Standard
- **Mandatory format:** the description text is Portuguese and must be written exactly as `"acesso vindo de (nome do security group)"` (meaning "access coming from (security group name)")
- **Example:** `"acesso vindo de bia-dev"`
- **Applies to:** ONLY inbound rules
- **Why the text stays in Portuguese:** the existing security groups already use this text, so new rules must match them. Do not translate the description strings in AWS.

### Database (bia-db)
**Inbound Rules:**
- **Port:** 5432 (PostgreSQL)
- **Sources:** 
  - `bia-dev` → Description: "acesso vindo de bia-dev"
  - `bia-ec2` (when with ALB) → Description: "acesso vindo de bia-ec2"
  - `bia-web` (when without ALB) → Description: "acesso vindo de bia-web"
  - `bia-app` (when with ALB + Cache) → Description: "acesso vindo de bia-app"

### EC2 with ALB (bia-ec2)
**Inbound Rules:**
- **Protocol:** All TCP
- **Source:** `bia-alb` → Description: "acesso vindo de bia-alb"
- **Reason:** Random ports of the ECS Service

### EC2 with ALB + Cache (bia-cluster)
**Inbound Rules:** none — access control is done in the task SGs via awsvpc
**Outbound:** `0.0.0.0/0`

### Application service (bia-app) — Scenario 3
**Inbound Rules:**
- **Port:** 8080
- **Source:** `bia-alb` → Description: "acesso vindo de bia-alb"

### Cache service (bia-cache) — Scenario 3
**Inbound Rules:**
- **Port:** 6379 (Redis)
- **Source:** `bia-app` → Description: "acesso vindo de bia-app"

### Application Load Balancer (bia-alb)
**Inbound Rules:**
- **Port:** 80/443
- **Source:** 0.0.0.0/0 → Description: "acesso público HTTP/HTTPS" (Portuguese for "public HTTP/HTTPS access"; keep the text as is)

## Development EC2 (bia-dev)

### Instance Configuration
- **Name (Tag Name):** `bia-dev`
- **Type:** `t3.micro`
- **AMI:** Amazon Linux 2023 (latest available version)
- **Key Pair:** `bia-dev`
- **Security Group:** `bia-dev`
- **IAM Instance Profile:** `role-acesso-ssm` (mandatory for SSM access)
- **Region:** `us-east-1` (Virginia)
- **Subnet:** zone A (`us-east-1a`)
- **Public IP:** enabled

### User Data
- **Script:** `scripts/user_data_ec2_zona_a.sh`
- **The script installs:**
  - Docker + Docker Compose v2.23.3
  - Git, jq
  - AWS CLI v2
  - Node.js 24.x (LTS) + npm
  - Python 3.11 + uv (for the AWS MCP servers)
  - 4GB swap (128M × 32)
  - Adds `ec2-user` and `ssm-user` to the `docker` group

### Launching via AWS CLI (run-instances) — Mandatory Rules

#### IAM Instance Profile — always attach `role-acesso-ssm`
- **Mandatory** so that the SSM Agent can register the instance and allow `ssm start-session`
- **CLI parameter:** `--iam-instance-profile Name=role-acesso-ssm`
- Without this role, the command `aws ssm start-session --target <id>` returns an instance-not-found error

#### User Data — always pass it as inline base64
- The AWS CLI **does not accept `file://`** for `--user-data` in restricted environments (e.g., MCP/agents)
- **Solution:** Encode the script in base64 and pass the content directly in the parameter
- **Command to generate it:** `base64 -i scripts/user_data_ec2_zona_a.sh | tr -d '\n'`

#### Quantity parameter — use `--count`, NOT `--min-count` / `--max-count`
- The MCP/CLI of this project **does not accept** `--min-count` and `--max-count`
- **Correct:** `--count 1`
- **Wrong:** `--min-count 1 --max-count 1` → causes an immediate validation error

#### Public IP + Subnet — use `--network-interfaces`, NOT a direct combination
- Using `--associate-public-ip-address` together with `--subnet-id` and `--security-group-ids` **causes the error** `InvalidParameterCombination`
- **Mandatory solution:** Pass everything through the `--network-interfaces` parameter:
  ```
  --network-interfaces "DeviceIndex=0,SubnetId=<subnet-id>,Groups=<sg-id>,AssociatePublicIpAddress=true"
  ```
- **Do not use** `--subnet-id`, `--security-group-ids` or `--associate-public-ip-address` as separate parameters when you want a public IP

#### Amazon Linux 2023 AMI — look it up in SSM Parameter Store
- Using `describe-images` with filters can fail or be slow
- **Reliable and fast method:**
  ```
  aws ssm get-parameter \
    --region us-east-1 \
    --name "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64" \
    --query "Parameter.Value"
  ```
- It always returns the latest available AMI in the region without depending on filters

## Database
- **Reuse:** Use the existing database in the infrastructure
- **Do not create:** New RDS resources in the templates
- **Security Group:** Keep `bia-db` ready for connections

### Notes
- The rules follow the principle of least privilege
- Security Groups reference other Security Groups for more flexibility
- The configuration allows the architecture to evolve without major changes
