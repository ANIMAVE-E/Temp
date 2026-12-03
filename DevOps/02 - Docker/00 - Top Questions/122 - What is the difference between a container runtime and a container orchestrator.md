# What is the difference between a container runtime and a container orchestrator

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-a-container-runtime-and-a-container-orchestrator

#### **Interviewer:**

What is the difference between a container runtime and a container orchestrator?

#### **Himanshu:**

A container runtime like containerd or runC is what runs a single container.

An orchestrator like Kubernetes operates at a higher level deciding which containers should run where across an entire cluster.

#### **Interviewer:**

Can you walk through how these two different layers interact with each other in practice?

#### **Himanshu:**

The orchestrator makes the higher level scheduling decision then hands it down to the container runtime running on that chosen node.

The runtime then handles the low level mechanics of creating the container from the specified image.

#### **Interviewer:**

Where does Docker itself fit into this specific picture?

#### **Himanshu:**

- Docker Engine internally uses containerd as its own underlying runtime layer
- Containerd in turn uses runC to create containers according to the OCI runtime specification
- Kubernetes can use containerd directly too without necessarily needing the full separate Docker Engine layered on top

#### **Interviewer:**

Why did Kubernetes move away from directly depending on the full Docker Engine?

#### **Himanshu:**

Docker Engine included a considerable amount of functionality Kubernetes itself simply never needed like image building.

The introduction of the CRI let Kubernetes talk directly and cleanly to any CRI compatible runtime.

#### **Interviewer:**

Does this layered architecture matter for someone operating containers day to day?

#### **Himanshu:**

For most day to day work it stays fairly transparent but understanding it does help when debugging something unusual.

Having that clear mental model makes troubleshooting unusual container behavior considerably more tractable.
