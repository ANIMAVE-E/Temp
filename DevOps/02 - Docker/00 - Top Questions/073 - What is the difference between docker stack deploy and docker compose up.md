# What is the difference between docker stack deploy and docker compose up

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-docker-stack-deploy-and-docker-compose-up

#### **Interviewer:**

What is the difference between docker stack deploy and docker compose up?

#### **Himanshu:**

Docker compose up runs a multi container application on a single Docker host using the standard Compose file format.

Docker stack deploy takes a very similar file format and deploys it as a set of Swarm services across an entire cluster.

#### **Interviewer:**

Given they use such a similar file format is a Compose file directly usable with both commands without any changes?

#### **Himanshu:**

Largely yes though there are some meaningful differences in which specific fields each one respects.

The build instruction is a good example. Docker stack deploy ignores it entirely since Swarm services are expected to reference an already built image.

#### **Interviewer:**

Why does that specific build versus pre-built image distinction matter for a real cluster deployment?

#### **Himanshu:**

Because a Swarm cluster typically has multiple separate nodes and a local build on just one machine has no way to make that image available on every node.

Every node needs to be able to pull the exact same image from a shared registry.

#### **Interviewer:**

Are there other Compose fields that behave differently under stack deploy?

#### **Himanshu:**

- Deploy specific fields like replicas and update strategy config are only meaningful under stack deploy
- Depends_on affects only startup ordering under plain Compose and has no real meaning under Swarm
- Certain networking options behave differently given Swarm's overlay networking model spans multiple hosts

#### **Interviewer:**

Have you had to adjust a Compose file specifically to make it work well as a Swarm stack?

#### **Himanshu:**

Yes. Our local development Compose file used the build instruction directly for convenience which does not translate to a Swarm stack context.

We ended up maintaining a separate stack specific file referencing pre built image tags and adding the deploy specific configuration Swarm needs.
