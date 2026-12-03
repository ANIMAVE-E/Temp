# What is the difference between a monolithic deployment pipeline and per service pipelines in microservices

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-a-monolithic-deployment-pipeline-and-per-service-pipelines-in-microservices

#### **Interviewer:**

What is the actual difference between a monolithic deployment pipeline and per service pipelines in microservices?

#### **Himanshu:**

A monolithic pipeline builds tests and deploys the entire application as one unit through a single shared pipeline.

Per service pipelines give each microservice its own independent pipeline that builds tests and deploys on its own schedule.

#### **Interviewer:**

Why would per service pipelines matter more once an application splits into microservices?

#### **Himanshu:**

- Services can deploy independently without waiting on unrelated services to finish their own pipeline
- A broken pipeline for one service does not block every other team
- Each team can own their own pipeline and release on their own actual schedule

#### **Interviewer:**

Would you still use a shared monolithic pipeline for a microservices architecture in some cases?

#### **Himanshu:**

Rarely. A shared pipeline in a microservices setup usually reintroduces the exact coupling microservices were meant to remove.

Some teams keep a shared pipeline temporarily during an early migration before splitting services out fully.

#### **Interviewer:**

What challenges would per service pipelines introduce that a monolithic pipeline does not have?

#### **Himanshu:**

Coordinating a multi service release becomes harder since each pipeline runs independently rather than as one unified process.

Teams need good versioning and backward compatibility practices to handle that independence without breaking dependent services.

#### **Interviewer:**

Have you migrated a team from a monolithic pipeline to per service pipelines and what changed?

#### **Himanshu:**

Yes our monolith split into microservices and we moved each service to its own independent pipeline over time.

Deployment velocity improved since a team no longer had to wait on an unrelated service's slow or broken pipeline run.

We did have to invest in better interface versioning since services could no longer assume they deployed in perfect lockstep anymore.
