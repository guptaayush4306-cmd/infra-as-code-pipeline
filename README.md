CloudShop | Terraform and ECS deployment pipeline

CloudShop is a FastAPI service deployed on AWS Fargate in Mumbai. Terraform manages three environments. GitHub Actions builds the Docker image, runs tests and updates ECS. Production requires manual approval.

Demonstrated results

Test

Result

Evidence

Pull request deployment

Staging passed after adding a container readiness loop

Run 9

Release

Dev and production returned the same version, 3a49de4, and healthy status

Run 10

Staging rollback

ECS restored revision 2 with two running tasks. The API returned version 92d8fcf

Failure simulation

Scaling

Application Auto Scaling successfully changed desired capacity from 2 to 3 and back to 2

See the timeline below

AWS architecture

Each environment uses a VPC spanning two availability zones. The public load balancer forwards requests to private tasks. Security groups restrict inbound application traffic to the load balancer.

flowchart TD
    Client[API client] -->|HTTP 80| ALB[Public Application Load Balancer]
    ALB --> TG[Target group]
    TG -->|8000| A[Private Fargate task in AZ A]
    TG -->|8000| B[Private Fargate task in AZ B]
    A --> NAT[NAT gateway]
    B --> NAT
    NAT --> IGW[Internet gateway]
    IGW --> AWS[ECR and AWS public endpoints]
    A --> Logs[CloudWatch Logs]
    B --> Logs
    CPU[ECS CPU metric] --> Scaling[Target tracking]
    Scaling --> Service[ECS service desired count]
    Service -.-> A
    Service -.-> B

The lab uses HTTP and a shared NAT gateway per VPC. For a customer-facing deployment, configure HTTPS and evaluate per-zone egress redundancy.

Delivery workflow

flowchart TD
    Event[GitHub event] --> Checks[Terraform validation, TFLint and pytest]
    Checks --> Build[Build Docker image and check readiness]
    Build --> Artifact[Save tested image]
    Artifact --> Trigger{Event}
    Trigger -->|Owner PR within repository| Staging[Staging]
    Trigger -->|Main push or manual main run| Dev[Development]
    Dev -->|Main push only| Approval{Production approval}
    Approval -->|Approved| Prod[Production]
    Approval -->|Rejected| Stop[Stop release]
    Staging --> Verify[Check ECS revision, health and version]
    Prod --> Verify
    Verify -->|Failed| Restore[Restore previous task definition]

Each deployment uses GitHub OIDC to assume its AWS role, publishes the tested image to ECR with a commit SHA tag and registers a new ECS task definition. Development also runs deployment checks. A merge starts a fresh build. Dev and production share that run's artifact. Staging uses the earlier PR build.

Repository guide

Path

Responsibility

app/

FastAPI, Dockerfile and tests

bootstrap/

S3 state bucket and DynamoDB locking

terraform/environments/

Workspace-specific variable files

terraform/modules/networking/

Subnets, routes, internet and NAT gateways

terraform/modules/security/

IAM, OIDC and security groups

terraform/modules/ecr/

Container repositories and lifecycle policies

terraform/modules/compute/

Load balancer, ECS and Auto Scaling

terraform/modules/monitoring/

CloudWatch log configuration

.github/workflows/ci-cd.yml

Tests, delivery and rollback

Run locally

Commands use Fish shell from the repository root. Install Python 3.12, Docker, AWS CLI, Terraform, TFLint, curl and jq.

cd app
python3 -m venv .venv
source .venv/bin/activate.fish
python -m pip install -r requirements-dev.txt
python -m pytest -v
docker build -t cloudshop:local .
docker run --rm -d --name cloudshop-local -p 127.0.0.1:8002:8000 cloudshop:local
curl -fsS --retry 8 --retry-connrefused http://127.0.0.1:8002/health
docker stop cloudshop-local
cd ..

Provision or reproduce

Verify the AWS account with aws sts get-caller-identity. For a fork, replace account IDs, role names, repository identity, region and hardcoded dev URL in the workflow and Terraform configuration. Ensure the GitHub OIDC provider exists and the IAM trust conditions match the repository and deployment environment.

For a fresh account, initialize, plan and apply the bootstrap configuration first. Protect the bootstrap state. Configure the root backend to use the resulting S3 bucket and lock table. The current backend emits a DynamoDB deprecation warning. Coordinate a lock migration across clients before removing the table.

From the repository root, run the checks below. Use matching workspace and variable file names for dev, staging and prod.

cd terraform
terraform init
terraform workspace list
# On first setup only, create a missing workspace with terraform workspace new staging
terraform workspace select staging
terraform workspace show
terraform fmt -check -recursive
terraform validate
tflint --init
tflint --recursive

For a new environment only, bootstrap the ECR module before ECS needs its first image. Review each plan before applying. Skip this step if the repository and tag already exist.

terraform plan -var-file=environments/staging.tfvars -target=module.ecr -out=seed.tfplan
terraform apply seed.tfplan
set REPO (terraform output -raw ecr_repository_url)
set REGISTRY (string split / $REPO)[1]
aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin $REGISTRY
docker build --platform linux/amd64 -t $REPO:v1 ../app
docker push $REPO:v1

Confirm the image tag matches the environment configuration. Plan the full environment, review resources and costs, then apply. Keep saved plans and state out of Git.

terraform plan -var-file=environments/staging.tfvars -out=staging.tfplan
terraform apply staging.tfplan
set URL (terraform output -raw application_url)
curl -fsS "$URL/health"
curl -fsS "$URL/version"
curl -fsS "$URL/products"

Set the repository variable AWS_ROLE_ARN for dev. Create GitHub environments staging and production with variables AWS_ROLE_ARN, ECS_CLUSTER, ECS_SERVICE, ECR_REPOSITORY, CONTAINER_NAME and APP_URL. Use the matching Terraform outputs and ECS container name. The production Terraform workspace is prod. Restrict production to main and configure required reviewers. Allow staging PR merge refs and main. Review workflow changes before allowing AWS access.

Scaling evidence

17 December 2026, IST. The benchmark showed about 4.15% average CPU, below the normal 60% target. To exercise the policy, the staging target was temporarily lowered to 3% and the maximum capped at three. The normal target and maximum of six were then restored. Minimum capacity stayed at two.

Time

Application Auto Scaling activity

Result

15:13:45

Set desired count to 3

Successful

17:06:01

Set desired count to 2

Successful

These events demonstrate policy-driven changes to desired capacity. They do not establish throughput limits, peak running task count or scale-in latency.

Operations and rollback

Use the following read-only checks for staging. Replace both service and cluster names when investigating a different environment.

aws ecs describe-services --region ap-south-1 --cluster cloudshop-staging-cluster --services cloudshop-staging-service --query 'services[0].{Desired:desiredCount,Running:runningCount,Pending:pendingCount,Deployments:deployments[*].[status,taskDefinition,rolloutState]}'
aws logs tail /ecs/cloudshop-staging --region ap-south-1 --since 5m
aws application-autoscaling describe-scaling-activities --service-namespace ecs --resource-id service/cloudshop-staging-cluster/cloudshop-staging-service --region ap-south-1 --max-items 5

Record the current primary revision, version and running count before deployment. Inspect the failed Actions step, ECS events, target health and container logs.

If verification fails, the workflow attempts to restore the prior task definition. Avoid concurrent releases. If another revision has become active, investigate ownership before changing it.

Confirm the previous revision is primary and completed, running equals desired, and both health and version match the baseline. If automatic recovery fails, select the last verified task revision in ECS and update the affected service after confirming the environment.

In the staging simulation, failure began at 13:32:14 IST and ECS reported steady state at 13:35:17. Estimated recovery was 183 seconds, within five minutes and above the 60-second goal. The original automated verification returned false. Subsequent ECS and API checks confirmed recovery. Retest the retry fix in a separate staging-only failure simulation before marking it verified. The simulation exercised workflow rollback, not the native ECS circuit breaker.

Monthly cost model

Illustrative Mumbai baseline for all three environments at 730 hours/month, Linux x86 on demand. Assumes two tasks per service, 0.25 vCPU and 0.5 GB per dev/staging task, 0.5 vCPU and 1 GB per prod task, and three public IPv4 addresses per environment.

Component

Calculation in USD

Monthly USD

NAT gateways

3 × 730 × 0.056

122.64

Application Load Balancers

3 × 730 × 0.0239

52.34

Fargate

730 × (2 × 0.04656 + 4 × 0.00511)

82.90

Public IPv4

9 × 730 × 0.005

32.85

Estimated baseline



290.73

Add traffic, NAT processing, load balancer capacity units, extra tasks, storage, logging, monitoring and tax. Credits and discounts are excluded. Check AWS Pricing Calculator and Cost Explorer before budgeting. Rate references: NAT, ALB, Fargate, IPv4.

Lab cleanup

Save evidence, stop new deployments and confirm no consumers depend on the environment. From the Terraform root, select one workspace and review a destroy plan before taking action.

terraform workspace select staging
terraform workspace show
terraform plan -destroy -var-file=environments/staging.tfvars -out=staging-destroy.tfplan

Only when ready to remove staging, apply the reviewed plan with terraform apply staging-destroy.tfplan. Check ECR retention and back up required images before removing repositories. Repeat separately with matching files for other retired workspaces. Verify NAT gateways, Elastic IPs, load balancers and tasks are gone. Preserve backend state and locking resources while any workspace depends on them.