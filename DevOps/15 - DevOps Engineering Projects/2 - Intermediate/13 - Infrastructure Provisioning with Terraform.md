# Infrastructure Provisioning with Terraform

*DevOps Engineering Projects › intermediate*

Source: https://algorithmxlr8.io/devops/engineering/home/projects/devops-engineering-project-infrastructure-provisioning-with-terraform

Imagine you built the three tier architecture from the earlier project by clicking through the AWS console. It works. Now imagine you need a second identical copy for a staging environment. You either remember every single click perfectly or you write it all down by hand. A single missed setting between the two environments becomes a bug nobody can explain.

Terraform solves this by describing your infrastructure as code instead of a sequence of clicks. The same file that built your first environment can build a second one exactly the same way. Every setting lives in a file you can read review and reuse instead of trapped inside your own memory of what you clicked.

In this project you will provision real AWS infrastructure using Terraform from scratch. You will see it detect a change made outside of Terraform and reconcile it. You will organize your code into a reusable module and use that same module for two separate environments. Every command is explained before you run it.

![A Terraform config file becomes real AWS resources the instant terraform apply runs](../images/devops-engineering-project-infrastructure-provisioning-with-terraform/1787141678945-596649375.png)

*Infrastructure now lives as a file instead of a memory of console clicks.*

---

## 1. What You Will Build

> 💡 **Overview**
> 
> Real AWS infrastructure defined entirely as Terraform code. A reusable module used for two separate environments. Remote state with locking. Drift detection proven with a real manual change.- Write AWS infrastructure as Terraform configuration files
> - Understand exactly what init plan and apply each do
> - Use variables instead of hardcoding values
> - Surface important values with outputs
> - Update infrastructure safely by changing code
> - Detect drift when someone changes a resource by hand
> - Organize code into a reusable module
> - Use the same module for two separate environments
> - Move state into a remote S3 backend with locking
> - Destroy an entire environment safely with one command
> 

---

## 2. Prerequisites

- An AWS account with permission to create VPCs EC2 instances and S3 buckets
- The AWS CLI installed and configured with valid credentials
- Basic comfort with a terminal
- Familiarity with VPCs and EC2 helps a lot. The AWS 3-Tier Web Application project covers exactly these concepts hands on
- About 90 to 120 minutes of free time to go through every step without rushing

---

## 3. Concepts You Should Know First

This section explains every idea this project depends on in plain language before you write a single line of Terraform. If you already use Terraform every day feel free to skip ahead to the architecture section.

### 3.1 What Is Infrastructure as Code

Infrastructure as code means describing servers networks and other resources in a plain text file instead of clicking through a console by hand. That file can be reviewed shared and reused the exact same way application code already is.

This is not unique to Terraform. AWS CloudFormation and Pulumi solve the exact same problem with different syntax. Terraform's advantage is supporting many providers at once through one consistent language rather than being locked to a single cloud.

Terraform is not owned by any single cloud vendor either. This matters if a company ever needs to run infrastructure across more than one provider using the exact same tool and workflow for both.

### 3.2 What Is Terraform

Terraform is a tool that reads a set of configuration files and creates updates or deletes real cloud resources to match exactly what those files describe. It supports AWS and dozens of other providers through the same consistent workflow.

Terraform files use a language called HCL short for HashiCorp Configuration Language. It is designed to be readable by a human while still being structured enough for a program to parse reliably.

### 3.3 What Is a Provider

A provider is a plugin that teaches Terraform how to talk to one specific platform. The AWS provider knows how to create a VPC or an EC2 instance. A different provider would know how to do the same for a different cloud entirely.

A single configuration can use more than one provider at once. AWS alongside Cloudflare for DNS is one example. Each block simply declares which provider it belongs to.

This project only ever uses one provider block for AWS. Keep this multi provider capability in mind for a later project that touches more than one platform at once.

### 3.4 What Is a Resource Block

A resource block is the core building unit of a Terraform file. Each one describes exactly one thing to create such as an EC2 instance or a security group along with every setting that resource needs.

The two labels after the resource keyword matter. The first names the resource type such as aws_vpc and the second is a name you choose yourself used to reference this specific instance elsewhere in your configuration.

The full reference used elsewhere in the file combines both labels as resource_type.name. That is exactly what aws_vpc.main and aws_instance.web looked like in the code blocks throughout this project.

### 3.5 What Is Terraform State

State is a file Terraform keeps that maps every resource in your configuration to the real resource it created in AWS. Without it Terraform would have no way of knowing what already exists versus what still needs to be created.

### 3.6 What Is terraform init

init prepares a working directory for use. It downloads the provider plugins your configuration references and sets up the backend that will store state.

init is safe to run again at any time. It does nothing destructive. It only downloads whatever provider plugins the current configuration references that are not already present locally.

### 3.7 What Is terraform plan

plan compares your configuration against the current state and prints exactly what would change if you applied it without changing anything yet. It is your chance to review a change before it becomes real.

### 3.8 What Is terraform apply

apply makes the changes plan just described. It creates updates or destroys real resources so reality matches your configuration.

### 3.9 What Is a Variable

A variable is a named input a configuration can accept instead of a hardcoded value baked directly into the file. The same configuration file can then produce a small environment or a large one just by changing which variable values are passed in.

A variable can also be marked sensitive. This hides its value from plan and apply output. It is exactly the kind of protection a database password passed as a variable should always have.

A sensitive variable still gets written into the state file in plain form. Remote state itself still needs proper access controls even when every sensitive value is marked correctly in the configuration.

### 3.10 What Is an Output

An output surfaces a value from your infrastructure after apply finishes such as a load balancer's DNS name. Instead of hunting through the AWS console for that value it prints directly in your terminal.

### 3.11 What Is a Module

A module is a self contained folder of Terraform files that can be called and reused from another configuration the same way a function gets called from different places in a program. Writing your VPC setup once as a module means never copying and pasting that same code again.

### 3.12 What Is Remote State

Remote state stores the state file somewhere shared like an S3 bucket instead of on one person's own laptop. A team working on the same infrastructure all read and write the same shared state instead of everyone holding a different local copy.

A remote backend like S3 also protects against the state file simply being lost. This happens more often than expected when state only ever lived on one person's laptop that later gets wiped or replaced.

Enabling S3 bucket versioning on the state bucket adds one more layer of protection. It lets you recover a previous version of the state file if a bad apply or a bug ever corrupts the current one.

### 3.13 What Is State Locking

State locking prevents two people from running apply against the same infrastructure at the exact same time. Whoever starts first holds a lock. Everyone else waits until that lock is released. This prevents two conflicting changes from corrupting the state file.

### 3.14 What Is Drift

Drift happens when a resource gets changed outside of Terraform most commonly through the console by hand. Terraform's own record no longer matches reality until the next plan or apply notices and reports the difference.

### 3.15 What Is terraform destroy

destroy reads the current state and deletes every resource Terraform is tracking. It is the exact reverse of apply and the fastest reliable way to tear down an entire environment cleanly.

> **Destroy Has No Undo**
> 
> There is no confirmation step beyond the yes prompt and no way to recover deleted resources afterward. Running destroy against the wrong environment by mistake is one of the most common real world Terraform incidents.

### 3.16 What Is Sudo

Installing Terraform itself and connecting to any resource it creates still needs administrator rights on your own machine or the servers involved. sudo stands for superuser do. It temporarily runs a single command with full administrator rights after checking your password.

### 3.17 What Is a Data Source

A data source reads information about an existing resource Terraform did not create itself such as the latest available AMI ID. It never creates or changes anything. It only looks up a value your configuration can then reference.

A common beginner mistake is confusing a data source with a resource block since both start with a similar looking syntax. The keyword at the very front (data versus resource) is the only difference and it changes everything about what Terraform does with that block.

### 3.18 What Is terraform fmt

fmt automatically rewrites a configuration file into Terraform's own standard formatting style. Running it before every commit keeps every file in a shared project looking consistent regardless of who wrote it.

Many teams wire fmt and validate into a pre commit hook so a badly formatted file never even reaches a pull request in the first place. This catches the issue before a reviewer's time is spent on it.

### 3.19 What Is a Terraform Workspace

A workspace lets one single configuration maintain more than one separate state file commonly one per environment. It is a lighter weight alternative to the module based multi environment pattern this project builds by hand.

Workspaces share the exact same backend configuration and the exact same variable definitions across every environment. This is both their biggest convenience and their biggest limitation. Two environments that need different variable values still need those passed in separately at apply time.

---

## 4. Architecture Overview

> 💡 **Overview**
> 
> Terraform reads your configuration files and compares them against its state file. terraform plan shows exactly what would change. terraform apply then makes those changes for real and updates the state file to match. From that point forward every future plan compares against this same updated record.

![init prepares the working directory then plan shows the intended changes before apply makes them real and updates state](../images/devops-engineering-project-infrastructure-provisioning-with-terraform/1787141679243-699411128.png)

*This three step cycle is the entire Terraform workflow used throughout this project.*

### 4.1 Why Declarative Beats a Manual Script

A script written to create infrastructure describes a sequence of steps. Running it twice can fail the second time since the resources already exist. Terraform's configuration instead describes a desired end state. Running apply twice in a row the second time simply reports no changes needed. The real infrastructure already matches what the file describes.

| Manual Console Clicks | Terraform Configuration |
|---|---|
| No record of exactly what was clicked | Every setting lives in a reviewable file |
| Recreating an environment means remembering every step | Recreating an environment means running apply again |
| Nothing to compare current state against | plan shows an exact diff before anything changes |
| Cleanup means manually finding every resource | destroy removes everything Terraform created |

### 4.2 How Terraform Decides What Changes to Make

Every plan and apply follows the same comparison. Terraform reads your configuration files. It reads the current state file. It compares the two and produces a list of resources to create update or leave alone.

![Terraform compares your configuration against its state file and only reports a change when the two truly differ](../images/devops-engineering-project-infrastructure-provisioning-with-terraform/1787141679387-127438670.png)

*This comparison is what plan shows you before apply ever touches real infrastructure.*

### 4.3 Why terraform plan Never Changes Anything

plan is entirely read only by design. It calls out to AWS to check the real current status of every resource but it never issues a create update or delete call itself. This is exactly what makes it safe to run as often as you want even many times a day with zero risk to real infrastructure.

---

## 5. Step by Step Implementation

### Step 1: Install Terraform

```bash
curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform -y
```

This installs Terraform through HashiCorp's own official apt repository rather than a generic package manager. This keeps you on a version HashiCorp actively supports and patches.

A Mac or Windows user would use Homebrew or Chocolatey instead. Both are documented directly on Terraform's own official install page for whichever operating system you use day to day.

> 💡 **Verify**
> 
> Run terraform -v. It should print a version number confirming the install succeeded.

### Step 2: Configure AWS Credentials

Terraform reads the exact same credentials the AWS CLI already uses.

This means every safeguard you already trust for the AWS CLI (IAM permissions MFA and credential rotation) applies identically to everything Terraform does on your behalf.

```bash
aws configure
```

> 💡 **Verify**
> 
> aws sts get-caller-identity should print your AWS account ID and user. This confirms Terraform will have valid credentials to work with.

### Step 3: Create a Working Directory

```bash
mkdir ~/terraform-project && cd ~/terraform-project
nano provider.tf
```

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}
```

This file tells Terraform which provider to use and which AWS region it should create resources in.

The version constraint ~> 5.0 allows any 5.x release but blocks an unexpected jump to a future 6.0 release that might change behavior in ways this project's code does not account for.

> **Pin Versions in a Team Setting**
> 
> A shared project should always commit an exact provider version lock through a .terraform.lock.hcl file generated automatically by init. This way every team member's apply uses the identical provider version rather than whatever happens to be newest on their own machine.

### Step 4: Run terraform init

```bash
terraform init
```

> 💡 **Verify**
> 
> The output should end with Terraform has been successfully initialized. A new .terraform folder should appear containing the downloaded AWS provider.

### Step 5: Write Your First Resource

```bash
nano main.tf
```

```hcl
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "terraform-vpc"
  }
}
```

This single block describes exactly one VPC. It ties back to the resource block concept from section 3.4.

### Step 6: Run terraform plan

```bash
terraform plan
```

> 💡 **Verify**
> 
> The output should show a plan to add 1 resource. It lists the exact aws_vpc.main resource about to be created.

![plan compares the config against state and marks each resource as needing to be created updated or left untouched](../images/devops-engineering-project-infrastructure-provisioning-with-terraform/1787141679467-638429784.png)

*This is exactly what the plus sign in the plan output above just showed you.*

### Step 7: Run terraform apply

```bash
terraform apply
```

Terraform prints the same plan again and asks for confirmation before touching anything real.

```text
Enter a value: yes
```

> 💡 **Verify**
> 
> The output should end with Apply complete Resources: 1 added. Confirm the VPC now exists in the AWS console too.

### Step 8: Inspect the State File

```bash
cat terraform.tfstate
```

This file is what section 3.5 covers directly. It maps aws_vpc.main from your configuration to the real VPC ID AWS assigned it.

> **Never Edit This By Hand**
> 
> Editing terraform.tfstate directly can desynchronize Terraform's understanding of reality in ways that are hard to recover from. Every change should flow through apply and never a manual edit to this file.

### Step 9: Add Variables Instead of Hardcoded Values

```bash
nano variables.tf
```

```hcl
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "environment" {
  description = "Environment name"
  type        = string
}
```

Update main.tf to reference the variable instead of a hardcoded value.

```hcl
resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr

  tags = {
    Name = "${var.environment}-vpc"
  }
}
```

```bash
terraform plan -var="environment=staging"
```

### Step 10: Add Outputs

```bash
nano outputs.tf
```

```hcl
output "vpc_id" {
  value = aws_vpc.main.id
}
```

```bash
terraform apply -var="environment=staging"
```

> 💡 **Verify**
> 
> The apply output should now print vpc_id followed by the real VPC ID directly in your terminal.

### Step 11: Add Subnets a Security Group and an EC2 Instance

```hcl
resource "aws_subnet" "public" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "${var.environment}-public-subnet"
  }
}

resource "aws_security_group" "web" {
  name   = "${var.environment}-web-sg"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "web" {
  ami                    = "ami-0c55b159cbfafe1f0"
  instance_type          = "t2.micro"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.web.id]

  tags = {
    Name = "${var.environment}-web"
  }
}
```

```bash
terraform apply -var="environment=staging"
```

Notice subnet_id and vpc_security_group_ids reference other resources directly by name rather than a hardcoded ID. Terraform automatically figures out the correct order to create them in based purely on these references.

This automatic ordering is called an implicit dependency. Terraform builds a full dependency graph from every reference in your configuration and only ever creates a resource once everything it depends on already exists.

An explicit depends_on argument exists for the rare case where one resource depends on another but no direct attribute reference connects them in the configuration itself.

### Step 12: Update Infrastructure by Changing Code

Change the instance type in main.tf from t2.micro to t2.small then run plan again.

```bash
terraform plan -var="environment=staging"
```

> 💡 **Verify**
> 
> The plan should show aws_instance.web being modified in place rather than destroyed and recreated. This confirms an instance type change does not require replacing the whole resource.

### Step 13: See Terraform Detect a Manual Change

Go into the AWS console and manually add a tag to the VPC that Terraform does not know about. Then run plan again.

```bash
terraform plan -var="environment=staging"
```

![A manual console change makes state no longer match reality and the next plan reports the difference as drift](../images/devops-engineering-project-infrastructure-provisioning-with-terraform/1787141679659-756415124.png)

*This is exactly what section 3.14 means by drift.*

> 💡 **Verify**
> 
> Terraform should report a change is needed to bring the VPC's tags back in line with what your configuration specifies.

### Step 14: Reconcile the Drift

You have two honest choices here. Run apply to overwrite the manual change back to what the code says. Or update the code itself to match what you want going forward.

```bash
terraform apply -var="environment=staging"
```

Running apply is almost always the right choice. Letting manual changes silently persist defeats the entire reason for using Terraform in the first place.

The rare exception is when the manual change reveals your code itself was wrong. One example is someone correctly widening a security group rule that your configuration had accidentally left too narrow. In that case update the code to match reality instead of reverting it.

### Step 15: Organize Code Into a Reusable Module

```bash
mkdir -p modules/network
mv main.tf modules/network/
mv variables.tf modules/network/
mv outputs.tf modules/network/
```

Every file that was previously read directly from your root directory now lives one level deeper inside modules/network. The module block you write next is what tells Terraform to go find and use them from there.

Create a new root main.tf that calls this module instead of defining resources directly.

```hcl
module "network" {
  source      = "./modules/network"
  environment = "staging"
}
```

```bash
terraform init
terraform plan
```

### Step 16: Use the Same Module for a Second Environment

```hcl
module "network_staging" {
  source      = "./modules/network"
  environment = "staging"
}

module "network_production" {
  source      = "./modules/network"
  environment = "production"
}
```

![The exact same module produces two independent environments that stay consistent because they share one source of truth](../images/devops-engineering-project-infrastructure-provisioning-with-terraform/1787141679559-939645940.png)

*This is exactly what section 3.11 means by a reusable module.*

> 💡 **Verify**
> 
> terraform plan should show two completely separate VPCs about to be created. One tagged staging and one tagged production both from the exact same module code.

### Step 17: Set Up Remote State in S3

Create an S3 bucket dedicated to holding Terraform's state file. This ties back to the concept from section 3.12.

```bash
aws s3 mb s3://your-unique-terraform-state-bucket
```

```hcl
terraform {
  backend "s3" {
    bucket = "your-unique-terraform-state-bucket"
    key    = "terraform.tfstate"
    region = "us-east-1"
  }
}
```

```bash
terraform init
```

> 💡 **Verify**
> 
> Terraform should ask to migrate your existing local state into the new S3 backend. Confirm yes then check the bucket directly to see the state file now living there.

### Step 18: Add State Locking With DynamoDB

Create a small DynamoDB table dedicated purely to holding locks. This ties back to the concept from section 3.13.

```bash
aws dynamodb create-table \
  --table-name terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST
```

```hcl
  backend "s3" {
    bucket         = "your-unique-terraform-state-bucket"
    key            = "terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
  }
```

```bash
terraform init
```

![A second engineer trying to apply while a lock is already held has to wait until the first apply finishes and releases it](../images/devops-engineering-project-infrastructure-provisioning-with-terraform/1787141679608-767247986.png)

*This is exactly what dynamodb_table just enabled for this project.*

### Step 19: Import an Existing Resource

Sometimes a resource already exists outside Terraform and needs to be brought under its management without recreating it.

```bash
terraform import aws_vpc.existing vpc-0123456789abcdef0
```

This links an already existing VPC to a resource block you write matching its real settings without ever deleting or recreating the original resource.

> **Import Does Not Write Config For You**
> 
> Older Terraform versions required writing the resource block by hand before importing. Newer versions can generate a starting block automatically with the -generate-config-out flag. Reviewing and cleaning up that generated code is still expected.

### Step 20: Destroy an Environment

Tear down everything Terraform created for one environment with a single command. This ties back to the concept from section 3.15.

```bash
terraform destroy -var="environment=staging"
```

![destroy reads the current state and removes every resource Terraform is tracking leaving the state file empty](../images/devops-engineering-project-infrastructure-provisioning-with-terraform/1787141679709-925186623.png)

*This is the fastest reliable way to fully tear down an entire environment.*

> 💡 **Verify**
> 
> Confirm yes when prompted then check the AWS console. Every resource that environment created should now be gone.

### Step 21: Format and Validate Configuration

Run these two commands before every commit. This ties back to the concept from section 3.18.

```bash
terraform fmt
terraform validate
```

> 💡 **Verify**
> 
> fmt should rewrite any inconsistently indented file automatically. validate should print Success confirming every file is syntactically correct.

### Step 22: Look Up a Value With a Data Source

Use a data source to always fetch the latest Ubuntu AMI instead of hardcoding an AMI ID that eventually goes stale. This ties back to the concept from section 3.17.

```hcl
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}
```

Reference this in the instance resource instead of a hardcoded AMI string.

```hcl
resource "aws_instance" "web" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t2.micro"
}
```

### Step 23: Add a Terraform Workspace

Create a lightweight alternative environment using a workspace instead of a second module call. This ties back to the concept from section 3.19.

```bash
terraform workspace new production
terraform workspace list
```

> 💡 **Verify**
> 
> The workspace list should show both default and production. An asterisk should mark production as the currently active one.

Each workspace maintains its own separate state file automatically. The exact same configuration can now safely manage two environments without a single line of code duplicated.

### Step 24: Use terraform show to Inspect Resources

Read the full details of any resource state is currently tracking without opening the AWS console at all.

```bash
terraform show
```

> 💡 **Verify**
> 
> This should print every attribute of every resource currently in state including values AWS itself generated like the real VPC ID.

### Step 25: Taint a Resource for Forced Recreation

Sometimes a resource is technically fine according to Terraform but broken in some way state cannot detect such as a corrupted disk. Marking it for replacement forces a fresh one on the next apply.

The older terraform taint command did the same thing as a separate step before apply. The -replace flag on apply itself is the current recommended approach since it keeps the intent and the actual change together in one command.

```bash
terraform apply -replace="aws_instance.web"
```

> 💡 **Verify**
> 
> The plan shown should mark aws_instance.web specifically for destroy and recreate while leaving every other resource completely untouched.

---

## 6. Testing the Full Setup

Run through this checklist once with a fresh apply from scratch rather than only trusting a setup that has been modified incrementally throughout the project. A stale intermediate state can hide a real problem.

Before calling this project done run through every check below in order. This is exactly how a real Terraform workflow gets verified before it is trusted for production infrastructure.

![Writing config running init plan and apply produces real infrastructure with a state file tracking every piece of it](../images/devops-engineering-project-infrastructure-provisioning-with-terraform/1787141679761-477455657.png)

*Every piece built across this project chained together into one working workflow.*

- terraform init completes with no errors
- terraform plan clearly shows what will change before anything is touched
- terraform apply creates real resources visible in the AWS console
- A manual console change is correctly detected as drift on the next plan
- The same module produces two independent environments correctly
- State lives in S3 instead of only on your own laptop
- A second terminal session is blocked from applying while a lock is held
- terraform destroy removes every resource for an environment cleanly

```bash
terraform state list
```

> 💡 **Verify**
> 
> This should list every resource Terraform is currently tracking. This confirms state and reality are in sync.

---

## 7. Troubleshooting Common Issues

Terraform's own error messages are usually specific enough to point directly at the broken line and the real reason it failed. Read the full error text before searching anywhere else.

1. terraform init fails to download the AWS provider. Check your internet connection and confirm the required_providers block in provider.tf has no typos in the source field.
2. terraform apply fails with an authentication error. Run aws sts get-caller-identity first to confirm your AWS CLI credentials are valid before assuming Terraform itself is broken.
3. plan shows a resource being destroyed and recreated when only a small property changed. Some properties like an EC2 instance's AMI cannot be updated in place and force a replacement. This is expected AWS behavior and not a Terraform bug.
4. State file conflicts between two team members. This exact problem is what remote state with locking from steps 17 and 18 solves. If you skipped those steps go back and add them before working as a team.
5. terraform import succeeds but the next plan still shows changes. The resource block you wrote needs to match the real resource's actual settings closely. Adjust your configuration to match what import revealed rather than assuming it is done automatically.
6. Accidentally ran destroy against the wrong environment. Always double check the -var flag or workspace before running destroy. There is no undo once real resources are deleted.

---

## 8. Cleaning Up

Destroy every environment created during this project.

```bash
terraform destroy -var="environment=staging"
terraform destroy -var="environment=production"
```

> **Remote State Cleanup**
> 
> After destroying every environment also manually delete the S3 bucket and DynamoDB table created in steps 17 and 18 if you no longer need them. Terraform does not manage its own backend resources by default.

> **Confirm the Full Account**
> 
> Run terraform state list one final time in every workspace and module before considering cleanup complete. An empty state file after destroy is the clearest possible confirmation nothing was left behind.

---

## 9. What You Learned

Every concept in this project (state variables modules and remote backends) reappears directly in the Multi-Environment DevOps Setup project later in this same catalog.

This project replaced manual console work with a fully reviewable and repeatable workflow.

- Why describing infrastructure as code beats a sequence of manual clicks
- How init plan and apply work together as one safe workflow
- How variables and outputs make configuration reusable and readable
- How to update infrastructure safely by changing code instead of clicking
- How Terraform detects and helps reconcile drift from manual changes
- How to organize code into a module and reuse it across environments
- Why remote state with locking matters the moment more than one person touches the same infrastructure
- How to safely destroy an entire environment with one command

---

## 10. Next Steps

Once this feels comfortable push yourself a little further with these natural follow ups.

- Recreate the exact same three tier architecture from the AWS 3-Tier Web Application project entirely in Terraform
- Add Terraform workspaces as an alternative way to manage multiple environments
- Run terraform plan automatically inside a CI pipeline before every apply
- Explore Terraform Cloud for managed remote state and team collaboration features
