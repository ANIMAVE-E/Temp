# What is the difference between a Pod and a container

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-pod-and-a-container

#### **Interviewer:**

What is the difference between a Pod and a container?

#### **Himanshu:**

A container is a single running process with its own isolated filesystem and dependencies.

A Pod is Kubernetes's own smallest deployable unit. It wraps one or more containers that share networking and storage together.

#### **Interviewer:**

Why did Kubernetes introduce this extra layer instead of just working directly with individual containers?

#### **Himanshu:**

Some workloads need more than one tightly coupled container running together. They share the same network namespace and sometimes the same storage.

A logging sidecar running alongside a main application container is a classic example of exactly that kind of tight coupling.

The Pod abstraction gives Kubernetes a clean way to schedule and manage that whole tightly coupled group as one single unit.

#### **Interviewer:**

Does a Pod always contain more than one container then?

#### **Himanshu:**

No the vast majority of real Pods contain just a single container.

Multi container Pods are the exception. They get used specifically when containers need to share networking or storage that closely.

#### **Interviewer:**

What do containers within the exact same Pod share with each other?

#### **Himanshu:**

- The same network namespace so they share one IP address and can reach each other over localhost
- The same storage volumes if any are mounted into the Pod
- The same lifecycle since they get scheduled together and generally live and die together as one unit

#### **Interviewer:**

Have you had to use a multi container Pod for a real workload? What was it for?

#### **Himanshu:**

Yes for a service that needed a sidecar handling log shipping separately from the main application logic.

The sidecar could read log files the main container wrote to a shared volume and forward them onward. The main application itself never needed to know or care anything about that log shipping process at all.

Keeping that concern in a separate container within the same Pod kept the main application's own code considerably simpler and more focused.
