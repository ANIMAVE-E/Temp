# Deploy to AWS

*AI Engineer › FastAPI › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/deploy-to-aws

The previous topic assembled every piece by hand on one VPS. This topic hands much of that work to AWS. Managed services take care of load balancing and restarts and scaling and the patching of the machines underneath.

The Docker image from earlier in this module is the unit you deploy. You push it to a registry and AWS runs it. No application code changes are needed.

![A Docker image deployed to an AWS managed service with scaling and load balancing handled for you](../images/deploy-to-aws/1786061888307-67494839.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team running on a single VPS kept hitting the same limits. Every deploy caused a few seconds of downtime and a traffic spike during a sale overloaded the one server. Patching took a day each month. They pushed their existing Docker image to Amazon ECR and ran it on ECS with Fargate behind an Application Load Balancer. Deploys became rolling and the service added tasks automatically when CPU rose. Nobody had to patch a server again.

### 1.2 The business problem

> 💡 **The business problem**
> 
> On a VPS you own load balancing and zero downtime deploys and scaling and server patching. Each of these takes engineering time every month. A managed platform does them for you in exchange for a higher price and its own learning curve.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> AWS container services run your image across several machines and replace failed containers. They roll out new versions without downtime and scale with traffic so the team can spend its time on the application.

---

## 2. Core Concepts

### 2.1 One image from laptop to AWS

The image you built and tested earlier is pushed to Amazon ECR (Elastic Container Registry) which is a private Docker registry in your AWS account. Tag each image with a version or Git commit instead of latest so you always know what is running and can roll back. If you build on an Apple Silicon Mac add --platform linux/amd64 or the default x86 Fargate tasks fail with exec format error. You can instead run ARM64 (Graviton) tasks to match the Mac.

### 2.2 ECS with Fargate

Amazon ECS (Elastic Container Service) runs containers from a task definition. That is a JSON document listing the image and CPU and memory and ports and environment and secrets. An ECS service keeps a chosen number of tasks running and replaces any that fail. With the Fargate launch type AWS also manages the servers so you never patch an EC2 instance. The service registers tasks with an Application Load Balancer which handles HTTPS with a free ACM certificate. It sends traffic only to tasks that pass the health check.

### 2.3 Simpler options: App Runner and Elastic Beanstalk

AWS App Runner takes an image from ECR and gives you an HTTPS URL with built in load balancing and scaling and far less setup than ECS. Elastic Beanstalk can also run a Docker image on EC2 machines it manages for you. Both hide the load balancer and cluster details. Check the AWS documentation for current availability in your region before choosing App Runner because it is not offered in every region.

### 2.4 Configuration and secrets

Plain settings go in the task definition environment list. Secrets such as database passwords live in AWS Secrets Manager or SSM Parameter Store. The task definition references them in a secrets list and ECS injects them as environment variables when the container starts. The app reads them exactly as in the Configuration module. The task execution role needs permission to read those secrets and to pull from ECR.

| Concern | Bare VPS | AWS ECS on Fargate |
|---|---|---|
| Server patching | Your job | Handled by AWS |
| Load balancing and HTTPS | Nginx and Certbot you configure | Application Load Balancer with an ACM certificate |
| Crash recovery | Docker restart policy or systemd | The ECS service replaces failed tasks |
| Deploys | Brief downtime with compose up | Rolling deploys gated by health checks |
| Scaling | Buy a bigger server | Service auto scaling adds or removes tasks |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow deploying to AWS**
> 
> - Create an ECR repository and push the image with a version tag.
> - Store secrets in Secrets Manager and create a task execution role that can read them.
> - Register a Fargate task definition with the image and CPU and memory and port and secrets.
> - Create an ECS service behind an Application Load Balancer with a /health health check.
> - Add a target tracking auto scaling policy on average CPU.
> - To deploy a new version push a new tag and update the service to the new task definition revision.

![A VPS meaning manual scaling and patching while an AWS managed service handles it for you](../images/deploy-to-aws/1786061890223-628864243.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

ECS with Fargate gives full control over networking and scaling and deployment settings. App Runner gives a much simpler path with fewer settings. Both run the same image from ECR.

![AWS options with ECS for container orchestration and App Runner for a simpler path](../images/deploy-to-aws/1786061891824-972843204.png)

---

## 5. Examples

### 5.1 A simple example

Push the image to ECR tagged with the current Git commit. This step is the same whichever AWS service runs it. The region here is ap-south-1 (Mumbai).

```bash
REGISTRY=<account>.dkr.ecr.ap-south-1.amazonaws.com
TAG=$(git rev-parse --short HEAD)

aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin $REGISTRY
docker build --platform linux/amd64 -t $REGISTRY/my-fastapi-app:$TAG .
docker push $REGISTRY/my-fastapi-app:$TAG
```

Tagging with the short Git commit hash ties every image in ECR to the exact code that produced it. The repository must already exist. The hands-on project shows how to create it.

### 5.2 A slightly bigger example

Roll out a new version on ECS and set up CPU based auto scaling for the service.

```bash
aws ecs register-task-definition --cli-input-json file://taskdef.json

aws ecs update-service --cluster prod --service my-fastapi-app --task-definition my-fastapi-app

aws application-autoscaling register-scalable-target \
  --service-namespace ecs \
  --resource-id service/prod/my-fastapi-app \
  --scalable-dimension ecs:service:DesiredCount \
  --min-capacity 2 --max-capacity 10

aws application-autoscaling put-scaling-policy \
  --service-namespace ecs \
  --resource-id service/prod/my-fastapi-app \
  --scalable-dimension ecs:service:DesiredCount \
  --policy-name cpu60 \
  --policy-type TargetTrackingScaling \
  --target-tracking-scaling-policy-configuration '{"TargetValue": 60.0, "PredefinedMetricSpecification": {"PredefinedMetricType": "ECSServiceAverageCPUUtilization"}}'
```

Passing the family name without a revision number uses the latest active revision. ECS then starts new tasks and waits for them to pass health checks before it stops the old ones. The scaling policy keeps average CPU near 60 percent with between 2 and 10 tasks.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A company moved from a VPS to ECS on Fargate once traffic became hard to predict. A target tracking policy kept average CPU near 60 percent. ECS added tasks during evening peaks and removed them at night. Rolling deploys with a /health check meant a bad build never received traffic because its tasks failed the health check and ECS stopped the rollout. A CloudWatch alarm and an AWS Budgets alert told them the same day if anything grew unexpectedly.

---

## 6. Code Implementation

A Fargate task definition for the image. The database URL comes from Secrets Manager and logs go to CloudWatch Logs. The JSON is valid and can be registered with aws ecs register-task-definition --cli-input-json file://taskdef.json once the placeholders are filled in.

```json
{
  "family": "my-fastapi-app",
  "requiresCompatibilities": [
    "FARGATE"
  ],
  "networkMode": "awsvpc",
  "cpu": "512",
  "memory": "1024",
  "executionRoleArn": "arn:aws:iam::<account>:role/ecsTaskExecutionRole",
  "containerDefinitions": [
    {
      "name": "app",
      "image": "<account>.dkr.ecr.ap-south-1.amazonaws.com/my-fastapi-app:v1",
      "essential": true,
      "portMappings": [
        {
          "containerPort": 8000,
          "protocol": "tcp"
        }
      ],
      "environment": [
        {
          "name": "APP_ENV",
          "value": "production"
        }
      ],
      "secrets": [
        {
          "name": "DATABASE_URL",
          "valueFrom": "arn:aws:secretsmanager:ap-south-1:<account>:secret:prod/database-url"
        }
      ],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/my-fastapi-app",
          "awslogs-region": "ap-south-1",
          "awslogs-stream-prefix": "app"
        }
      }
    }
  ]
}
```

---

## 7. Libraries & Ecosystem

- Amazon ECR which stores your Docker images privately.
- Amazon ECS with Fargate which runs the containers without servers to manage. App Runner and Elastic Beanstalk are simpler alternatives.
- Application Load Balancer and AWS Certificate Manager for HTTPS and traffic spreading.
- Secrets Manager or SSM Parameter Store for secrets and CloudWatch Logs for container logs.
- Amazon RDS for PostgreSQL and ElastiCache for Redis instead of running databases in containers.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Rolling deploys and health checks remove the downtime of a single server deploy.
- Auto scaling adds and removes tasks with traffic.
- No servers to patch when using Fargate.
- Runs the same Docker image you tested locally and integrates with RDS and Secrets Manager and CloudWatch.

### 8.2 Limitations

- Costs more than a comparable VPS at small scale. The load balancer and any NAT gateway are billed every hour even with no traffic.
- IAM roles and VPCs and security groups and task definitions add a real learning curve.
- Less low level control than your own server. For example you cannot SSH into a Fargate host.
- Cost can grow quickly if auto scaling has no maximum or a loop keeps restarting tasks.

### 8.3 Alternatives to consider

For simpler needs the next two topics cover Render and Railway. They deploy the same image or even your Git repository with far less configuration than AWS.

---

## 9. Best Practices

- Tag images with a version or commit hash and never deploy latest.
- Keep secrets in Secrets Manager or Parameter Store and reference them in the secrets list and never in plain environment values.
- Give the container a /health endpoint and use it for the load balancer health check.
- Set a maximum task count on auto scaling and create an AWS Budgets alert.
- Pick a region close to your users such as ap-south-1 Mumbai or ap-south-2 Hyderabad for users in India.

---

## 10. Real Company Usage

ECS and Fargate and App Runner are documented AWS services and the AWS documentation has step by step tutorials for running a container image behind an Application Load Balancer.

Teams that already use AWS for databases and storage often choose ECS so their app runs in the same network as RDS and S3.

Secrets Manager and Parameter Store integration with ECS task definitions is the pattern AWS documents for passing sensitive data to containers.

---

## 11. Hands-on Project

Push the Docker image from the Docker topic to Amazon ECR and run it on AWS.

```bash
aws ecr create-repository --repository-name my-fastapi-app --region ap-south-1

aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin <account>.dkr.ecr.ap-south-1.amazonaws.com

docker build --platform linux/amd64 -t my-fastapi-app:v1 .
docker tag my-fastapi-app:v1 <account>.dkr.ecr.ap-south-1.amazonaws.com/my-fastapi-app:v1
docker push <account>.dkr.ecr.ap-south-1.amazonaws.com/my-fastapi-app:v1
```

Run these commands with your own account ID. Then create an App Runner service from the ECR image if it is available in your region or an ECS Fargate service with the task definition from section 6. Open the URL AWS gives you and call /health. Delete the service and the load balancer when you are done so they do not keep billing you.

---

## 12. Production Tips & Debugging

- If tasks stop right after starting open the stopped task in the ECS console. Its stopped reason and the CloudWatch logs show the real error.
- CannotPullContainerError usually means the execution role lacks ECR permission or a private subnet has no route to ECR.
- exec format error means the image was built for ARM on a Mac and the task runs x86. Rebuild with --platform linux/amd64.
- If tasks keep failing health checks confirm the app binds to 0.0.0.0 and the health check path and port match the app.
- Random 502 errors from the load balancer usually mean the app keep-alive timeout is shorter than the load balancer idle timeout of 60 seconds. Raise it as shown in the Uvicorn topic.

> **Common mistake**
> 
> Building a different image for AWS instead of pushing the exact image you tested. This brings back the environment mismatch that Docker was meant to remove.

---

## 13. Summary

AWS container services run your Docker image with load balancing and rolling deploys and scaling and patching handled for you so the team can focus on the application.

- Push the same tested image to ECR with a version tag.
- ECS on Fargate gives full control while App Runner and Elastic Beanstalk give simpler paths.
- The next topic covers deploying to Render which is an even more streamlined managed platform.

