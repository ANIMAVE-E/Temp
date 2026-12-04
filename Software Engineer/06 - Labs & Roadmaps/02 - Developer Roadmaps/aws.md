# AWS

*skill roadmap* · about 200 hours · DevOps

> Step by step guide to learning AWS in 2026

Source: https://roadmap.algorithmxlr8.io/aws

Amazon Web Services is the largest cloud platform. It rents you servers, databases, storage, networking and hundreds of managed services that you pay for by usage, so you can launch a product without buying hardware.
AWS is huge, so this roadmap focuses on the services you will actually use first: identity, compute, storage, networking, databases and delivery. Build small things in a free tier account as you go and always set a budget alert.

## 1. Cloud Basics

### Overview *(rec)*

Learn the vocabulary of cloud computing before touching the console.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-what-is-cloud-computing

- *article*: [Cloud computing](https://en.wikipedia.org/wiki/Cloud_computing)
- *official*: [AWS documentation](https://docs.aws.amazon.com/)

### IaaS, PaaS and SaaS

Different levels of what the provider manages for you, from raw servers to finished software.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-iaas-paas-saas

### Regions and Availability Zones

A region is a geographic area. Availability zones are separate data centers inside it, used to survive failures.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-availability-zones

### Shared responsibility

AWS secures the cloud itself. You secure what you put in it.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-shared-responsibility-model

- *official*: [Shared responsibility model](https://aws.amazon.com/compliance/shared-responsibility-model/)

### Pay as you go pricing

Costs depend on usage. Learn on demand, reserved, savings plans and spot.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-aws-pricing-models

## 2. Account Setup

### Overview *(rec)*

Start safely so you do not get a surprise bill or a hacked account.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-multi-account-aws-setup

- *official*: [AWS Free Tier](https://aws.amazon.com/free/)

### Root user and MFA

Lock the root account with multi factor authentication and stop using it for daily work.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-mfa

### Budgets and alerts

Create a budget and billing alarm before you launch anything.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-budgets

### AWS Organizations

Group accounts and apply guardrails, a common company setup.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-organizations

### AWS CLI

Manage resources from the terminal and script them.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-aws-cli-automation

- *official*: [AWS CLI](https://aws.amazon.com/cli/)

### Console and SDKs

The web console is for learning. SDKs let code call AWS.

## 3. IAM

### Overview *(rec)*

Identity and Access Management controls who can do what. It touches everything.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-iam-users

- *official*: [IAM documentation](https://docs.aws.amazon.com/iam/)

### Users, groups and roles

Prefer roles with temporary credentials over long lived access keys.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-iam-users

### Policies

JSON documents that allow or deny actions on resources. Learn to read them.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-iam-policies

### Least privilege

Give only the permissions needed for a task and nothing more.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-least-privilege-principle

### IAM Identity Center

Single sign on for people across accounts.

### STS and assume role

Get short lived credentials, including across accounts.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-sts

### Access Analyzer

Finds resources shared outside your account and unused permissions.

### More

#### checkpoint

Checkpoint: Secure start. You can now run an account with MFA, a budget and least privilege access.

## 4. Compute

### Overview *(rec)*

Where your code runs.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-ec2

- *official*: [Amazon EC2](https://docs.aws.amazon.com/ec2/)

### EC2 *(rec)*

Virtual servers. Learn instance types, AMIs, key pairs, security groups and user data.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-ec2

### Auto Scaling

Add and remove instances automatically behind a load balancer.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-auto-scaling

### Lambda *(rec)*

Run functions on events without managing servers, billed per execution.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-lambda

- *official*: [AWS Lambda](https://docs.aws.amazon.com/lambda/)

### Elastic Beanstalk

A simple platform for deploying web apps without managing details.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-elastic-beanstalk

### Lightsail

A friendly, fixed price option for small projects.

### Batch *(opt)*

Run large batches of compute jobs.

## 5. Storage

### Overview *(rec)*

Keep files, disks and archives.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-storage-classes

- *official*: [Amazon S3](https://docs.aws.amazon.com/s3/)

### S3 *(rec)*

Object storage for files, backups, static sites and data lakes. Learn buckets, keys and storage classes.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-s3

### Bucket security

Block public access by default and use bucket policies and encryption.

### EBS

Block disks that attach to EC2 instances.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-ebs

### EFS

A shared network file system for many instances.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-efs

### S3 lifecycle rules

Move old objects to cheaper classes or delete them automatically.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-lifecycle-rules

### Glacier *(opt)*

Very cheap archival storage with slow retrieval.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-glacier

## 6. Networking

### Overview *(rec)*

Every resource lives in a network. Understand yours.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-vpc

- *official*: [Amazon VPC](https://docs.aws.amazon.com/vpc/)

### VPC and subnets

Your private network, split into public and private subnets across zones.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-vpc

### Security groups and NACLs

Stateful instance firewalls and stateless subnet rules.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-security-groups

### Internet and NAT gateways

How public and private subnets reach the internet.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-internet-gateway

### Route tables

Decide where traffic goes inside the VPC.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-route-tables

### Load balancers

ALB for HTTP and NLB for TCP spread traffic across targets.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-load-balancer-alb-nlb-gwlb

### VPC peering and endpoints

Connect networks and reach AWS services privately.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-vpc-peering

### Transit Gateway *(opt)*

Hub that connects many VPCs and networks.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-transit-gateway

## 7. DNS and Delivery

### Overview *(rec)*

Point users to your app quickly and safely.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-route-53

### Route 53

Managed DNS with health checks and routing policies.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-route-53

- *official*: [Amazon Route 53](https://docs.aws.amazon.com/route53/)

### CloudFront

A CDN that caches content close to users and protects origins.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloudfront

### Certificate Manager

Free managed TLS certificates for your domains.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-acm

### WAF and Shield

Filter bad requests and absorb DDoS attacks.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-waf

### API Gateway

A managed front door for REST and WebSocket APIs.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-api-gateway

## 8. Databases

### Overview *(rec)*

Choose the right managed data store.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-rds

- *official*: [Amazon RDS](https://docs.aws.amazon.com/rds/)

### RDS *(rec)*

Managed PostgreSQL, MySQL and others with backups and multi AZ failover.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-rds

### Aurora

AWS built relational engine, compatible with MySQL and PostgreSQL.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-aurora

### DynamoDB *(rec)*

A serverless key value and document database that scales very high.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-dynamodb

- *official*: [Amazon DynamoDB](https://docs.aws.amazon.com/dynamodb/)

### ElastiCache

Managed Redis or Memcached for caching.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-elasticache

### Redshift

A data warehouse for analytics.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-redshift

### Neptune and DocumentDB *(opt)*

Graph and document databases for special cases.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-neptune

### More

#### checkpoint

Checkpoint: Three tier app. You can now deploy a web app with a load balancer, private database and a CDN.

## 9. Messaging and Integration

### Overview *(rec)*

Connect services without tight coupling.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-sqs

### SQS

Queues that buffer work between components.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-sqs

### SNS

Publish and fan out notifications to many subscribers.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-sns

### EventBridge

An event bus for routing events between AWS services and your apps.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-eventbridge

### Step Functions

Orchestrate multi step workflows with retries and branching.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-step-functions

### Kinesis

Stream and process data in real time.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-kinesis

## 10. Containers

### Overview *(rec)*

Run Docker workloads on AWS.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-ecs

### ECR

A private registry for images.

### ECS

AWS native container orchestration, often used with Fargate.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-ecs

### Fargate

Serverless containers, so you never manage nodes.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-fargate

### EKS

Managed Kubernetes on AWS.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-eks

### App Runner

The simplest path from a container or repo to a running web service.

## 11. Infrastructure as Code

### Overview *(rec)*

Stop clicking in the console and describe infrastructure in files.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloudformation

- *official*: [AWS CloudFormation](https://docs.aws.amazon.com/cloudformation/)

### CloudFormation

AWS own templates for stacks of resources.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloudformation

### Terraform *(rec)*

A popular multi cloud alternative.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-terraform-basics

- *official*: [Terraform](https://developer.hashicorp.com/terraform)

### AWS CDK

Define infrastructure using TypeScript, Python or other languages.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cdk

- *official*: [AWS CDK](https://docs.aws.amazon.com/cdk/)

### SAM

A shorthand framework for serverless applications.

## 12. Monitoring

### Overview *(rec)*

Know what is happening and when it breaks.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-monitoring

### CloudWatch

Metrics, logs, alarms and dashboards for AWS and your apps.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloudwatch

- *official*: [Amazon CloudWatch](https://docs.aws.amazon.com/cloudwatch/)

### CloudTrail

A record of every API call made in your account, vital for audits.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloudtrail

### X-Ray and tracing

Follow requests across distributed services.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-x-ray

### AWS Config

Track resource configuration and compliance over time.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-aws-config

### Cost Explorer

See where money goes and find waste.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cost-explorer

## 13. Security

### Overview *(rec)*

Go beyond IAM to protect data and detect threats.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-security-best-practices

### KMS

Manage encryption keys for S3, EBS, RDS and more.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-kms

### Secrets Manager

Store and rotate database passwords and API keys.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-secrets-manager

### GuardDuty

Threat detection that watches logs for suspicious activity.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-guardduty

### Security Hub

A single view of security findings across accounts.

### Parameter Store

A simple place for configuration values and small secrets.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-parameter-store

## 14. Architecture

### Overview *(opt)*

Put the pieces together in a sound way.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-three-tier-architecture

- *official*: [AWS Well-Architected](https://aws.amazon.com/architecture/well-architected/)

### Well Architected pillars

Operational excellence, security, reliability, performance, cost and sustainability.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-aws-well-architected-framework

### High availability

Spread across zones and remove single points of failure.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-high-availability

### Disaster recovery

Backups, pilot light and warm standby plans with clear RTO and RPO.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-disaster-recovery-strategies

### Cost optimisation

Right size, use savings plans and delete idle resources.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cost-explorer

### Certifications

Cloud Practitioner and Solutions Architect Associate give a structured path.

### More

#### checkpoint

Checkpoint: Cloud engineer. You can now design, automate and monitor a reliable, secure and affordable AWS workload.

## FAQ

**Where should I start with AWS?**

Create an account, secure the root user, set up a budget alert and then learn IAM, EC2, S3 and VPC. Those four explain most of how the rest of AWS works.

**Will learning AWS cost me money?**

It can if you forget resources running. Use the free tier and credits, set billing alarms on day one and delete what you create when you finish each lab.

**Should I get a certification?**

Certifications such as Cloud Practitioner or Solutions Architect Associate give a clear study path and help early in your career. Hands on projects matter just as much to employers.

**Do I need to learn other clouds too?**

Not at first. Cloud concepts transfer well between AWS, Azure and Google Cloud, so depth in one makes the others much faster to pick up.

## Related roadmaps

- [devops](devops.md)
- [terraform](terraform.md)
- [kubernetes](kubernetes.md)

