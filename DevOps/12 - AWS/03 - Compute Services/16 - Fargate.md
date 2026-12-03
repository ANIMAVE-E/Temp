# Fargate

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-fargate

Kartik was the only platform engineer at a quick commerce startup in Pune. The orders API ran on Amazon ECS with the EC2 launch type: eight m6i.large instances in the Mumbai region, an Auto Scaling group, and an AMI that had to be patched every month. Patch day ate a full Saturday. The cluster sat at about 30% CPU most of the day, yet the compute bill was close to ₹1.6 lakh a month.

Then came a Sunday cricket final and a 50% off campaign. At 8:40 PM the service tried to add six more tasks. ECS replied with an event Kartik still remembers: *unable to place a task because no container instance met all of its requirements*. The instances were full, and the Auto Scaling group took seven minutes to bring new ones online. For eleven minutes checkout failed for about 2,300 orders. The containers were fine. The servers under them were the bottleneck. On Monday Kartik started reading about Fargate.

![Map of this topic. Fargate points to six parts: serverless containers with no EC2 hosts to patch, task definitions with CPU, memory and two roles, how a task runs in a micro VM with its own ENI, Spot and EKS, sizing and billing per second, and interview questions.](../images/aws-fargate/1796032784038-291436657.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Fargate Actually Is

> 💡 **In one line**
> 
> AWS Fargate is a serverless compute engine for containers: you describe how much CPU and memory a task or pod needs, and AWS runs it on infrastructure you never see, patch or scale.

Fargate is not an orchestrator. It does not replace Amazon ECS or Amazon EKS. It is a place for their workloads to run. With ECS you pick Fargate as the launch type or capacity provider. With EKS you create a **Fargate profile** and matching pods run on Fargate instead of on your worker nodes.

There is no EC2 instance in your account, no AMI to patch and no cluster capacity to plan. You still own the image, the task definition, the networking and the IAM permissions.

---

## 2. Fargate Compared With EC2 and Lambda

|  | ECS or EKS on EC2 | Fargate | Lambda |
|---|---|---|---|
| What you manage | Instances, AMIs, patching, capacity | Task size, image, networking | Function code and config |
| Unit of work | Container on a shared host | Task or pod in its own micro VM | Function invocation |
| Billing | Whole instance per second while it runs | vCPU and memory per second, 1 minute minimum | Requests plus GB seconds |
| Max run time | No limit | No limit | 15 minutes per invocation |
| GPUs and privileged containers | Supported | Not supported | Not supported |

Fargate costs more per vCPU hour than a well packed EC2 instance. It saves money when hosts would sit half empty, as Kartik's did, and it saves every patch day.

---

## 3. How a Fargate Task Runs

When the ECS service asks for a task, the scheduler picks one of your subnets and AWS starts an isolated micro VM for that one task. It shares a kernel with no other task.

![How a Fargate task runs, top to bottom. An ECS service with desired count 6 sends work to the ECS scheduler, which picks a subnet and capacity. The scheduler starts a Fargate task, highlighted in yellow, which has its own micro VM and kernel. The task connects to three things: ECR, where the image is pulled using the execution role; an ENI in your subnet with a private IP and security group; and CloudWatch Logs through the awslogs driver. The ENI is registered in an ALB target group by its IP, shown as the black outcome node.](../images/aws-fargate/1796032785020-548181478.png)

*Each task gets its own micro VM and its own network interface inside your VPC.*

- **awsvpc networking only:** every task gets an elastic network interface (ENI) with a private IP from your subnet and its own security group. That is why ALB target groups for Fargate must use target type `ip`, not `instance`.
- **Image pull:** the Fargate agent pulls the image using the **task execution role**. In a private subnet it needs a NAT gateway or VPC endpoints for ECR and S3.
- **Ephemeral storage:** 20 GiB by default on platform version 1.4.0, configurable up to 200 GiB. It is deleted when the task stops.

---

## 4. Sizing and Billing

A Fargate task must use one of the supported CPU and memory combinations. You set them at task level in the task definition.

| Task CPU | vCPU | Memory you can choose |
|---|---|---|
| 256 | 0.25 | 512 MiB, 1 GB or 2 GB |
| 512 | 0.5 | 1 GB to 4 GB in 1 GB steps |
| 1024 | 1 | 2 GB to 8 GB in 1 GB steps |
| 2048 | 2 | 4 GB to 16 GB in 1 GB steps |
| 4096 | 4 | 8 GB to 30 GB in 1 GB steps |
| 8192 | 8 | 16 GB to 60 GB in 4 GB steps |
| 16384 | 16 | 32 GB to 120 GB in 8 GB steps |

You pay for the vCPU and memory you request, per second, with a one minute minimum, from the moment the image starts downloading until the task stops. Extra ephemeral storage above 20 GiB is billed separately. ARM64 (Graviton) tasks cost less than x86 for the same size, and prices differ by region, so check the pricing page before you estimate.

> **Note**
> 
> Right sizing matters more on Fargate than on EC2. A task sized at 2 vCPU that uses 0.4 vCPU pays for 2 vCPU every second. Turn on Container Insights and size from real numbers.

---

## 5. Writing a Fargate Task Definition

Here is the task definition Kartik wrote for the orders API, a Spring Boot service built as an ARM64 image.

```json
{
  "family": "orders-api",
  "requiresCompatibilities": ["FARGATE"],
  "networkMode": "awsvpc",
  "cpu": "512",
  "memory": "1024",
  "runtimePlatform": {
    "cpuArchitecture": "ARM64",
    "operatingSystemFamily": "LINUX"
  },
  "executionRoleArn": "arn:aws:iam::123456789012:role/ecsTaskExecutionRole",
  "taskRoleArn": "arn:aws:iam::123456789012:role/orders-api-task",
  "ephemeralStorage": { "sizeInGiB": 30 },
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
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/orders-api",
          "awslogs-region": "ap-south-1",
          "awslogs-stream-prefix": "orders"
        }
      },
      "healthCheck": {
        "command": ["CMD-SHELL", "curl -f http://localhost:8080/actuator/health || exit 1"],
        "interval": 30,
        "timeout": 5,
        "retries": 3,
        "startPeriod": 60
      },
      "stopTimeout": 60
    }
  ]
}
```

*taskdef.json for a 0.5 vCPU, 1 GB ARM64 task.*

- **requiresCompatibilities and networkMode:** `FARGATE` plus `awsvpc` are mandatory, and cpu with memory must be a valid pair from the table.
- **runtimePlatform:** ARM64 runs on Graviton. The image must be built for `linux/arm64`, or the container exits with *exec format error*.
- **executionRoleArn:** used by Fargate itself to pull the image, write logs and read the secret for `DB_PASSWORD`.
- **taskRoleArn:** used by your application code when it calls AWS APIs, for example to write to S3. Keep the two roles separate.
- **stopTimeout:** how long ECS waits after SIGTERM before SIGKILL. The maximum on Fargate is 120 seconds.

---

## 6. Deploying and Debugging from the CLI

Kartik kept the deploy as a small script. The cluster gets the two Fargate capacity providers first, then the service uses a mix of them.

```bash
#!/usr/bin/env bash
set -euo pipefail

CLUSTER="quickcart"
SERVICE="orders-api"
SUBNETS="subnet-0a1b2c3d4e5f60718,subnet-0f1e2d3c4b5a69788"
SG="sg-0123456789abcdef0"
TG_ARN="arn:aws:elasticloadbalancing:ap-south-1:123456789012:targetgroup/orders-api/6d0ecf831eec9f09"

aws ecs put-cluster-capacity-providers \
  --cluster "$CLUSTER" \
  --capacity-providers FARGATE FARGATE_SPOT \
  --default-capacity-provider-strategy capacityProvider=FARGATE,weight=1

aws ecs register-task-definition --cli-input-json file://taskdef.json

aws ecs create-service \
  --cluster "$CLUSTER" \
  --service-name "$SERVICE" \
  --task-definition orders-api \
  --desired-count 6 \
  --capacity-provider-strategy capacityProvider=FARGATE,base=2,weight=1 capacityProvider=FARGATE_SPOT,weight=3 \
  --platform-version LATEST \
  --network-configuration "awsvpcConfiguration={subnets=[$SUBNETS],securityGroups=[$SG],assignPublicIp=DISABLED}" \
  --load-balancers "targetGroupArn=$TG_ARN,containerName=orders-api,containerPort=8080" \
  --deployment-configuration "deploymentCircuitBreaker={enable=true,rollback=true},maximumPercent=200,minimumHealthyPercent=100" \
  --enable-execute-command

aws ecs wait services-stable --cluster "$CLUSTER" --services "$SERVICE"
echo "orders-api is stable"
```

*deploy-orders.sh. The circuit breaker rolls back a deployment whose tasks keep failing.*

Once the service is stable, check where a task is running. On Kartik's account the output looked like this; your IDs and zones will differ.

```bash
aws ecs list-tasks --cluster quickcart --service-name orders-api --query 'taskArns[0]' --output text
aws ecs describe-tasks --cluster quickcart --tasks 3f9c2a7e5b6d4e1f8a0b9c8d7e6f5a4b \
  --query 'tasks[0].[lastStatus,cpu,memory,platformVersion,availabilityZone,capacityProviderName]' --output text
```

```plaintext
arn:aws:ecs:ap-south-1:123456789012:task/quickcart/3f9c2a7e5b6d4e1f8a0b9c8d7e6f5a4b
RUNNING	512	1024	1.4.0	ap-south-1a	FARGATE
```

There is no host to SSH into, so for a live shell inside a container you use **ECS Exec**. It needs `--enable-execute-command` on the service, SSM permissions on the task role and the Session Manager plugin on your machine.

```bash
aws ecs execute-command --cluster quickcart \
  --task 3f9c2a7e5b6d4e1f8a0b9c8d7e6f5a4b \
  --container orders-api --interactive --command "/bin/sh"
```

```plaintext
The Session Manager plugin was installed successfully. Use the AWS CLI to start a session.

Starting session with SessionId: ecs-execute-command-0b7e9c1d2f3a4b5c6
sh-5.2$
```

---

## 7. Fargate Spot and Fargate on EKS

#### Fargate Spot

`FARGATE_SPOT` runs tasks on spare AWS capacity at a discount of up to 70% compared with regular Fargate. The catch is that AWS can take the capacity back. When it does, the task gets a SIGTERM and a two minute warning before it is stopped.

![Fargate Spot interruption flow in two rows. First row: AWS reclaims capacity and a Spot task is chosen. Then SIGTERM is sent with a 2 minute warning, highlighted in yellow. Then the app drains and finishes open requests. Second row: the ALB deregisters the task IP. Finally the service replaces the task and restores the desired count, shown in black.](../images/aws-fargate/1796032785802-277995766.png)

*A well behaved app handles SIGTERM, so a Spot interruption costs nothing but a replacement task.*

In Kartik's strategy, `base=2` keeps the first two tasks on regular Fargate. The remaining four are split by weight, one part FARGATE to three parts FARGATE_SPOT, so one more lands on FARGATE and three on Spot. If every Spot task is reclaimed at once, three tasks keep serving.

#### Fargate on EKS

On Amazon EKS you decide which pods go to Fargate with a **Fargate profile**. A profile matches pods by namespace and optional labels, and only private subnets can be used.

```yaml
apiVersion: eksctl.io/v1alpha5
kind: ClusterConfig
metadata:
  name: quickcart-eks
  region: ap-south-1
fargateProfiles:
  - name: fp-batch
    selectors:
      - namespace: batch
        labels:
          compute: fargate
```

*cluster.yaml. Create it with eksctl create fargateprofile -f cluster.yaml.*

Every Fargate pod gets its own node. On a cluster with two batch pods running, `kubectl get nodes` shows something like this:

```plaintext
NAME                                                     STATUS   ROLES    AGE   VERSION
fargate-ip-10-0-12-41.ap-south-1.compute.internal        Ready    <none>   3m    v1.33.4-eks-a1b2c3d
fargate-ip-10-0-13-87.ap-south-1.compute.internal        Ready    <none>   3m    v1.33.4-eks-a1b2c3d
```

EKS on Fargate does not support DaemonSets, privileged containers, `hostNetwork`, `hostPort` or GPUs. Logging uses a built in Fluent Bit router configured through a ConfigMap in the `aws-observability` namespace.

---

## 8. Kartik's Migration, Done Properly

Kartik moved the orders API over two weeks with zero downtime.

1. **Measure first:** Container Insights showed each task using about 0.3 vCPU and 700 MB at peak, so 0.5 vCPU with 1 GB was enough.
2. **Rebuild the image:** `docker buildx build --platform linux/arm64` produced a Graviton image, pushed to ECR with a new tag.
3. **Fix the network path:** the private subnets got VPC endpoints for `ecr.api`, `ecr.dkr`, `logs` and an S3 gateway endpoint, so tasks pull images without a NAT gateway.
4. **New target group:** target type `ip`, same health check path `/actuator/health`.
5. **Run side by side:** the Fargate service and the old EC2 service sat behind the same ALB listener with weighted target groups, 10% then 50% then 100%.
6. **Retire the hosts:** the EC2 Auto Scaling group went to zero, and patch Saturdays ended.

At the next big match, traffic tripled in ten minutes. New tasks were serving requests within about a minute of the scaling alarm, checkout never failed, and the monthly compute bill settled near ₹1.1 lakh, mostly thanks to right sizing, Graviton and Spot.

> 💡 **What changed**
> 
> The application did not change at all. Kartik stopped paying for and patching servers that were 70% idle, and capacity stopped being something to plan. The only new work was sizing tasks honestly and handling SIGTERM.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: Fargate is a compute option under ECS and EKS, not a separate orchestrator.
- Reality: Fargate is cheaper only when your EC2 hosts would sit underused; packed hosts can cost less.
- Reality: you still own the image, IAM roles, security groups and subnets.
- Reality: tasks can run for days; there is no Lambda style time limit.

**❌ Cons**

- Myth: Fargate competes with ECS and you must choose one.
- Myth: Fargate is always cheaper than EC2.
- Myth: with Fargate, AWS handles all of security for you.
- Myth: Fargate tasks must be short lived like Lambda functions.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Private subnet with no NAT or endpoints | Tasks stop with CannotPullContainerError | Add a NAT gateway or VPC endpoints for ECR, S3 and Logs |
| ALB target group of type instance | Tasks cannot register with the load balancer | Create the target group with target type ip |
| App permissions on the execution role | Roles get mixed and too broad | Put app permissions on the task role only |
| Only FARGATE_SPOT for a critical API | One capacity event stops every task | Keep a base on FARGATE and add Spot by weight |
| x86 image on an ARM64 task | Container exits with exec format error | Build with buildx for linux/arm64 |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Fargate? | Serverless compute for ECS and EKS, no hosts, pay per vCPU and memory per second |
| Fargate or EC2 launch type? | Utilisation, special hardware, team time, GPUs and privileged needs |
| Execution role vs task role? | Execution role for pulling images, logs and secrets; task role for app calls |
| Why must the target group be ip type? | awsvpc mode gives each task its own ENI and IP, there is no instance |
| How do you handle Fargate Spot? | Base on FARGATE, weights, SIGTERM handling, two minute warning |

#### A weak answer and a strong one

> Fargate is serverless, so you do not need servers and it is cheaper than EC2.

> Fargate is the serverless compute option for ECS and EKS. Each task runs in its own micro VM with its own ENI, and I pay for requested vCPU and memory per second. It is not always cheaper than EC2, so I pick it when hosts would be underused or when the team should not be patching AMIs. In my last project we ran a Spring Boot API on Graviton Fargate with two base tasks on FARGATE and the rest on FARGATE_SPOT, and the app drained on SIGTERM.

The strong answer corrects the cost myth, shows the networking model and backs it up with a real setup.

---

## 11. Try This Today

Run your first Fargate task in about 30 minutes. A 0.25 vCPU task with 512 MiB running for one hour costs about one US cent in Mumbai or North Virginia, and new accounts on the AWS Free Tier get credits that cover it easily.

- **Create a cluster:** in the ECS console, create a cluster named `lab` with AWS Fargate selected as the infrastructure.
- **Task definition:** use the public image `public.ecr.aws/nginx/nginx:stable`, 0.25 vCPU, 0.5 GB, port 80, launch type Fargate.
- **Run it:** run one task in a public subnet of the default VPC with a public IP and a security group that allows port 80 from your IP.
- **Inspect:** load the task's public IP in a browser, then run `aws ecs describe-tasks` and find the ENI and zone.
- **Clean up:** stop the task and delete the cluster.

---

## 12. Key Takeaways

- Fargate is serverless compute for ECS tasks and EKS pods, not a separate orchestrator.
- Each task runs in its own micro VM with its own ENI, so awsvpc mode and ip target groups are required.
- You pay per second for the vCPU and memory you request, so right sizing is where the savings are.
- The execution role pulls images and writes logs; the task role is for your application's AWS calls.
- FARGATE_SPOT gives up to 70% off with a two minute warning, so keep a base on FARGATE and handle SIGTERM.
- Next up is **Elastic Beanstalk**, which goes one step further and builds the load balancer, scaling and deployments for your app from a single command.
