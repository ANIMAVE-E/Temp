# What is the difference between a sidecar and an init container

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-sidecar-and-an-init-container

#### **Interviewer:**

What is the actual difference between a sidecar container and an init container?

#### **Himanshu:**

An init container runs to completion before the main containers even start and then exits for good.

A sidecar runs alongside the main container for the entire lifetime of the Pod.

#### **Interviewer:**

Why would something need to run and finish before the main container even starts rather than running alongside it?

#### **Himanshu:**

- Waiting for a dependency like a database to become reachable before the app tries to connect
- Running a one time setup step like fetching configuration files into a shared volume
- Performing a database migration that must fully complete before the app boots

#### **Interviewer:**

What happens if an init container fails? Does the Pod still try to start the main containers anyway?

#### **Himanshu:**

No. If an init container fails the Pod is considered not ready and Kubernetes retries that init container according to the Pod's restart policy.

The main containers never even start until every init container in sequence has completed successfully.

This is a really useful guarantee for anything that must happen before the application code runs at all.

#### **Interviewer:**

Can a Pod have multiple init containers and do they run in parallel or one after another?

#### **Himanshu:**

Yes a Pod can define multiple init containers and they always run sequentially in the order they are listed.

Each one must finish successfully before the next one starts. Never in parallel with each other.

#### **Interviewer:**

Have you used an init container in a real deployment and what problem did it solve?

#### **Himanshu:**

Yes we used one to wait for a database migration Job to fully finish before letting the application Pods start.

Without it the application would occasionally start against a schema that was still mid migration and throw confusing errors on boot.

The init container simply polled for the migration completion marker and only exited once it found it. Removing that entire class of startup race condition.
