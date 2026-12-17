# Advanced Terraform: Reusable VPC Module, Remote State and CI

A small Terraform codebase built to practise three habits that matter once more than one person touches the infrastructure:

1. **Modules.** The network is a reusable module with typed, documented inputs and outputs.
2. **Remote state with locking.** State lives in an encrypted S3 bucket, and a DynamoDB table stops two `apply` runs colliding.
3. **CI.** GitHub Actions runs `terraform plan` on every push to `main`, so changes are checked against real AWS before anyone applies them.

## Architecture

```mermaid
flowchart LR
    dev([Engineer]) -->|git push| gh[GitHub]
    gh --> gha["GitHub Actions<br/>init, plan"]
    dev -->|terraform apply| root

    subgraph backend["Remote state backend"]
        s3[("S3: olawale-tf-state-bucket-2026<br/>global/s3/terraform.tfstate<br/>encrypt = true")]
        ddb[("DynamoDB: terraform-state-lock")]
    end

    gha -->|read state| s3
    gha -->|acquire lock| ddb
    root["Root module<br/>main.tf"] -->|state| s3
    root -->|lock| ddb

    subgraph aws["AWS us-east-1"]
        subgraph mod["modules/vpc"]
            vpc[VPC 10.0.0.0/16]
            sn1[Public subnet 10.0.1.0/24<br/>us-east-1a]
            sn2[Public subnet 10.0.2.0/24<br/>us-east-1b]
            igw[Internet Gateway]
            vpc --- sn1
            vpc --- sn2
            vpc --- igw
        end
    end

    root -->|"module my_custom_vpc"| vpc
```

## The module

`modules/vpc` takes every value as an input, so the same code can build a dev VPC and a prod VPC with different CIDRs and AZs.

| Input | Example |
|---|---|
| `vpc_name` | `upwork-client-vpc` (used in every Name tag) |
| `cidr_block` | `10.0.0.0/16` |
| `public_subnet_1_cidr`, `public_subnet_2_cidr` | `10.0.1.0/24`, `10.0.2.0/24` |
| `az_1`, `az_2` | `us-east-1a`, `us-east-1b` |

| Output | |
|---|---|
| `vpc_id` | for security groups, endpoints, and so on |
| `public_subnet_1_id`, `public_subnet_2_id` | for ALBs, ASGs and instances |
| `internet_gateway_id` | for route tables |

Usage:

```hcl
module "my_custom_vpc" {
  source               = "./modules/vpc"
  vpc_name             = "upwork-client-vpc"
  cidr_block           = "10.0.0.0/16"
  public_subnet_1_cidr = "10.0.1.0/24"
  public_subnet_2_cidr = "10.0.2.0/24"
  az_1                 = "us-east-1a"
  az_2                 = "us-east-1b"
}
```

## Remote state

```hcl
backend "s3" {
  bucket         = "olawale-tf-state-bucket-2026"
  key            = "global/s3/terraform.tfstate"
  region         = "us-east-1"
  dynamodb_table = "terraform-state-lock"
  encrypt        = true
}
```

**Why it matters:** local state can't be shared, and it gets lost with the laptop. Without a lock, two people running `apply` at once can corrupt it. With the DynamoDB lock, the second run waits or fails with a lock error instead of overwriting the first.

The bucket and table have to exist before `terraform init`, because a backend can't create itself. A one-off bootstrap:

```bash
aws s3api create-bucket --bucket olawale-tf-state-bucket-2026 --region us-east-1
aws s3api put-bucket-versioning --bucket olawale-tf-state-bucket-2026 \
  --versioning-configuration Status=Enabled
aws dynamodb create-table --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST
```

## CI pipeline

`.github/workflows/terraform-plan.yml` runs on every push to `main`: checkout, set up Terraform 1.5.0, `terraform init` (which connects to the S3 backend), then `terraform plan`. AWS credentials come from repository secrets.

## Run it

```bash
terraform init      # configures the S3 backend
terraform plan
terraform apply
terraform output
terraform destroy   # when finished
```

## Next steps

- **Public routing in the module.** Add a route table (`0.0.0.0/0` to the IGW) and associate both subnets with it. Without that, the subnets aren't actually reachable from the internet.
- **Turn hard-coded values into variables.** Move the root `main.tf` values into `variables.tf` with per-environment `*.tfvars`, and pin `required_version`.
- **Pipeline:** run `fmt -check` and `validate`, plan on pull requests with the plan posted as a comment, and use OIDC instead of static AWS keys.

## Structure

```text
.
├── .github/workflows/terraform-plan.yml   CI: init and plan on push to main
├── main.tf                                backend, provider, module call
└── modules/vpc/
    ├── main.tf                            VPC, 2 public subnets, IGW
    ├── variables.tf                       typed, documented inputs
    └── outputs.tf                         IDs for other stacks
```

## Author

**Olawale Abdulrahman Ojuromi**, Cloud Engineer (AWS and Terraform). [GitHub](https://github.com/syswale)
