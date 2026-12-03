# Deploy a Microservices Application

*AWS › Real-World Scenarios*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-deploy-a-microservices-application

Laksh was the only DevOps engineer at an edtech company in Noida. The product had grown out of a monolith into four services: users, courses, payments and notifications. All four ran with Docker Compose on a single m5.xlarge EC2 instance. Every release meant `docker compose pull` and `docker compose up -d`, and every release brought 4 to 6 minutes of errors while containers restarted. With three releases a week, students had learned to expect a broken app on Tuesday evenings.

Then came board exam results day. Traffic tripled, and a memory leak in the notifications service grew until the instance ran out of RAM. The Linux OOM killer picked a victim, and it picked the payments container. For 38 minutes nobody could buy a course. The finance team later put the lost sales at about ₹6.2 lakh. One leaky service had taken down an unrelated one, simply because they shared a machine.

Laksh moved the four services to Amazon ECS on AWS Fargate. This lesson follows that migration step by step.

![Map of this topic. At the top is Deploy a Microservices Application. Below it are six parts: pick a platform, ECS, Fargate or EKS. Safe deployments with rolling updates and rollback. Images and tasks, ECR and task definitions. Scaling and logs, per service and not per box. Routing and discovery with the ALB and Service Connect. And interview questions on design and failure.](../images/aws-deploy-a-microservices-application/1796024163239-225120060.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Deploying Microservices on AWS Means

> 💡 **In one line**
> 
> Deploying a microservices application means giving every service its own image, its own resource limits, its own scaling and its own release, while a load balancer and service discovery tie them together into one product for the user.

Splitting code into services is only half the job. If all services still share one machine, one deploy script and one pool of memory, you have a distributed monolith: all the complexity of microservices and none of the isolation.

On AWS the building blocks are an image registry (Amazon ECR), a container orchestrator (Amazon ECS or Amazon EKS), a place to run containers (Fargate or EC2), an Application Load Balancer for public traffic, and service discovery for traffic between services.

---

## 2. Choosing a Platform

| Option | You manage | Good fit | Watch out for |
|---|---|---|---|
| ECS on Fargate | Task definitions and services only | Small teams, a handful to dozens of services | Higher price per vCPU than well packed EC2 |
| ECS on EC2 | Instances, AMIs and capacity providers | Steady load where packing tasks saves money | Patching and scaling the instances yourself |
| Amazon EKS | Kubernetes manifests, add ons, upgrades | Teams already on Kubernetes or needing its ecosystem | Cluster fee and more moving parts to learn |
| AWS Lambda | Functions and triggers | Event driven pieces with short runs | 15 minute limit, different model from containers |

Laksh was one person running four services. ECS on Fargate meant no servers to patch, per task isolation, and a model close to Docker Compose. That is a sensible default until there is a clear reason for Kubernetes.

---

## 3. The Target Architecture

![Architecture from top to bottom. Students, shown in black, reach app.learnhub.in. Traffic goes to the Application Load Balancer, highlighted in yellow, which uses path based rules. It forwards /api/users/* to the users service, /api/courses/* to the courses service and /api/payments/* to the payments service. The courses and payments services both call the notifications service through Service Connect. The notifications service, also yellow, is internal and has no load balancer rule.](../images/aws-deploy-a-microservices-application/1796024164090-776981501.png)

*Public traffic enters through one load balancer. Service to service calls never leave the private network.*

- **One ECS cluster, four ECS services:** each service runs its own tasks with its own CPU and memory limits.
- **Private subnets:** tasks get private IPs only. The ALB sits in public subnets.
- **Service Connect:** payments calls `http://notifications` and ECS routes the request to a healthy task, with retries and metrics.
- **Secrets Manager:** database passwords and API keys are injected at start, never baked into images.

---

## 4. Step 1: Build Images and Push to ECR

Each service gets a small, production only image. This multi stage Dockerfile is for the Node.js payments service.

```dockerfile
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build && npm prune --omit=dev

FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
USER 1000
EXPOSE 8080
CMD ["node", "dist/server.js"]
```

*The final stage has no build tools and runs as the non root node user, UID 1000.*

```bash
aws ecr create-repository --repository-name payments --image-tag-mutability IMMUTABLE

aws ecr get-login-password --region ap-south-1 \
  | docker login --username AWS --password-stdin 111122223333.dkr.ecr.ap-south-1.amazonaws.com

docker build -t 111122223333.dkr.ecr.ap-south-1.amazonaws.com/payments:3f9c2e1 .
docker push 111122223333.dkr.ecr.ap-south-1.amazonaws.com/payments:3f9c2e1
```

*Tag images with the Git commit, and make tags immutable so a tag always means one exact build.*

The login and push print output like this; digests and layer IDs will differ:

```plaintext
Login Succeeded
The push refers to repository [111122223333.dkr.ecr.ap-south-1.amazonaws.com/payments]
5f70bf18a086: Pushed
b2d6a3c4e1f7: Pushed
3f9c2e1: digest: sha256:9a1d6e0c3b7f2a4e8c5d1b0f6e3a9c7d2b8e4f1a6c0d3e9b5a7f2c4e1d8b6a03 size: 1572
```

---

## 5. Step 2: Write a Task Definition per Service

A **task definition** is the ECS version of a Compose service block: image, CPU, memory, ports, environment, secrets and logging.

```json
{
  "family": "payments",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "512",
  "memory": "1024",
  "executionRoleArn": "arn:aws:iam::111122223333:role/ecsTaskExecutionRole",
  "taskRoleArn": "arn:aws:iam::111122223333:role/payments-task",
  "containerDefinitions": [
    {
      "name": "payments",
      "image": "111122223333.dkr.ecr.ap-south-1.amazonaws.com/payments:3f9c2e1",
      "essential": true,
      "portMappings": [
        { "name": "payments-http", "containerPort": 8080, "protocol": "tcp", "appProtocol": "http" }
      ],
      "environment": [{ "name": "NOTIFY_URL", "value": "http://notifications" }],
      "secrets": [
        { "name": "DB_PASSWORD", "valueFrom": "arn:aws:secretsmanager:ap-south-1:111122223333:secret:prod/payments/db-AbC123" }
      ],
      "healthCheck": {
        "command": ["CMD-SHELL", "wget -q -O /dev/null http://localhost:8080/health || exit 1"],
        "interval": 15,
        "timeout": 5,
        "retries": 3,
        "startPeriod": 30
      },
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/payments",
          "awslogs-region": "ap-south-1",
          "awslogs-stream-prefix": "payments"
        }
      }
    }
  ]
}
```

*payments-task.json. Register it with aws ecs register-task-definition --cli-input-json file://payments-task.json.*

- **cpu and memory:** half a vCPU and 1 GB. A leak in this task can never take memory from another service.
- **Two roles:** the execution role lets ECS pull the image and read the secret; the task role is what the app itself can call in AWS.
- **Named port mapping:** Service Connect refers to `payments-http` by name.
- **awslogs:** every service writes to its own CloudWatch Logs group.

---

## 6. Step 3: Create Services Behind the Load Balancer

Fargate tasks use the awsvpc network mode, so the ALB target group must use the `ip` target type. Then a listener rule sends a path to that group.

```bash
aws elbv2 create-target-group --name payments-tg --protocol HTTP --port 8080 \
  --vpc-id vpc-0abc1234 --target-type ip --health-check-path /health

aws elbv2 create-rule \
  --listener-arn arn:aws:elasticloadbalancing:ap-south-1:111122223333:listener/app/learnhub-alb/50dc6c495c0c9188/f2f7dc8efc522ab2 \
  --priority 30 \
  --conditions Field=path-pattern,Values='/api/payments/*' \
  --actions Type=forward,TargetGroupArn=arn:aws:elasticloadbalancing:ap-south-1:111122223333:targetgroup/payments-tg/6d0ecf831eec9f09
```

```bash
aws ecs create-service \
  --cluster learnhub-prod \
  --service-name payments \
  --task-definition payments:14 \
  --desired-count 3 \
  --launch-type FARGATE \
  --network-configuration "awsvpcConfiguration={subnets=[subnet-0a1b2c3d,subnet-4e5f6a7b],securityGroups=[sg-0123abcd],assignPublicIp=DISABLED}" \
  --load-balancers "targetGroupArn=arn:aws:elasticloadbalancing:ap-south-1:111122223333:targetgroup/payments-tg/6d0ecf831eec9f09,containerName=payments,containerPort=8080" \
  --deployment-configuration "minimumHealthyPercent=100,maximumPercent=200,deploymentCircuitBreaker={enable=true,rollback=true}" \
  --service-connect-configuration file://service-connect.json \
  --health-check-grace-period-seconds 30
```

*Three tasks spread across two private subnets in different Availability Zones.*

```json
{
  "enabled": true,
  "namespace": "learnhub.local",
  "services": [
    {
      "portName": "payments-http",
      "clientAliases": [{ "port": 80, "dnsName": "payments" }]
    }
  ]
}
```

*service-connect.json. Other services in the namespace can now call http://payments.*

---

## 7. Step 4: Safe Deployments and Scaling

With `minimumHealthyPercent=100` and `maximumPercent=200`, ECS starts the new tasks first and stops old ones only after the new ones are healthy. The deployment circuit breaker watches for tasks that keep failing and rolls back on its own.

![Rolling deployment flow from top to bottom. A new revision, payments:15, is registered. ECS starts new tasks while the old ones keep serving. Then the question, highlighted in yellow: do the ALB and container health checks pass? If yes, the old tasks are drained and the rollout is COMPLETED, shown in black. If there are repeated failures, the grey circuit breaker rolls the service back to payments:14.](../images/aws-deploy-a-microservices-application/1796024165083-586444069.png)

*Users keep hitting healthy tasks the whole time. A bad release rolls itself back.*

Laksh wired this into GitHub Actions so a merge to main deploys only the service that changed:

```yaml
name: deploy-payments
on:
  push:
    branches: [main]
    paths: ["services/payments/**"]
permissions:
  id-token: write
  contents: read
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/github-deploy
          aws-region: ap-south-1
      - id: ecr
        uses: aws-actions/amazon-ecr-login@v2
      - name: Build and push
        run: |
          docker build -t "${{ steps.ecr.outputs.registry }}/payments:${GITHUB_SHA::7}" services/payments
          docker push "${{ steps.ecr.outputs.registry }}/payments:${GITHUB_SHA::7}"
          echo "IMAGE=${{ steps.ecr.outputs.registry }}/payments:${GITHUB_SHA::7}" >> "$GITHUB_ENV"
      - id: render
        uses: aws-actions/amazon-ecs-render-task-definition@v1
        with:
          task-definition: services/payments/payments-task.json
          container-name: payments
          image: ${{ env.IMAGE }}
      - uses: aws-actions/amazon-ecs-deploy-task-definition@v2
        with:
          task-definition: ${{ steps.render.outputs.task-definition }}
          service: payments
          cluster: learnhub-prod
          wait-for-service-stability: true
```

*.github/workflows/deploy-payments.yml. OIDC means no long lived AWS keys are stored in GitHub.*

During a rollout you can watch both deployments side by side:

```bash
aws ecs describe-services --cluster learnhub-prod --services payments \
  --query 'services[0].deployments[].{status:status,rollout:rolloutState,running:runningCount,desired:desiredCount}' \
  --output json
```

```plaintext
[
    {
        "status": "PRIMARY",
        "rollout": "IN_PROGRESS",
        "running": 2,
        "desired": 3
    },
    {
        "status": "ACTIVE",
        "rollout": "COMPLETED",
        "running": 3,
        "desired": 3
    }
]
```

*Mid rollout: the new PRIMARY deployment has 2 of 3 tasks up, and the old one is still serving.*

Each service also scales on its own. Payments tracks 60% average CPU between 3 and 12 tasks:

```bash
aws application-autoscaling register-scalable-target \
  --service-namespace ecs \
  --resource-id service/learnhub-prod/payments \
  --scalable-dimension ecs:service:DesiredCount \
  --min-capacity 3 --max-capacity 12

aws application-autoscaling put-scaling-policy \
  --service-namespace ecs \
  --resource-id service/learnhub-prod/payments \
  --scalable-dimension ecs:service:DesiredCount \
  --policy-name payments-cpu-60 \
  --policy-type TargetTrackingScaling \
  --target-tracking-scaling-policy-configuration '{"TargetValue":60.0,"PredefinedMetricSpecification":{"PredefinedMetricType":"ECSServiceAverageCPUUtilization"},"ScaleOutCooldown":60,"ScaleInCooldown":300}'
```

> **Note**
> 
> ECS also offers built in blue/green deployments for services that need an instant switch and a bake period before old tasks go away. Rolling updates with the circuit breaker are enough for most services.

---

## 8. Laksh's Results Day, Replayed Properly

1. **Images:** four ECR repositories with immutable tags from the Git commit.
2. **Tasks:** one task definition per service with its own CPU, memory, secrets and log group.
3. **Routing:** one ALB with three path rules; notifications reachable only through Service Connect.
4. **Releases:** rolling updates with the circuit breaker, triggered per service from GitHub Actions.
5. **Scaling:** target tracking on every public service, with minimum counts set before results day.
6. **Alarms:** on 5xx errors at the ALB, unhealthy target counts and tasks stopping unexpectedly.

On the next results day traffic rose 2.3 times and payments scaled from 3 to 9 tasks on its own. The notifications leak was still there, but now it only hit its own 1 GB limit, the task was replaced, and nothing else noticed. Releases went out during working hours with zero failed requests, and a bad build in March rolled itself back in 7 minutes before anyone was paged.

> 💡 **What changed**
> 
> The services were the same code. What changed was the boundary around each one: its own limits, its own deploys and its own scaling. A failure now stops at the edge of the service that caused it.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a few services run well on ECS with Fargate without any Kubernetes.
- Reality: isolation comes from separate tasks and limits, not from separate repositories.
- Reality: rolling updates with health checks give zero downtime releases.
- Reality: services should find each other by name through Service Connect or Cloud Map.

**❌ Cons**

- Myth: microservices on AWS always need EKS.
- Myth: splitting the code is enough to get isolation.
- Myth: some downtime during deploys is unavoidable.
- Myth: services should call each other through the public load balancer.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying the latest tag | Nobody knows what is running, rollback is guesswork | Immutable tags from the Git commit |
| Target group type instance with Fargate | Service creation fails or targets never register | Use target type ip for awsvpc tasks |
| Secrets as plain environment values | Passwords show up in the console and in Git | Use the secrets field with Secrets Manager |
| Health check grace too short | Slow starting tasks are killed in a loop | Set a grace period longer than startup time |
| All services deployed together | One bad change blocks every release | One pipeline per service, triggered by its path |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How would you deploy five microservices on AWS? | ECR, ECS on Fargate or EKS with reasons, ALB path rules, service discovery, per service pipelines |
| How do services talk to each other? | Service Connect or Cloud Map names inside private subnets, not the public ALB |
| How do you release without downtime? | Rolling update with min 100 and max 200 percent, health checks, circuit breaker or blue/green |
| One service leaks memory. What protects the others? | Separate tasks with their own memory limits; ECS replaces the failing task |
| ECS or EKS? | Team skills, need for Kubernetes tooling, operational load, cost |

#### A weak answer and a strong one

> I would put all the containers on an EC2 instance with Docker Compose and use a load balancer in front.

> Each service gets its own ECR repository with immutable tags and its own ECS service on Fargate, in private subnets, with CPU and memory limits. An ALB routes public paths, and Service Connect handles internal calls by name. Deploys are rolling with the circuit breaker, one GitHub Actions pipeline per service using OIDC, and each service scales on its own metric. When we did this, a memory leak in one service stopped taking down payments.

---

## 11. Try This Today

Run a two service app on ECS in about an hour. Fargate and load balancers are not in the always free tier, but tiny tasks for one hour cost only a few rupees, and new account free tier credits cover it. Delete everything when you finish.

- **Create:** an ECS cluster in the console and two task definitions using public images such as `nginx` and `httpd`, 0.25 vCPU and 0.5 GB each.
- **Expose:** an ALB with two target groups of type ip and path rules `/a/*` and `/b/*`.
- **Deploy:** change one task definition, update its service, and watch both deployments with `describe-services`.
- **Clean up:** delete the services, ALB, target groups and cluster.

---

## 12. Key Takeaways

- Microservices need isolation in runtime, limits, releases and scaling, not just in code.
- ECS on Fargate is a strong default for small teams; choose EKS when Kubernetes itself is the need.
- One ALB routes public paths, while Service Connect handles calls between services.
- Rolling updates with health checks and the circuit breaker give zero downtime and automatic rollback.
- Immutable image tags and one pipeline per service keep every release traceable.
- Next up is **Handle Traffic Spikes**, which shows how to prepare these services for sudden surges like sale days and results days.
