# What is an ECS task and how does it relate to a Docker container

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-an-ecs-task-and-how-does-it-relate-to-a-docker-container

#### **Interviewer:**

What is an ECS task and how does it relate to a Docker container?

#### **Himanshu:**

An ECS task is a running instance of a task definition describing one or more containers meant to run together as a unit.

A task can contain a single Docker container or multiple tightly coupled containers sharing the same networking and lifecycle.

#### **Interviewer:**

Why would a task definition include multiple containers rather than just running one container per task?

#### **Himanshu:**

- Tightly coupled containers like an application and a logging sidecar often need to share the same network namespace
- Grouping them into one task ensures they are scheduled and scaled together as a single unit
- That coupling reflects a real operational dependency between the containers rather than an arbitrary grouping

#### **Interviewer:**

How would you decide whether two containers belong in the same task or should run as entirely separate tasks?

#### **Himanshu:**

If they need to share localhost networking or a lifecycle they belong together otherwise separate tasks are usually cleaner.

Unrelated services with independent scaling needs generally benefit from staying in their own separate tasks.

#### **Interviewer:**

What would happen to all containers within a task if just one of them failed or crashed?

#### **Himanshu:**

Depending on configuration the whole task can be considered unhealthy and get replaced together rather than just the failed container.

That shared fate is exactly why only truly tightly coupled containers should be grouped into the same task.

#### **Interviewer:**

Have you designed an ECS task with multiple containers and confirmed that coupling was the right design choice?

#### **Himanshu:**

Yes an application container paired with a log shipping sidecar container made sense to run together in the same task.

Separating them would have meant losing the simple localhost communication the sidecar pattern depends on directly.

That design decision reflected a real operational coupling rather than an arbitrary bundling of unrelated containers.
