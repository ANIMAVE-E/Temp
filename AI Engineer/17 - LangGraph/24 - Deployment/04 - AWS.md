# AWS

*AI Engineer › LangGraph › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/aws

The Kubernetes topic explained pods and Deployments and Services but a real cluster still needs real machines underneath. AWS is Amazon's cloud. It offers managed services that run the container built in the Docker topic next to the PostgreSQL and Redis from Module 22 without you looking after servers yourself.

This topic maps AWS services onto what you already built in this course. It is not a general AWS tutorial. For users in India the Mumbai region ap-south-1 is the usual choice because it keeps latency low and data inside the country.

![AWS runs the containerized graph on managed infrastructure ECS or EKS plus supporting services](../images/aws/1786092676406-899996765.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team had their LangGraph service running on a local kind cluster from the previous topic and needed an always on home for it. They pushed the image to Amazon ECR and ran it on Amazon ECS with Fargate so there were no servers to patch. The Postgres checkpointer moved to Amazon RDS with automatic backups. The same image ran in the cloud with only environment variables changed.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Running a production service means machines and databases and backups and networking and secrets. A small team should not spend its time patching servers or writing backup scripts instead of improving the agent.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> AWS offers a managed piece for every part of the stack in this module. ECR stores the image. ECS or EKS runs it. RDS hosts Postgres. ElastiCache hosts Redis. Secrets Manager holds keys. You configure them and AWS operates them.

---

## 2. Core Concepts

### 2.1 ECR for storing the Docker image

Amazon Elastic Container Registry (ECR) is a private registry for your images. You log Docker in with aws ecr get-login-password and push tagged images such as langgraph-api:1.0. ECS and EKS pull from it using IAM permissions so no registry password sits in your config.

### 2.2 ECS with Fargate or EKS for the service

Amazon ECS is AWS's own container orchestrator. You describe a task definition (image and CPU and memory and environment) and a service that keeps N tasks running. With the Fargate launch type AWS also runs the machines so there are no nodes to manage. Amazon EKS is managed Kubernetes and runs the exact Deployment and Service YAML from the previous topic. EKS makes sense when you already use Kubernetes tools. ECS on Fargate is usually simpler for one or two services.

### 2.3 RDS for Module 22's PostgreSQL

Amazon RDS for PostgreSQL runs a managed Postgres database with automated backups and patching and optional Multi-AZ standby copies in a second data centre. It is a natural home for the Postgres checkpointer from the Docker Compose topic. RDS can also create and rotate the master password for you in Secrets Manager.

### 2.4 ElastiCache for Module 22's Redis

Amazon ElastiCache offers managed Redis OSS and Valkey which is the open source fork of Redis that AWS now recommends. Your redis Python client works with either. ElastiCache Serverless removes capacity planning and always uses TLS so connection URLs start with rediss://.

### 2.5 IAM roles and Secrets Manager

IAM roles give AWS permissions to a running task without any access keys in code. An ECS task has two roles. The execution role lets ECS pull the image and read secrets at start up. The task role is what your Python code uses for example to read S3 or call Amazon Bedrock. API keys and database passwords live in AWS Secrets Manager and ECS injects them as environment variables.

| AWS service | Maps to |
|---|---|
| ECR | The registry for the image from the Docker topic |
| ECS on Fargate or EKS | Running containers like the Kubernetes topic |
| Application Load Balancer | A public entry point like a Kubernetes Service of type LoadBalancer |
| RDS for PostgreSQL | The Postgres checkpointer and data from Module 22 |
| ElastiCache (Valkey or Redis OSS) | The Redis cache from Module 22 |
| Secrets Manager | API keys and passwords |
| CloudWatch | Logs and metrics like Module 21 observability |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow deploying a graph to AWS**
> 
> - Build the image for linux/amd64 and push it to ECR with a version tag.
> - Create RDS for PostgreSQL and ElastiCache in private subnets of your VPC.
> - Store the OpenAI or other model key in Secrets Manager.
> - Register an ECS task definition that points at the image and the secrets.
> - Create an ECS service with two or more tasks behind an Application Load Balancer.
> - Watch logs and metrics in CloudWatch.

![A Docker image running on ECS or EKS connected to RDS for PostgreSQL and ElastiCache for Redis](../images/aws/1786092678708-387377390.png)

---

## 4. Architecture & System Design

### 4.1 Managed infrastructure end to end

A typical layout puts the Application Load Balancer in public subnets and the ECS tasks and RDS and ElastiCache in private subnets. Security groups allow only the load balancer to reach the tasks on port 8000 and only the tasks to reach the database on 5432 and the cache on 6379. Nothing except the load balancer is reachable from the internet.

Private tasks still need a way to reach ECR and Secrets Manager and your LLM provider. That comes from a NAT gateway or from VPC endpoints for the AWS services. A missing route here is the most common reason a first deployment never starts.

If you prefer to call models inside AWS, Amazon Bedrock hosts models from Anthropic and Meta and Mistral and Amazon. LangGraph nodes can use them through the langchain-aws package with the task role instead of an API key.

---

## 5. Examples

### 5.1 A simple example

Pushing an image to ECR always takes the same three steps: log in and tag and push. Build for linux/amd64 if you work on an Apple Silicon Mac and your tasks run on x86.

```bash
REGISTRY=111122223333.dkr.ecr.ap-south-1.amazonaws.com
aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin $REGISTRY
docker build --platform linux/amd64 -t $REGISTRY/langgraph-api:1.0 .
docker push $REGISTRY/langgraph-api:1.0
```

### 5.2 A slightly bigger example

ECS injects the database password from Secrets Manager as an environment variable. Passwords generated by RDS can contain characters such as @ and / so URL encode them before building the connection string. RDS for PostgreSQL also expects SSL by default on recent versions.

```python
import os
from urllib.parse import quote_plus

def database_url() -> str:
    user = os.environ["DB_USER"]
    password = quote_plus(os.environ["DB_PASSWORD"])
    host = os.environ["DB_HOST"]
    return f"postgresql://{user}:{password}@{host}:5432/agent?sslmode=require"

if __name__ == "__main__":
    os.environ.update({"DB_USER": "agentadmin", "DB_PASSWORD": "p@ss:w/rd#1", "DB_HOST": "agent-data-db.example.ap-south-1.rds.amazonaws.com"})
    print(database_url())
```

Running it prints the encoded URL.

```text
postgresql://agentadmin:p%40ss%3Aw%2Frd%231@agent-data-db.example.ap-south-1.rds.amazonaws.com:5432/agent?sslmode=require
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> AWS publishes reference guides for running LangGraph agents on its platform including Amazon Bedrock AgentCore Runtime which hosts agent code built with frameworks such as LangGraph. Teams that want full control still use the ECS or EKS route in this lesson. Both approaches use the same image and the same managed Postgres for state.

---

## 6. Code Implementation

Here is an ECS task definition for Fargate. Plain settings go in environment. The database password and the model API key come from Secrets Manager through secrets so they never appear in the task definition. Logs go to CloudWatch through the awslogs driver. Save it as task-definition.json. The account ID 111122223333 is AWS's documentation placeholder so replace it with yours.

```json
{
  "family": "langgraph-api",
  "requiresCompatibilities": ["FARGATE"],
  "networkMode": "awsvpc",
  "cpu": "512",
  "memory": "1024",
  "runtimePlatform": { "cpuArchitecture": "X86_64", "operatingSystemFamily": "LINUX" },
  "executionRoleArn": "arn:aws:iam::111122223333:role/ecsTaskExecutionRole",
  "taskRoleArn": "arn:aws:iam::111122223333:role/langgraph-api-task-role",
  "containerDefinitions": [
    {
      "name": "langgraph-api",
      "image": "111122223333.dkr.ecr.ap-south-1.amazonaws.com/langgraph-api:1.0",
      "essential": true,
      "portMappings": [{ "containerPort": 8000, "protocol": "tcp" }],
      "environment": [
        { "name": "DB_HOST", "value": "agent-data-db.example.ap-south-1.rds.amazonaws.com" },
        { "name": "DB_USER", "value": "agentadmin" },
        { "name": "REDIS_URL", "value": "rediss://your-cache-endpoint:6379" }
      ],
      "secrets": [
        { "name": "DB_PASSWORD", "valueFrom": "arn:aws:secretsmanager:ap-south-1:111122223333:secret:rds!db-example-AbCdEf:password::" },
        { "name": "OPENAI_API_KEY", "valueFrom": "arn:aws:secretsmanager:ap-south-1:111122223333:secret:openai-api-key-AbCdEf" }
      ],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/langgraph-api",
          "awslogs-region": "ap-south-1",
          "awslogs-stream-prefix": "api"
        }
      }
    }
  ]
}
```

The execution role needs permission to read those two secrets with secretsmanager:GetSecretValue. The :password:: suffix picks the password field from the JSON secret that RDS creates.

---

## 7. Libraries & Ecosystem

- The AWS CLI for scripting and boto3 for calling AWS from Python as in Module 22's Cloud Storage topic.
- ECS with Fargate or EKS for running the container from the Docker topic.
- RDS for PostgreSQL and ElastiCache for Valkey or Redis OSS for Module 22's storage.
- Secrets Manager or SSM Parameter Store for keys and passwords.
- AWS CDK or Terraform to define all of this as code instead of clicking in the console.
- langchain-aws for using Amazon Bedrock models inside LangGraph nodes.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- No servers to patch with ECS on Fargate and no control plane to run with EKS.
- RDS and ElastiCache handle backups and patching and failover for Module 22's database and cache.
- IAM roles give each task exactly the permissions it needs without access keys in code.
- A Mumbai region keeps latency low and data in India for Indian users.

### 8.2 Limitations

- A very large catalogue of services with a real learning curve especially VPC networking and IAM.
- Costs add up quietly. NAT gateways and load balancers and idle RDS instances bill every hour even with no traffic.
- Configuration spread across many services is hard to reproduce by hand so infrastructure as code becomes necessary quickly.

### 8.3 Alternatives to consider

Azure and GCP covered in the next two topics offer equivalent managed services with the same ideas. For a small project the simpler platforms later in this module such as Railway or Render or Fly.io can be cheaper and faster to set up.

---

## 9. Best Practices

- Use IAM roles for tasks and never put AWS access keys in images or environment variables.
- Keep RDS and ElastiCache in private subnets with no public access and allow only the task security group.
- Store secrets in Secrets Manager and reference them from the task definition.
- Turn on automated RDS backups and use Multi-AZ for production databases.
- Set an AWS Budget alert on day one so a forgotten resource does not surprise you at the end of the month.

---

## 10. Real Company Usage

AWS documents ECS on Fargate and EKS as its main ways to run containers and both are widely used for Python APIs like the one in this module.

Amazon Bedrock AgentCore was launched by AWS to host and run AI agents and its documentation lists LangGraph among the supported frameworks.

Using IAM roles instead of long lived access keys is a core recommendation in AWS's own IAM security best practices.

---

## 11. Hands-on Project

This script pushes the image and creates the RDS database and the ECS cluster and registers the task definition from section 6. It needs the AWS CLI configured with an account you control and creates billable resources.

```bash
#!/bin/bash
set -euo pipefail

REGION=ap-south-1
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REGISTRY="$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com"

aws ecr create-repository --repository-name langgraph-api --region "$REGION"
aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$REGISTRY"
docker build --platform linux/amd64 -t "$REGISTRY/langgraph-api:1.0" .
docker push "$REGISTRY/langgraph-api:1.0"

aws rds create-db-instance \
  --region "$REGION" \
  --db-instance-identifier agent-data-db \
  --db-instance-class db.t4g.micro \
  --engine postgres \
  --db-name agent \
  --master-username agentadmin \
  --manage-master-user-password \
  --allocated-storage 20 \
  --storage-encrypted \
  --no-publicly-accessible \
  --backup-retention-period 7

aws ecs create-cluster --cluster-name agents --region "$REGION"
aws ecs register-task-definition --cli-input-json file://task-definition.json --region "$REGION"

echo "Image pushed to $REGISTRY/langgraph-api:1.0"
echo "RDS instance agent-data-db is being created and takes several minutes"
```

Creating the service needs your VPC's private subnet IDs and a security group. Use two subnets in different availability zones so the service survives one zone failing.

```bash
aws ecs create-service --region ap-south-1 --cluster agents --service-name langgraph-api \
  --task-definition langgraph-api --desired-count 2 --launch-type FARGATE \
  --network-configuration "awsvpcConfiguration={subnets=[subnet-aaaa1111,subnet-bbbb2222],securityGroups=[sg-0123abcd],assignPublicIp=DISABLED}"
```

When aws ecs describe-services shows runningCount 2 the service is up. Attach an Application Load Balancer target group to reach it from the internet. When you finish practising delete the service and the cluster and the RDS instance (with --skip-final-snapshot for a test database) and the ECR repository so they stop billing.

---

## 12. Production Tips & Debugging

- If tasks stop right after starting read the stopped reason in the ECS console and the CloudWatch log group. CannotPullContainerError usually means no NAT gateway or ECR VPC endpoint.
- ResourceInitializationError with secrets means the execution role cannot read Secrets Manager.
- The Application Load Balancer closes idle connections after 60 seconds by default. Raise the idle timeout or send SSE pings for long streamed answers.
- Point the load balancer health check at /health so bad tasks are replaced automatically.
- Tag every resource with project and environment so Cost Explorer can show what each part costs.

> **Common mistake**
> 
> Making the RDS instance publicly accessible with a simple password to get a quick demo working and then forgetting about it. Automated scanners find open databases within hours. Keep RDS private and use RDS managed passwords in Secrets Manager from the start.

---

## 13. Summary

AWS gives managed services for every layer of the stack in this module so the graph's container and its Postgres and Redis run without a team managing machines.

- ECR stores the image and ECS on Fargate or EKS runs it behind a load balancer.
- RDS and ElastiCache host Module 22's Postgres and Redis with backups and failover.
- IAM roles and Secrets Manager keep credentials out of code.
- The next two topics Azure and GCP cover the equivalent services on the other major clouds.

