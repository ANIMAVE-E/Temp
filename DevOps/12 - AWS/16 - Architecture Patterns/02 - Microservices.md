# Microservices

*AWS › Architecture Patterns*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-microservices

Ayaan was a senior engineer at a quick commerce startup in Hyderabad that delivered groceries in under 15 minutes across six cities. The whole backend was one Node.js application: catalog, cart, checkout, coupons, payments and delivery tracking, all in one repository and one deployment. Fourteen developers pushed to it. A full test and deploy took 45 minutes, so the team shipped only on Tuesdays.

On the night of the IPL final, the marketing team launched a "50% off on snacks" coupon at 7:30 PM. A badly written coupon query locked a table and pinned the CPU. Because coupons ran inside the same process as checkout, checkout died with it. For 22 minutes nobody in six cities could place an order. The finance team later estimated about ₹18 lakh in lost orders. In the post mortem the CTO asked Ayaan a simple question: "Why can a coupon bug stop people from paying?"

![Map of this topic. A black header node reads Microservices and points to six parts in a dashed box. Monolith or microservices, when splitting pays off, in yellow. How services talk, REST, SNS and SQS, in yellow. Service boundaries, one team and one database, in white. Shipping alone, one pipeline per service, in white. Running on AWS, ECS Fargate and ALB paths, in white. Interview questions, what they really ask, in grey.](../images/aws-microservices/1796023982513-141469254.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Microservices Are

> 💡 **In one line**
> 
> Microservices is a way of building an application as a set of small services, each owning one business capability and its own data, each deployed on its own, and talking to the others only through APIs or events.

In the three-tier design from the last topic, the application tier was one program. Microservices split that tier into many programs. Checkout becomes one service, coupons another, catalog a third. Each runs in its own containers, scales on its own and can fail without dragging the others down.

- **Small and focused:** one service, one job, such as coupons or delivery tracking.
- **Owns its data:** no other service reads its tables directly.
- **Independently deployable:** the coupons team can ship at 3 PM on a Thursday without asking anyone.
- **Talks through contracts:** HTTP APIs or events with a clear, versioned shape.

---

## 2. Monolith or Microservices: When Splitting Pays Off

Microservices are not automatically better. They trade code complexity for operational complexity. This table is the honest comparison.

|  | Monolith | Microservices |
|---|---|---|
| Deploying | One build, one deploy, everyone waits | Each service ships on its own schedule |
| Failure blast radius | One bug can take down everything | A failing service can be isolated |
| Scaling | Scale the whole app even if one part is hot | Scale only the busy service |
| Debugging | One process, one log, one stack trace | Requests cross many services; needs tracing |
| Data consistency | One database transaction | Eventual consistency across services |
| Best for | Small teams, early products | Several teams, clear domains, real scaling needs |

A good rule of thumb: if one team of five can own the whole codebase comfortably, a well structured monolith is usually the faster choice. Ayaan's company had three teams stepping on each other in one repo, and one module's bug had already cost real money. That is when splitting pays off.

---

## 3. Drawing Service Boundaries

The hardest part is not the AWS setup. It is deciding where one service ends and the next begins. Good boundaries follow business capabilities, the same lines a product manager would draw: checkout, coupons, catalog, delivery.

![Microservices layout. A black box, the customer app on web and mobile, sends traffic to an Application Load Balancer that routes by URL path. The load balancer forwards to three services side by side: the checkout service on /api/checkout in yellow, the coupons service on /api/coupons, and the catalog service on /api/catalog. Below each service is its own grey data store: Aurora PostgreSQL holding only orders for checkout, DynamoDB holding only coupons, and RDS PostgreSQL holding only products for catalog.](../images/aws-microservices/1796023984109-835573535.png)

*One load balancer in front, independent services behind it, and every service with a database nobody else touches.*

- **Database per service:** if checkout reads the coupons table directly, a schema change in coupons breaks checkout. Each service exposes its data only through its API or events.
- **Pick the right store:** coupons are simple key lookups, so DynamoDB fits. Orders need transactions, so a relational database fits.
- **One owning team:** every service has a named team that builds it, runs it and gets paged for it.

---

## 4. Running Services on ECS Fargate

On AWS the common homes for microservices are Amazon ECS, Amazon EKS and AWS Lambda. Ayaan chose ECS on Fargate, so nobody had to manage servers. Each service gets a task definition, which describes its container:

```json
{
  "family": "coupons",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "512",
  "memory": "1024",
  "runtimePlatform": { "cpuArchitecture": "ARM64", "operatingSystemFamily": "LINUX" },
  "executionRoleArn": "arn:aws:iam::111122223333:role/ecsTaskExecutionRole",
  "taskRoleArn": "arn:aws:iam::111122223333:role/coupons-task",
  "containerDefinitions": [
    {
      "name": "coupons",
      "image": "111122223333.dkr.ecr.ap-south-1.amazonaws.com/coupons:1.4.2",
      "essential": true,
      "portMappings": [{ "containerPort": 8080, "protocol": "tcp" }],
      "environment": [{ "name": "COUPONS_TABLE", "value": "coupons-prod" }],
      "healthCheck": {
        "command": ["CMD-SHELL", "curl -f http://localhost:8080/health || exit 1"],
        "interval": 15,
        "timeout": 5,
        "retries": 3
      },
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/coupons",
          "awslogs-region": "ap-south-1",
          "awslogs-stream-prefix": "coupons"
        }
      }
    }
  ]
}
```

*coupons-task.json: half a vCPU, 1 GB memory, an Arm64 image, its own IAM task role and its own log group.*

- **taskRoleArn:** the IAM role the code runs as. The coupons role can touch the coupons table and nothing else.
- **healthCheck:** ECS replaces the task if `/health` fails three times in a row.
- **awslogs:** sends every line the container prints to its own CloudWatch log group.

Register it and create the service with a deployment circuit breaker, which rolls back automatically if new tasks keep failing:

```bash
aws ecs register-task-definition --cli-input-json file://coupons-task.json

aws ecs create-service \
  --cluster shop-prod \
  --service-name coupons \
  --task-definition coupons \
  --desired-count 2 \
  --launch-type FARGATE \
  --network-configuration 'awsvpcConfiguration={subnets=[subnet-0a1b2c3d4e5f60718,subnet-0f1e2d3c4b5a69788],securityGroups=[sg-0c4e6a8b0d2f41357],assignPublicIp=DISABLED}' \
  --load-balancers 'targetGroupArn=arn:aws:elasticloadbalancing:ap-south-1:111122223333:targetgroup/coupons/3b9f1c7e2a5d8e40,containerName=coupons,containerPort=8080' \
  --deployment-configuration 'deploymentCircuitBreaker={enable=true,rollback=true}'
```

#### Routing a path to the new service

Ayaan did not rewrite everything at once. Using the *strangler fig* approach, the monolith stayed the default target, and one ALB listener rule at a time sent a path to a new service:

```bash
aws elbv2 create-rule \
  --listener-arn arn:aws:elasticloadbalancing:ap-south-1:111122223333:listener/app/shop-prod/50dc6c495c0c9188/f2f7dc8efc522ab2 \
  --priority 10 \
  --conditions Field=path-pattern,Values='/api/coupons/*' \
  --actions Type=forward,TargetGroupArn=arn:aws:elasticloadbalancing:ap-south-1:111122223333:targetgroup/coupons/3b9f1c7e2a5d8e40 \
  --query 'Rules[0].[Priority,Conditions[0].PathPatternConfig.Values[0],Actions[0].Type]' \
  --output text
```

The output from Ayaan's account looked like this; your ARNs and values will differ:

```plaintext
10    /api/coupons/*    forward
```

Then a quick health view across services:

```bash
aws ecs describe-services --cluster shop-prod --services coupons checkout catalog \
  --query 'services[].[serviceName,runningCount,desiredCount,deployments[0].rolloutState]' \
  --output text
```

```plaintext
coupons     2    2    COMPLETED
checkout    4    4    COMPLETED
catalog     3    3    COMPLETED
```

---

## 5. How Services Talk to Each Other

| Style | AWS options | Use it when | Watch out for |
|---|---|---|---|
| Synchronous request | HTTP through ALB, ECS Service Connect, Amazon VPC Lattice, API Gateway | The caller needs the answer right now, such as price of a cart | Chains of calls multiply latency and failures |
| Asynchronous message | Amazon SQS queues | Work can happen a little later, such as sending an SMS | Consumers must handle duplicates |
| Publish and subscribe | Amazon SNS topics, Amazon EventBridge | Many services care about one fact, such as order placed | Event shapes become a contract to version |

Ayaan moved everything that did not need to finish before the customer saw "Order placed" out of the request path. Checkout saves the order, publishes one event and replies. Loyalty points and notifications happen a second later.

![Asynchronous order flow in two rows. Top row, left to right: checkout saves the order and replies fast. It publishes to an SNS topic called order-placed, in yellow. The topic fans out to SQS queues for loyalty and notifications. Bottom row: workers process at their own pace, leading to a black box saying one slow service never blocks checkout.](../images/aws-microservices/1796023985569-117502562.png)

*With SNS and SQS in between, a slow loyalty service only grows a queue. It cannot stop checkout.*

> **Note**
> 
> Older guides mention AWS App Mesh for service to service traffic. AWS has discontinued it, so new ECS setups use ECS Service Connect and cross account or mixed compute setups look at Amazon VPC Lattice. You will see SNS, SQS and EventBridge in depth in the next topic.

---

## 6. Shipping Each Service on Its Own

Independent deploys are the main payoff, so each service gets its own pipeline that runs only when its folder changes:

```yaml
name: deploy-coupons

on:
  push:
    branches: [main]
    paths:
      - "services/coupons/**"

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
          role-to-assume: arn:aws:iam::111122223333:role/github-deploy-coupons
          aws-region: ap-south-1
      - uses: aws-actions/amazon-ecr-login@v2
        id: ecr
      - name: Build and push image
        env:
          REGISTRY: ${{ steps.ecr.outputs.registry }}
        run: |
          docker build -t "$REGISTRY/coupons:$GITHUB_SHA" services/coupons
          docker push "$REGISTRY/coupons:$GITHUB_SHA"
      - uses: aws-actions/amazon-ecs-render-task-definition@v1
        id: render
        with:
          task-definition: services/coupons/task-definition.json
          container-name: coupons
          image: ${{ steps.ecr.outputs.registry }}/coupons:${{ github.sha }}
      - uses: aws-actions/amazon-ecs-deploy-task-definition@v2
        with:
          task-definition: ${{ steps.render.outputs.task-definition }}
          service: coupons
          cluster: shop-prod
          wait-for-service-stability: true
```

*.github/workflows/deploy-coupons.yml: GitHub OIDC instead of stored keys, a new image tagged with the commit, and a rolling ECS deploy.*

- **paths:** a change to the catalog folder never redeploys coupons.
- **id-token: write:** lets GitHub get short lived AWS credentials through OIDC, so no access keys live in the repo.
- **wait-for-service-stability:** the job fails if the new tasks never become healthy, and the circuit breaker rolls back.

---

## 7. Ayaan's Migration, Step by Step

1. **Pick the riskiest module:** coupons, because it had already caused an outage and changed every week.
2. **Give it its own data:** copied coupon data into a DynamoDB table and made the monolith call the new API instead of the table.
3. **Run it on Fargate:** two tasks behind the existing ALB, with its own log group, alarms and IAM role.
4. **Shift traffic:** added the `/api/coupons/*` listener rule and watched error rates for a day.
5. **Go async:** checkout published an order-placed event so loyalty and notifications left the request path.
6. **Trace it:** turned on AWS X-Ray tracing so one slow request could be followed across services.

Four months later checkout, coupons, catalog and delivery tracking were separate services. Deploys went from once a week to about 30 a week. At the next big cricket final, the marketing team launched another flash coupon and the coupons service hit its CPU limit for six minutes. ECS scaled it from 2 to 8 tasks. Coupons got slower for a few minutes, checkout kept taking orders the whole time, and nobody had to wake Ayaan.

> 💡 **What changed**
> 
> The coupon bug could still happen. What changed is the blast radius. A problem in one service now stays in that service, because it has its own process, its own database and its own scaling.

---

## 8. Common Myths

**✅ Pros**

- Reality: a clean monolith is often the right start; split when teams and load demand it.
- Reality: services sharing one database are a distributed monolith, with the costs of both.
- Reality: Kubernetes is one option; ECS, Fargate and Lambda run microservices well too.
- Reality: microservices add network calls, so tracing and timeouts become mandatory.

**❌ Cons**

- Myth: every new product should start with microservices.
- Myth: splitting the code is enough even if all services share one database.
- Myth: you need Kubernetes to run microservices.
- Myth: microservices automatically make an app faster.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sharing one database across services | A schema change in one breaks the others | One database per service, data shared through APIs or events |
| Long chains of synchronous calls | Latency adds up and one failure cascades | Keep chains short; move side work to queues |
| No timeouts or retries with backoff | Slow services hang every caller | Set timeouts, retries with jitter and circuit breakers |
| Splitting into too many tiny services | Ten services for one team to run | Start with a few services along clear business lines |
| No tracing or correlation IDs | Nobody can follow a request end to end | Use X-Ray or OpenTelemetry and pass a request ID |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Monolith vs microservices? | Trade offs in deploys, blast radius, scaling, debugging; team size decides |
| How do you split a monolith? | Strangler fig, one capability at a time, ALB path rules, data migration |
| Why a database per service? | Independent schema changes and deploys; data shared via API or events |
| Sync or async between services? | Sync only when the caller needs the answer now; queues for the rest |
| How do you debug a slow request across services? | Tracing with X-Ray or OpenTelemetry, correlation IDs, per service metrics |

#### A weak answer and a strong one

> Microservices means breaking the application into small services that run in Docker containers.

> Each service owns one business capability and its own data, deploys on its own pipeline and talks through APIs or events. We moved off a monolith with the strangler fig approach: ALB path rules sent one route at a time to new ECS Fargate services, checkout published events to SNS and SQS, and X-Ray traced requests across services. After a coupon bug once stopped all orders, the same kind of bug later stayed inside the coupons service.

The strong answer covers ownership, data, deployment and communication, and shows a real failure being contained.

---

## 11. Try This Today

Build a two service setup on your own machine for free, then optionally on AWS free tier.

- **Two services:** write two tiny HTTP apps, `catalog` on port 8081 and `coupons` on port 8082, in any language.
- **Compose:** run both with Docker Compose, each with its own database container, such as Postgres for catalog and Redis for coupons.
- **Break one:** stop the coupons container with `docker stop` and confirm catalog still answers.
- **Add a queue:** on AWS, create an SNS topic and an SQS queue, subscribe the queue, publish a test message and read it with `aws sqs receive-message`. Both services have a free tier.

---

## 12. Key Takeaways

- Microservices split the application tier into small services, each owning one capability and its own data.
- They pay off when several teams, frequent releases and uneven load make one codebase painful.
- On AWS, ECS Fargate with ALB path rules is a simple, common way to run and route them.
- Use synchronous calls only when the caller needs the answer; push the rest through SNS, SQS or EventBridge.
- Independent pipelines, circuit breakers and tracing are what make many services manageable.
- Next up is **Event-Driven Architecture**, which goes deep into events, SNS, SQS and EventBridge and how services react to each other without waiting.
