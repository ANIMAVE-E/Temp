# ECS

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-ecs

Samar was the second DevOps hire at a logistics startup in Gurugram. The rider app that 1,800 delivery partners used every day talked to nine backend services, all running with Docker Compose on three EC2 instances. A deploy meant a shell script that SSHed into each server and ran `docker compose pull` and `docker compose up -d`, one server after another.

One Thursday at 7 PM, right in the evening delivery rush, a new orders image went out with a missing environment variable. The container crashed on start, Compose restarted it, it crashed again, on all three servers. For 25 minutes riders could not mark parcels as delivered and the support line got more than 400 calls. Samar finally SSHed in and pinned the old image tag by hand. The post mortem had one line in bold: *a deploy should never take down the version that was working*. That week Samar started moving the services to Amazon ECS.

![Map of this topic. ECS points to six parts: an AWS native orchestrator with a free control plane. Building blocks: cluster, task and service. Task definitions with image, CPU and roles. Services and ALB with desired count and health. Deploys and rollback with the circuit breaker and logs. And interview questions, what they really ask.](../images/aws-ecs/1796033386472-230197822.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ECS Actually Is

> 💡 **In one line**
> 
> Amazon Elastic Container Service (ECS) is AWS's own container orchestrator: you describe which containers to run and how many copies to keep, and ECS places them, restarts them when they fail, wires them to load balancers and rolls out new versions.

ECS is the AWS native answer to the question Kubernetes also answers. The difference is that there is no control plane for you to run, upgrade or pay for. The ECS control plane is free; you pay only for the compute your containers use, either EC2 instances or AWS Fargate.

ECS speaks AWS everywhere. Permissions are IAM roles, secrets come from Secrets Manager or Parameter Store, logs go to CloudWatch, and images usually live in Amazon ECR. That tight fit is the main reason teams already on AWS pick it.

> Docker runs a container. ECS keeps the right number of the right containers running, all the time.

---

## 2. The Building Blocks

- **Cluster:** a logical group for your services and tasks, such as `logistics-prod`. It holds no servers by itself.
- **Task definition:** a versioned JSON blueprint: image, CPU, memory, ports, environment, secrets, IAM roles and logging. Every change creates a new revision, like `orders-api:8`.
- **Task:** one running copy of a task definition. It can hold one or more containers that share networking.
- **Service:** keeps a desired number of tasks running, replaces failed ones, registers them with a load balancer and handles deployments.
- **Container agent:** on the EC2 launch type, the ecs agent on each instance talks to the control plane. On Fargate, AWS runs it for you.

If you know Docker Compose, the mapping is close.

| Docker Compose | Amazon ECS | What changes |
|---|---|---|
| docker-compose.yml service entry | Task definition | Versioned in AWS, with CPU and memory sizes |
| One container started by compose up | Task | Placed across servers and Availability Zones |
| restart: always | Service with a desired count | Failed tasks are replaced, even on a new host |
| Ports published on the host | awsvpc networking with an ENI per task | Each task gets its own private IP |
| SSH script for deploys | update-service with rolling deployment | Health checked rollout and automatic rollback |

---

## 3. Where Tasks Run and How They Connect

ECS can run tasks on servers you manage or on servers you never see. You choose through a launch type or, better, a **capacity provider strategy**.

| Option | Who manages servers | Good fit |
|---|---|---|
| EC2 launch type or ASG capacity provider | You: AMIs, patching, scaling | GPUs, large steady fleets, special instance types |
| FARGATE | AWS | Most web services and workers, no hosts to patch |
| FARGATE_SPOT | AWS, with up to 2 minute interruption notice | Interruptible jobs and extra capacity at lower cost |

For networking, Fargate tasks always use `awsvpc` mode, where each task gets its own elastic network interface, private IP and security group. On EC2 you can also use `bridge` mode with dynamic host ports, or `host` mode, but awsvpc is the usual choice today because security groups then work per task.

> **Note**
> 
> Every task can have two IAM roles. The **task execution role** is used by ECS to pull the image and fetch secrets and write logs. The **task role** is what your application code uses to call AWS, for example to read an S3 bucket. Mixing them up is one of the most common ECS bugs.

---

## 4. Writing a Task Definition

This is the task definition Samar wrote for the orders service. It runs on Fargate with half a vCPU and 1 GB of memory.

```json
{
  "family": "orders-api",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "512",
  "memory": "1024",
  "runtimePlatform": {
    "cpuArchitecture": "ARM64",
    "operatingSystemFamily": "LINUX"
  },
  "executionRoleArn": "arn:aws:iam::123456789012:role/ecsTaskExecutionRole",
  "taskRoleArn": "arn:aws:iam::123456789012:role/orders-api-task-role",
  "containerDefinitions": [
    {
      "name": "orders-api",
      "image": "123456789012.dkr.ecr.ap-south-1.amazonaws.com/orders-api:1.8.2",
      "essential": true,
      "portMappings": [{ "containerPort": 8080, "protocol": "tcp" }],
      "environment": [{ "name": "SPRING_PROFILES_ACTIVE", "value": "prod" }],
      "secrets": [
        {
          "name": "DB_PASSWORD",
          "valueFrom": "arn:aws:secretsmanager:ap-south-1:123456789012:secret:orders/db-AbCdEf"
        }
      ],
      "healthCheck": {
        "command": ["CMD-SHELL", "curl -f http://localhost:8080/actuator/health || exit 1"],
        "interval": 30,
        "timeout": 5,
        "retries": 3,
        "startPeriod": 60
      },
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/orders-api",
          "awslogs-region": "ap-south-1",
          "awslogs-stream-prefix": "ecs"
        }
      }
    }
  ]
}
```

*orders-api-taskdef.json: the image is pinned to a version tag, the password comes from Secrets Manager at start time, and logs go to CloudWatch.*

- **cpu and memory:** Fargate accepts fixed pairs, such as 512 CPU units (0.5 vCPU) with 1 to 4 GB of memory.
- **essential:** if an essential container stops, the whole task stops and the service replaces it.
- **secrets:** injected as environment variables when the task starts, so the password never sits in the task definition.
- **healthCheck:** a container level check. The `startPeriod` gives a slow Spring Boot app 60 seconds before failures count.

---

## 5. Running a Service Behind a Load Balancer

![An Application Load Balancer in public subnets on HTTPS port 443 sends traffic to a target group that holds task IPs on port 8080. The ECS service, shown in black, keeps 3 tasks running and registers them in the target group, drawn as a dashed line. The target group points to two tasks, one in AZ a and one in AZ b, each running orders-api with its own ENI, highlighted in yellow. Both tasks pull their image from ECR and send logs through the awslogs driver to CloudWatch Logs.](../images/aws-ecs/1796033388114-962735190.png)

*The service keeps tasks alive. The load balancer only sends traffic to tasks that pass health checks.*

```bash
aws ecs create-cluster --cluster-name logistics-prod
aws ecs register-task-definition --cli-input-json file://orders-api-taskdef.json

aws ecs create-service \
  --cluster logistics-prod \
  --service-name orders-api \
  --task-definition orders-api:7 \
  --desired-count 3 \
  --launch-type FARGATE \
  --network-configuration "awsvpcConfiguration={subnets=[subnet-0a1b2c3d4e5f60718,subnet-0b2c3d4e5f6071829],securityGroups=[sg-0c3d4e5f607182930],assignPublicIp=DISABLED}" \
  --load-balancers "targetGroupArn=arn:aws:elasticloadbalancing:ap-south-1:123456789012:targetgroup/orders-api-tg/6d0ecf831eec9f09,containerName=orders-api,containerPort=8080" \
  --health-check-grace-period-seconds 60 \
  --deployment-configuration "minimumHealthyPercent=100,maximumPercent=200,deploymentCircuitBreaker={enable=true,rollback=true}" \
  --enable-execute-command
```

*Tasks run in two private subnets in different Availability Zones. The target group must use target type ip for awsvpc tasks.*

A few minutes later, check the service. The query trims the output to the fields that matter.

```bash
aws ecs describe-services --cluster logistics-prod --services orders-api \
  --query 'services[0].{status:status,desired:desiredCount,running:runningCount,pending:pendingCount,events:events[0:3].message}'
```

On Samar's account it looked like this; task IDs and ARNs will differ for you.

```plaintext
{
    "status": "ACTIVE",
    "desired": 3,
    "running": 3,
    "pending": 0,
    "events": [
        "(service orders-api) has reached a steady state.",
        "(service orders-api) registered 3 targets in (target-group arn:aws:elasticloadbalancing:ap-south-1:123456789012:targetgroup/orders-api-tg/6d0ecf831eec9f09)",
        "(service orders-api) has started 3 tasks: (task 4f1c9e2a) (task 9a2e7b10) (task c7d05f3e)."
    ]
}
```

---

## 6. Deployments, Rollback and Debugging

A deploy on ECS is just a new task definition revision plus `update-service`. With `minimumHealthyPercent=100` and `maximumPercent=200`, ECS starts the new tasks first and stops the old ones only after the new ones are healthy.

![Rolling deployment flow. Top row: update-service with revision 8, then new tasks start while the old ones keep serving, then health checks on the container and the ALB, highlighted in yellow. Below are two outcomes: on pass, the old tasks are drained and the service reaches steady state on revision 8, shown in black. If checks keep failing, the circuit breaker rolls back to revision 7, shown in grey.](../images/aws-ecs/1796033389221-994420313.png)

*The old version keeps serving until the new one proves itself.*

```bash
aws ecs register-task-definition --cli-input-json file://orders-api-taskdef.json
aws ecs update-service --cluster logistics-prod --service orders-api --task-definition orders-api:8
aws ecs wait services-stable --cluster logistics-prod --services orders-api
```

*The wait command returns when the service is stable, which makes it handy at the end of a CI pipeline.*

The **deployment circuit breaker** counts tasks that fail to start or fail health checks. When the count passes its threshold, it marks the deployment failed and, with rollback on, returns to the last completed deployment. ECS also supports blue/green deployments for services that need a full second environment and an instant switch.

#### When tasks keep stopping

```bash
aws ecs list-tasks --cluster logistics-prod --service-name orders-api --desired-status STOPPED
aws ecs describe-tasks --cluster logistics-prod --tasks 0b7e2d41c9a84f1e8d3a5c6b7e8f9a01 \
  --query 'tasks[0].{reason:stoppedReason,exit:containers[0].exitCode}'
aws logs tail /ecs/orders-api --since 15m
```

*Find a stopped task, read why it stopped, then read its logs.*

```plaintext
{
    "reason": "Essential container in task exited",
    "exit": 1
}
```

| Stopped reason or error | Usual cause | Where to look |
|---|---|---|
| CannotPullContainerError | Wrong image tag, or no route to ECR from a private subnet | Image URI, NAT gateway or VPC endpoints, execution role |
| ResourceInitializationError | Cannot fetch secrets or reach the logs endpoint | Execution role permissions, networking |
| Essential container in task exited | The app crashed on start | aws logs tail on the task's log group |
| Task failed ELB health checks | Wrong health path, port or slow start | Target group settings, grace period |

For a live look inside a running container, **ECS Exec** opens a shell through Session Manager, with no SSH and no open ports. It needs `--enable-execute-command` on the service, SSM permissions on the task role and the Session Manager plugin on your laptop.

```bash
aws ecs execute-command --cluster logistics-prod --task 4f1c9e2a7d6b4c0e9f8a1b2c3d4e5f60 \
  --container orders-api --interactive --command "/bin/sh"
```

---

## 7. Samar's Bad Deploy, Replayed Properly

Two months after the move, the same mistake happened again: an orders image went out without a required variable. This time it was a non event.

1. **Deploy:** the pipeline registers `orders-api:8` and calls `update-service` at 6:52 PM.
2. **Start alongside:** ECS launches three new tasks while the three tasks on revision 7 keep serving riders.
3. **Fail safely:** the new tasks exit with code 1, so they never become healthy targets and receive no traffic.
4. **Trip the breaker:** after repeated failures the circuit breaker marks the deployment failed and rolls back to revision 7.
5. **Alert:** the pipeline's `aws ecs wait services-stable` step fails, and Slack shows a failed deploy.
6. **Fix:** Samar reads `aws logs tail /ecs/orders-api`, sees the missing variable, adds it and ships revision 9 at 7:20 PM.

> 💡 **What changed**
> 
> The bug was identical. The difference was the order of operations. Compose stopped the old container first and hoped the new one would work. ECS started the new tasks first and only removed the old ones after proof. Riders saw nothing, and the support line stayed quiet.

---

## 8. Common Myths

**✅ Pros**

- Reality: ECS runs large production fleets and covers most container needs on AWS.
- Reality: the ECS control plane is free; you pay for EC2 or Fargate capacity.
- Reality: ECS works on EC2 too, with GPUs and custom AMIs when needed.
- Reality: tasks are plain OCI containers, so images move easily to EKS or anywhere else.

**❌ Cons**

- Myth: ECS is a toy and serious teams always need Kubernetes.
- Myth: ECS charges a fee per cluster like a managed Kubernetes control plane.
- Myth: ECS means Fargate only.
- Myth: using ECS locks your images to AWS forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the latest image tag | Tasks started later pull a different image than the deploy you tested | Pin a version tag or image digest per revision |
| Putting app permissions on the execution role | The app gets access denied, or ECS gets too much power | Execution role for ECS, task role for the app |
| Private subnets with no NAT or VPC endpoints | CannotPullContainerError on every task | Add a NAT gateway or endpoints for ECR, S3 and CloudWatch Logs |
| No health check grace period for slow apps | Healthy but slow tasks are killed in a loop | Set a grace period and startPeriod that match boot time |
| Circuit breaker left off | A bad deploy keeps retrying for a long time | Enable it with rollback on every service |

---

## 10. Interview Questions on This Topic

ECS questions show up in most AWS focused DevOps interviews, usually next to a question about EKS.

| Question | What a strong answer includes |
|---|---|
| Task definition vs task vs service? | Versioned blueprint, running copy, controller that keeps desired count and deploys |
| Task role vs execution role? | ECS uses execution role for image, secrets, logs; app uses task role for AWS calls |
| EC2 launch type vs Fargate? | Who patches hosts, cost at scale, GPUs and special needs, per task billing |
| How does a rolling deploy avoid downtime? | minimumHealthyPercent, maximumPercent, health checks, circuit breaker with rollback |
| ECS or EKS? | AWS native simplicity and free control plane vs Kubernetes portability and ecosystem |

#### A weak answer and a strong one

> ECS is Amazon's Docker service where you run containers on AWS.

> ECS is AWS's container orchestrator with a free control plane. I define a versioned task definition with two IAM roles, run it as a service behind an ALB on Fargate, and deploy with minimum healthy at 100 percent and the circuit breaker with rollback on. When we moved nine services off Docker Compose, a bad image that once caused 25 minutes of downtime was rolled back automatically with no rider impact.

The strong answer names the moving parts, shows how safe deploys work and closes with a real before and after.

---

## 11. Try This Today

Run a container on ECS Fargate in about 30 minutes. Fargate is not in the always free tier, but a small task for an hour costs only a few rupees.

- **Create:** in the ECS console, create a cluster with Fargate, then a task definition for `public.ecr.aws/nginx/nginx:stable` with 0.25 vCPU and 0.5 GB.
- **Run:** create a service with desired count 1 in a public subnet with a public IP, and a security group that allows port 80 from your IP.
- **Check:** open the task's public IP in a browser, then run `aws ecs describe-services` and read the events.
- **Break it:** register a revision with a wrong image tag, update the service and watch the stopped reason say CannotPullContainerError.
- **Clean up:** set desired count to 0, delete the service and the cluster.

---

## 12. Key Takeaways

- ECS is AWS's own container orchestrator with a free control plane; you pay for EC2 or Fargate.
- Task definitions are versioned blueprints, tasks are running copies and services keep the desired count.
- Use awsvpc networking, and keep the execution role and the task role separate.
- Rolling deploys with minimum healthy at 100 percent and the circuit breaker with rollback stop bad releases from causing outages.
- stoppedReason, service events and the awslogs log group explain almost every failing task.
- Next up is **EKS**, which shows how AWS runs managed Kubernetes when you need the Kubernetes API and its ecosystem.
