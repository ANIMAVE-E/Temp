# Deploy Spring Boot on AWS

*AWS › Real-World Scenarios*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-deploy-spring-boot-on-aws

Rudra was a backend developer at a bus ticket booking startup in Jaipur. The main API was a Spring Boot 3 service on Java 21, and it ran on a single EC2 instance. Deploying meant building the jar on a laptop, copying it with `scp`, killing the old process and starting the new one with `nohup java -jar`. Each deploy took the API down for six to eight minutes, and the team deployed three times a week.

Then a Friday evening deploy, during the Diwali booking rush, went wrong. Rudra copied a jar built from an old branch. Payments started failing for about 25 minutes before anyone noticed, roughly 1,100 bookings were lost, and rolling back meant finding the previous jar on somebody's laptop. The database password sat in `application.properties` inside the Git repository, which a security review flagged the same week.

The CTO gave Rudra two weeks with one goal: every merge to main should reach production with no downtime, no laptop in the loop and a rollback that happens by itself.

![Map of this topic. A black header node, Deploy Spring Boot on AWS, points to six parts. Picking a target among EC2, Elastic Beanstalk, ECS and EKS. Container image, a Dockerfile and ECR. ECS on Fargate with a task, a service and an ALB. Secrets and health with Secrets Manager and Actuator. Pipeline, GitHub Actions with OIDC. And interview questions, what they ask.](../images/aws-deploy-spring-boot-on-aws/1796024276588-710527984.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Deploying Spring Boot on AWS Really Involves

> 💡 **In one line**
> 
> Deploying Spring Boot on AWS means packaging the app as a repeatable artifact, usually a container image, running at least two copies behind a load balancer that checks their health, injecting configuration and secrets at runtime, and letting a pipeline roll out new versions safely.

A Spring Boot app is just a Java process listening on a port, usually 8080. AWS does not care that it is Spring. What matters is everything around the process: how it is built, how it gets its database password, how the load balancer knows it is ready, how it shuts down without dropping requests, and where its logs go.

---

## 2. Pick a Place to Run It

| Option | What you manage | Good for | Watch out for |
|---|---|---|---|
| EC2 with systemd | OS patching, Java install, scaling, deploy scripts | One small service, learning | Manual deploys drift quickly |
| Elastic Beanstalk | App code; Beanstalk manages EC2, ALB, scaling | Teams wanting a jar upload experience | Less control, platform updates to track |
| ECS on Fargate | Image and task definition; no servers | Most teams with a few services | Per task cost is higher than packed EC2 |
| EKS | Kubernetes manifests, cluster add ons | Many services, existing Kubernetes skills | Cluster fee and much more to learn |
| Lambda with SnapStart | Function code and handler | Spiky, low traffic APIs | Request time limits, different programming style |

Rudra's team had one main service, two background workers and no Kubernetes experience. **ECS on Fargate** fitted well: containers without managing servers, native ALB integration and built in rolling deploys. The rest of this lesson follows that path, with a short look at the plain EC2 way too.

#### The quick fix if you stay on EC2

Even on a single instance, never use `nohup`. A systemd unit restarts the app on crash and starts it at boot.

```plaintext
[Unit]
Description=Booking API
After=network-online.target
Wants=network-online.target

[Service]
User=booking
WorkingDirectory=/opt/booking
EnvironmentFile=/etc/booking/booking.env
ExecStart=/usr/bin/java -XX:MaxRAMPercentage=75 -jar /opt/booking/app.jar
SuccessExitStatus=143
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
```

*/etc/systemd/system/booking.service. Exit code 143 is how the JVM reports a normal SIGTERM stop, so systemd should treat it as success.*

---

## 3. The Target Architecture

![Spring Boot on ECS Fargate. Users of the booking app and website reach an Application Load Balancer, highlighted in yellow, which terminates HTTPS and runs readiness checks. It forwards to two Fargate tasks in ap-south-1a and ap-south-1b inside a dashed service box. The tasks use three services in a row: RDS MySQL for bookings data, Secrets Manager for the database password, highlighted in yellow, and CloudWatch Logs for app output.](../images/aws-deploy-spring-boot-on-aws/1796024277308-156532316.png)

*Two tasks in two zones behind an ALB, with the password injected from Secrets Manager.*

- **ECR:** the private Docker registry that stores each image, tagged with the Git commit SHA.
- **Task definition:** the recipe: image, CPU and memory, ports, environment, secrets and log settings.
- **Service:** keeps the desired number of tasks running, registers them with the ALB target group and runs rolling deploys.
- **Execution role versus task role:** the execution role lets ECS pull the image and read the secret; the task role is what the app itself uses to call AWS, for example S3.

---

## 4. Build a Proper Container Image

```dockerfile
FROM eclipse-temurin:21-jdk AS build
WORKDIR /app
COPY mvnw pom.xml ./
COPY .mvn .mvn
RUN ./mvnw -q dependency:go-offline
COPY src src
RUN ./mvnw -q -DskipTests package

FROM eclipse-temurin:21-jre
WORKDIR /app
RUN useradd --system --uid 10001 spring
COPY --from=build /app/target/*.jar app.jar
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "/app/app.jar"]
```

*A multi stage build: the JDK stage compiles, the slim JRE stage runs as a non root user.*

- **Two stages:** Maven and the JDK stay in the build stage. The final image only carries the JRE and the jar, which keeps it smaller.
- **dependency:go-offline before COPY src:** Docker caches the dependency layer, so a code only change rebuilds in seconds, not minutes.
- **-XX:MaxRAMPercentage=75:** modern JVMs read the container memory limit. With 2 GB per task, the heap can use about 1.5 GB and the rest is left for threads, metaspace and the OS.
- **USER 10001:** the app does not run as root inside the container.

```bash
aws ecr create-repository --repository-name booking-api --image-scanning-configuration scanOnPush=true
docker build -t booking-api:local .
docker run --rm -p 8080:8080 -e DB_HOST=host.docker.internal -e DB_USER=dev -e DB_PASSWORD=dev booking-api:local
```

*Create the repository once, then build and run the image locally against a development database before trusting it in AWS.*

---

## 5. Configuration, Secrets and Health

```yaml
server:
  port: 8080
  shutdown: graceful
spring:
  lifecycle:
    timeout-per-shutdown-phase: 20s
  datasource:
    url: jdbc:mysql://${DB_HOST}:3306/bookings
    username: ${DB_USER}
    password: ${DB_PASSWORD}
    hikari:
      maximum-pool-size: 10
management:
  endpoints:
    web:
      exposure:
        include: health
  endpoint:
    health:
      probes:
        enabled: true
```

*src/main/resources/application.yml with no secrets inside; values arrive as environment variables.*

- **server.shutdown: graceful:** on SIGTERM, Spring stops taking new requests and lets running ones finish, up to the 20 second phase timeout. Recent Spring Boot versions enable this by default, but stating it makes the intent clear.
- **Probes enabled:** exposes `/actuator/health/liveness` and `/actuator/health/readiness`. Point the ALB health check at readiness, so a task only gets traffic once the app context has fully started.
- **Password from the environment:** the task definition below fills `DB_PASSWORD` from Secrets Manager at task start. It never appears in Git or in the image.

> **Note**
> 
> ECS stopTimeout is 30 seconds in the task definition and Spring's shutdown phase is 20 seconds. Keep Spring's timeout shorter than ECS's, and set the ALB target group deregistration delay to around 30 seconds instead of the default 300, so deploys do not wait five minutes per task.

---

## 6. The Task Definition and the Service

```json
{
  "family": "booking-api",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "1024",
  "memory": "2048",
  "runtimePlatform": { "cpuArchitecture": "X86_64", "operatingSystemFamily": "LINUX" },
  "executionRoleArn": "arn:aws:iam::111122223333:role/ecsTaskExecutionRole",
  "taskRoleArn": "arn:aws:iam::111122223333:role/booking-api-task",
  "containerDefinitions": [
    {
      "name": "app",
      "image": "111122223333.dkr.ecr.ap-south-1.amazonaws.com/booking-api:placeholder",
      "essential": true,
      "portMappings": [{ "containerPort": 8080, "protocol": "tcp" }],
      "environment": [
        { "name": "SPRING_PROFILES_ACTIVE", "value": "prod" },
        { "name": "DB_HOST", "value": "booking-db.c1a2b3c4d5e6.ap-south-1.rds.amazonaws.com" },
        { "name": "DB_USER", "value": "booking_app" }
      ],
      "secrets": [
        {
          "name": "DB_PASSWORD",
          "valueFrom": "arn:aws:secretsmanager:ap-south-1:111122223333:secret:prod/booking/db-Ab12Cd:password::"
        }
      ],
      "stopTimeout": 30,
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/booking-api",
          "awslogs-region": "ap-south-1",
          "awslogs-stream-prefix": "app"
        }
      }
    }
  ]
}
```

*ecs/task-definition.json. The pipeline swaps in the real image tag on each deploy.*

The `secrets` entry uses the JSON key syntax `:password::` to pull one field from a secret that stores username and password together. The execution role needs `secretsmanager:GetSecretValue` on that secret, or the task fails to start with a clear error in the stopped reason.

```bash
#!/usr/bin/env bash
set -euo pipefail

TG_ARN="arn:aws:elasticloadbalancing:ap-south-1:111122223333:targetgroup/booking-api/0a1b2c3d4e5f6a7b"

aws ecs register-task-definition --cli-input-json file://ecs/task-definition.json

aws ecs create-service \
  --cluster prod \
  --service-name booking-api \
  --task-definition booking-api \
  --desired-count 2 \
  --launch-type FARGATE \
  --network-configuration "awsvpcConfiguration={subnets=[subnet-0a1b2c3d,subnet-0e5f6a7b],securityGroups=[sg-0c9d8e7f],assignPublicIp=DISABLED}" \
  --load-balancers "targetGroupArn=$TG_ARN,containerName=app,containerPort=8080" \
  --health-check-grace-period-seconds 60 \
  --deployment-configuration "minimumHealthyPercent=100,maximumPercent=200,deploymentCircuitBreaker={enable=true,rollback=true}"
```

*Register the task definition and create the service once. After this, the pipeline handles every deploy.*

- **minimumHealthyPercent=100, maximumPercent=200:** ECS starts new tasks first and stops old ones only after the new ones are healthy. No capacity drop during a deploy.
- **deploymentCircuitBreaker with rollback:** if new tasks keep failing to start or failing health checks, ECS stops the deploy and rolls back to the last working task definition by itself.
- **assignPublicIp=DISABLED:** tasks live in private subnets and reach ECR and Secrets Manager through a NAT gateway or VPC endpoints.

---

## 7. Ship Every Merge with GitHub Actions

![Deployment pipeline. Top row: a push to main on GitHub. Tests and build run with mvnw verify. The image is pushed to ECR tagged with the commit SHA, highlighted in yellow. Bottom row: a new task definition triggers a rolling update, highlighted in yellow. The final outcome in black: healthy and stable, or automatic rollback.](../images/aws-deploy-spring-boot-on-aws/1796024278088-565242296.png)

*From merge to production with no laptop involved, and a rollback that happens by itself.*

```yaml
name: deploy

on:
  push:
    branches: [main]

permissions:
  id-token: write
  contents: read

env:
  AWS_REGION: ap-south-1
  ECR_REPOSITORY: booking-api

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5

      - uses: actions/setup-java@v5
        with:
          distribution: temurin
          java-version: "21"
          cache: maven

      - name: Run tests
        run: ./mvnw -B verify

      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/github-deploy-booking-api
          aws-region: ${{ env.AWS_REGION }}

      - id: ecr
        uses: aws-actions/amazon-ecr-login@v2

      - id: build
        name: Build and push image
        env:
          IMAGE: ${{ steps.ecr.outputs.registry }}/${{ env.ECR_REPOSITORY }}:${{ github.sha }}
        run: |
          docker build -t "$IMAGE" .
          docker push "$IMAGE"
          echo "image=$IMAGE" >> "$GITHUB_OUTPUT"

      - id: render
        uses: aws-actions/amazon-ecs-render-task-definition@v1
        with:
          task-definition: ecs/task-definition.json
          container-name: app
          image: ${{ steps.build.outputs.image }}

      - uses: aws-actions/amazon-ecs-deploy-task-definition@v2
        with:
          task-definition: ${{ steps.render.outputs.task-definition }}
          cluster: prod
          service: booking-api
          wait-for-service-stability: true
```

*.github/workflows/deploy.yml*

- **id-token: write:** lets the job request an OIDC token. GitHub exchanges it for short lived AWS credentials through the IAM role, so no access keys are stored in GitHub secrets.
- **Image tag is the commit SHA:** every running version maps to an exact commit. Never deploy `latest`; you cannot tell what is running or roll back to it reliably.
- **wait-for-service-stability:** the job only goes green after ECS reports the new tasks healthy, so a failed deploy shows as a failed workflow.

#### Watch a deploy from the terminal

```bash
aws ecs describe-services --cluster prod --services booking-api \
  --query 'services[0].deployments[].[status,rolloutState,runningCount,desiredCount]' --output text
aws logs tail /ecs/booking-api --since 10m --follow
```

```plaintext
PRIMARY	IN_PROGRESS	2	2
ACTIVE	COMPLETED	2	2
2026-11-20T09:14:02.118000+00:00 app/app/3f2c9a1b7e4d4c0e9a6b2d1f0c8e7a65 2026-11-20T09:14:02.118Z  INFO 1 --- [booking-api] [main] c.r.booking.BookingApplication : Started BookingApplication in 7.412 seconds (process running for 8.103)
```

*Mid deploy: the new deployment (PRIMARY) is rolling out while the old one (ACTIVE) still serves. Sample output; your IDs and times will differ.*

---

## 8. Rudra's Deploy, Replayed Properly

1. **Moved the password** to Secrets Manager, rotated it, and removed it from the repository.
2. **Added Actuator probes** and graceful shutdown, then tested a local stop with `docker stop` during a request.
3. **Wrote the Dockerfile** and pushed the first image to ECR by hand to prove it ran.
4. **Created the ECS service** with two Fargate tasks across two AZs, the circuit breaker and an ALB health check on readiness.
5. **Switched DNS** from the old instance to the ALB with a low TTL, and kept the old instance for a week as a fallback.
6. **Turned on the pipeline** with OIDC, so merges to main deploy and nobody copies jars anymore.

> 💡 **What changed**
> 
> Two months later a developer merged a change with a wrong environment variable name. The new tasks failed their readiness check, the circuit breaker rolled back within about eight minutes, and the old tasks kept serving the whole time. Customers saw nothing. Deploys now take about six minutes end to end with zero downtime, and the team ships every day instead of three times a week.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a 2 GB Fargate task runs a typical Spring Boot API comfortably when the heap is sized to the container.
- Reality: ECS on Fargate gives containers without a cluster to run; Kubernetes is optional.
- Reality: OIDC roles give pipelines short lived credentials with no keys to leak.
- Reality: rolling deploys with health checks give zero downtime without any special tool.

**❌ Cons**

- Myth: Spring Boot needs a huge server to run in production.
- Myth: running containers on AWS means you must learn Kubernetes first.
- Myth: CI needs long lived AWS access keys stored as secrets.
- Myth: zero downtime deploys need blue green with two full environments.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Health check on / or a slow endpoint | Tasks marked unhealthy or given traffic too early | Use /actuator/health/readiness |
| Hard coded -Xmx bigger than the task memory | Container is killed with exit code 137 | Use MaxRAMPercentage and size the task |
| Secrets in application.properties | Passwords end up in Git and images | Inject from Secrets Manager via the task definition |
| Deploying the latest tag | No idea what runs, rollbacks are unreliable | Tag images with the commit SHA |
| Default 300 second deregistration delay | Each deploy waits minutes per task | Lower it to about 30 seconds with graceful shutdown |

---

## 10. Interview Questions on This Topic

This is a favourite practical question for Java backend and DevOps roles, because it touches build, runtime, security and release.

| Question | What a strong answer includes |
|---|---|
| How would you deploy a Spring Boot app on AWS? | Image in ECR, ECS Fargate service behind an ALB in two AZs, secrets injected, pipeline with OIDC |
| How do you avoid downtime during deploys? | Rolling update with 100/200 percent, readiness checks, graceful shutdown, deregistration delay |
| How do you handle the database password? | Secrets Manager referenced in the task definition, read by the execution role |
| Why did the container get exit code 137? | Out of memory kill; heap plus non heap exceeded the task limit |
| How do you roll back a bad release? | Deployment circuit breaker, or redeploy the previous task definition revision |

#### A weak answer and a strong one

> I would build the jar, copy it to an EC2 instance and run it with java -jar.

> I build a multi stage Docker image on JRE 21, push it to ECR tagged with the commit SHA, and run it as an ECS Fargate service with two tasks across two AZs behind an ALB. The ALB checks Actuator readiness, Spring shuts down gracefully, and the password comes from Secrets Manager. GitHub Actions assumes an IAM role through OIDC and the deployment circuit breaker rolls back failed releases automatically. When we moved to this, deploy downtime went from about seven minutes to zero.

The strong answer covers the artifact, runtime, health, secrets and release path, and ends with a measured result. Expect follow ups on memory sizing and on how rollback actually works.

---

## 11. Try This Today

Build and run the container locally for free, then try a small ECS deploy with free tier credits and delete it the same day.

- **Generate an app:** create a Spring Boot project on start.spring.io with Web and Actuator, Java 21, Maven.
- **Add the config:** copy the `application.yml` above without the datasource part, build the Dockerfile and run it.
- **Check health:** open `localhost:8080/actuator/health/readiness` and watch it return UP. Then run `docker stop` while a slow request runs and confirm it completes.
- **Go further:** push the image to ECR and run one Fargate task in a public subnet with a public IP, then delete the service, the task definition revisions and the repository.

---

## 12. Key Takeaways

- Package Spring Boot as a multi stage container image and tag it with the commit SHA.
- Run at least two tasks in two AZs behind an ALB that checks Actuator readiness.
- Keep secrets out of Git; inject them from Secrets Manager through the task definition.
- Graceful shutdown, short deregistration delay and the circuit breaker give zero downtime deploys with automatic rollback.
- Let GitHub Actions deploy with OIDC, so no human or laptop is in the release path.
- Next up is **Host a React App on S3 + CloudFront**, which puts the frontend for an API like this on a fast, cheap static setup.
