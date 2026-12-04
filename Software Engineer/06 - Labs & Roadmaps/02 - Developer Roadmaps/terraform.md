# Terraform

*skill roadmap* · about 90 hours · DevOps

> Step by step guide to learning Terraform in 2026

Source: https://roadmap.algorithmxlr8.io/terraform

Terraform lets you describe cloud infrastructure in code, then create, change and destroy it with a few commands. Servers, networks, databases and DNS records become files you can review, version and reuse instead of settings you click in a console.
This roadmap covers the language, providers, state, modules, workflows and team practices. It uses AWS in examples, but the same ideas work with every provider. OpenTofu is a compatible open source fork, and what you learn applies to both.

## 1. Infrastructure as Code

### Overview *(rec)*

Understand why infrastructure should live in files.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-infrastructure-as-code-iac

- *article*: [Infrastructure as code](https://en.wikipedia.org/wiki/Infrastructure_as_code)
- *official*: [Terraform documentation](https://developer.hashicorp.com/terraform/docs)

### Declarative vs imperative

You describe the end state and the tool works out the steps.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-declarative-vs-imperative

### Benefits

Repeatable environments, peer review, history and fewer manual mistakes.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-benefits-of-iac

### Immutable infrastructure

Replace servers instead of patching them in place.

### Configuration vs provisioning

Terraform creates resources while tools like Ansible configure what runs on them.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-vs-ansible

## 2. Install and Setup

### Overview *(rec)*

Get Terraform running and connected to a cloud.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-what-is-terraform

- *official*: [Install Terraform](https://developer.hashicorp.com/terraform/install)

### Terraform CLI *(rec)*

Install the binary and learn init, plan, apply and destroy.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-workflow

### OpenTofu *(alt)*

The open source compatible fork with the same core commands.

- *official*: [OpenTofu](https://opentofu.org/)

### Cloud credentials

Authenticate with environment variables or roles, never hard coded keys.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-iam-best-practices

### Version managers

tfenv or asdf pin Terraform versions per project.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-version-pinning

### Editor support

The language server gives completion and formatting.

## 3. HCL Language

### Overview *(rec)*

Terraform's configuration language.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-file-structure

- *official*: [Terraform language](https://developer.hashicorp.com/terraform/language)

### Blocks and arguments

The basic structure of every file.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-blocks

### Resources

A resource block declares one piece of infrastructure such as a bucket or instance.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-resources

### Variables and outputs

Inputs make code reusable and outputs share values.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-input-variables

### Locals

Name expressions to avoid repetition.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-local-values

### Data sources

Read information about existing resources.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-data-sources

### Expressions and functions

Interpolation, conditionals and built in functions for strings, lists and maps.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-built-in-functions

### for_each and count

Create many similar resources from a list or map.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-for-each

### More

#### checkpoint

Checkpoint: First infrastructure. You can now write, plan and apply a small configuration with variables and outputs.

## 4. Core Workflow

### Overview *(rec)*

The loop at the center of Terraform.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-workflow

- *official*: [Core workflow](https://developer.hashicorp.com/terraform/intro/core-workflow)

### init

Download providers and set up the backend.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-init

### plan *(rec)*

Show exactly what will change before anything happens. Always read it.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-plan

### apply

Make the planned changes real.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-apply

### destroy

Remove everything in a configuration. Use with great care.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-destroy

### fmt and validate

Keep code tidy and catch syntax errors early.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-fmt

### Saved plans

Write a plan to a file and apply that exact plan in a pipeline.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-show

## 5. Providers

### Overview *(rec)*

Plugins that talk to APIs.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-providers

- *official*: [Providers](https://registry.terraform.io/browse/providers)

### Provider blocks

Configure region, credentials and versions.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-provider-block

### Version constraints

Pin provider versions so upgrades are deliberate.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-provider-versioning

### Terraform Registry

Find providers and modules.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-public-registry-modules

- *official*: [Terraform Registry](https://registry.terraform.io/)

### Multiple providers

Use aliases for several regions or accounts.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-multiple-providers

### Beyond cloud

Providers exist for GitHub, Kubernetes, Cloudflare, Datadog and many more.

## 6. State

### Overview *(rec)*

Terraform's memory of what exists. Treat it with respect.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-what-is-state

- *official*: [State](https://developer.hashicorp.com/terraform/language/state)

### State file

Maps your code to real resources and stores their attributes.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-state-file

### Remote backends *(rec)*

Store state in S3, GCS, Azure Blob or Terraform Cloud with locking.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-remote-backend

### State locking

Prevent two people applying at once.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-state-locking

### terraform state commands

List, move and remove resources from state.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-state-commands

### Import

Bring existing resources under Terraform control.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-import-existing-resources

### Drift

Real infrastructure changing outside Terraform. Detect it with plan.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-state-drift

### Sensitive data

State can hold secrets, so encrypt and restrict it.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-sensitive-data-in-state

## 7. Modules

### Overview *(rec)*

Package and reuse infrastructure patterns.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-what-is-a-module

- *official*: [Modules](https://developer.hashicorp.com/terraform/language/modules)

### Writing modules

Group resources with clear inputs and outputs.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-module-structure

### Using registry modules

Reuse community modules but read what they create.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-public-registry-modules

### Module versioning

Pin versions from the registry or Git tags.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-module-versioning

### Composition

Prefer small focused modules over giant ones.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-child-module

### Module testing

Validate modules with examples and automated tests.

## 8. Environments

### Overview *(rec)*

Run the same code for dev, staging and production.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-environment-isolation

### Workspaces

Multiple state files from one configuration. Handy but limited.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-what-are-workspaces

### Directory per environment

Separate folders with their own state for clearer isolation.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-dev-vs-stage-vs-production

### tfvars files

Per environment values passed into shared code.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-variable-files-tfvars

### Terragrunt

A wrapper that keeps configuration DRY across many stacks.

### Multi account layouts

Separate accounts for environments and shared services.

### More

#### checkpoint

Checkpoint: Reusable setups. You can now ship the same modules to several environments with isolated state.

## 9. Advanced Language

### Overview *(rec)*

Features for complex configurations.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-resource-meta-arguments

### Dynamic blocks

Generate nested blocks from collections.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-dynamic-blocks

### Lifecycle rules

prevent_destroy, create_before_destroy and ignore_changes.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-lifecycle

### Conditionals

Turn resources on or off with count and ternary expressions.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-conditional-expressions

### Dependencies

Implicit references and explicit depends_on.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-explicit-dependencies-depends-on

### Provisioners

A last resort for running scripts. Prefer other tools.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-why-provisioners-are-discouraged

### Moved and import blocks

Refactor and adopt resources through code.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-import

## 10. Testing and Quality

### Overview *(rec)*

Catch problems before they reach production.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-code-validation

- *official*: [Terraform testing](https://developer.hashicorp.com/terraform/language/tests)

### Native tests

The built in test framework for modules.

### Linting

tflint finds mistakes and bad practices.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-code-formatting

- *tool*: [TFLint](https://github.com/terraform-linters/tflint)

### Policy as code

OPA, Sentinel and Checkov enforce rules automatically.

### Terratest

Go based integration tests that create real resources.

### Cost estimates

Infracost shows price changes in pull requests.

## 11. Security

### Overview *(rec)*

Keep infrastructure code and secrets safe.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-state-security

### Secrets management

Use Vault, cloud secret managers or environment variables. Never commit secrets.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-secret-management

### Least privilege

Give the pipeline role only what it needs.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-least-privilege

### Security scanning

tfsec and Trivy find risky settings such as open buckets.

### Encrypted state

Server side encryption and tight access on the backend.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-remote-backend-security

### Signed releases

Verify provider and module sources.

## 12. CI and CD

### Overview *(rec)*

Run Terraform from a pipeline, not a laptop.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-plan-stage

### Plan on pull request

Post the plan as a comment so reviewers see the effect.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-plan-stage

### Apply on merge

Apply from main after approval.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-apply-stage

### Atlantis

Pull request automation for Terraform.

- *official*: [Atlantis](https://www.runatlantis.io/)

### HCP Terraform and Spacelift

Hosted platforms with state, policy and runs.

### GitHub Actions

A simple route for small teams.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-in-github-actions

## 13. Terraform with AWS

### Overview *(rec)*

Build a real network and servers on AWS with Terraform.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-vpc

### EC2 instances

Launch and configure virtual machines.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-ec2

### VPC and subnets

Lay out a private network across availability zones.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-subnets

### Security groups

Firewall rules for instances, written as code.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-security-groups

### S3 and DynamoDB backend

Store state remotely with locking on AWS.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-s3-backend

## 14. Troubleshooting

### Overview *(rec)*

Fix the errors you will meet in real Terraform projects.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-failed-apply

### State conflicts

Two runs touching the same state at once.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-state-conflicts

### Locking issues

Stuck or stale state locks and how to release them safely.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-locking-issues

### Provider errors

Version and authentication problems with providers.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-provider-errors

### Import errors

Bringing existing resources under Terraform without surprises.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-import-errors

## 15. Related Tools

### Overview *(opt)*

Know what sits around Terraform.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-vs-ansible

### Ansible

Configure servers and apps after provisioning.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-what-is-ansible

### Packer

Build machine images to launch with Terraform.

### Pulumi and CDK

Infrastructure as code with general purpose languages.

### Kubernetes and Helm providers

Manage cluster resources with Terraform.

### CloudFormation

AWS native IaC worth understanding on AWS teams.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-vs-cloudformation

### More

#### checkpoint

Checkpoint: Team ready. You can now run reviewed, tested and secure Terraform through a pipeline.

## FAQ

**Do I need to know a cloud platform first?**

You should understand the basics of one cloud, such as virtual machines, networks and IAM. Terraform automates those services, so knowing them first makes the code easy to follow.

**Terraform or OpenTofu?**

They share the same language and workflow for most work. Terraform is from HashiCorp, now part of IBM. OpenTofu is a community led fork under the Linux Foundation. Learn one and you can use the other.

**Terraform or Pulumi or CloudFormation?**

Terraform is cloud neutral and has the biggest ecosystem. Pulumi uses general languages. CloudFormation is AWS only. Pick based on your team, but Terraform skills are the most portable.

**What is the biggest beginner mistake?**

Mishandling state. Keep it in a remote backend with locking, never edit it by hand and never commit it to Git, because it can contain secrets.

## Related roadmaps

- [aws](aws.md)
- [devops](devops.md)
- [kubernetes](kubernetes.md)

