# What is an Operator in Kubernetes

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-an-operator-in-kubernetes

#### **Interviewer:**

What is an Operator in Kubernetes?

#### **Himanshu:**

A controller that encodes operational knowledge for running a specific application. Not just generic resource management.

It watches a custom resource representing that application and takes whatever action is needed to keep it healthy.

#### **Interviewer:**

What kind of operational knowledge does an Operator encode that a plain Deployment does not?

#### **Himanshu:**

- How to safely perform a version upgrade for that specific application
- How to handle backup and restore for that application's data
- How to detect and recover from application specific failure modes
- How to scale that application correctly given its own internal architecture

#### **Interviewer:**

Why would something like a database need an Operator rather than just running as a plain StatefulSet?

#### **Himanshu:**

Because a StatefulSet alone knows nothing about database specific concepts like leader election or safe backup timing.

An Operator for that database encodes exactly that expert knowledge so operations like failover happen correctly and automatically rather than needing a human to intervene every time.

#### **Interviewer:**

Do teams typically write their own Operators or use ones already built by the community?

#### **Himanshu:**

Most teams use existing well maintained Operators for common systems like databases or message queues rather than writing their own from scratch.

Writing a custom Operator is significant engineering effort. It is usually only worth it for something specific and important enough to your own business.

#### **Interviewer:**

Have you used a community built Operator in production and what did it save you from doing manually?

#### **Himanshu:**

Yes we used a PostgreSQL Operator to manage a self hosted database cluster inside Kubernetes.

It handled failover automatically when the primary node had an issue. Something that would have otherwise required a human paged in the middle of the night to manually promote a replica.

Watching it recover from a simulated primary failure during a chaos test without any manual intervention was honestly what convinced the team it was worth the added complexity.
