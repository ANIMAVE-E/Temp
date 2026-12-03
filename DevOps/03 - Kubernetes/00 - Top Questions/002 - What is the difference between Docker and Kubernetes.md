# What is the difference between Docker and Kubernetes

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-docker-and-kubernetes

#### **Interviewer:**

What is the actual difference between Docker and Kubernetes?

#### **Himanshu:**

Docker builds and runs individual containers on a single machine.

Kubernetes orchestrates many containers across many machines. Scheduling them scaling them and keeping them healthy over time.

#### **Interviewer:**

Does that mean Kubernetes replaces Docker or does it depend on it?

#### **Himanshu:**

Kubernetes does not replace the idea of a container runtime. It sits on top of one.

Historically many clusters used Docker's own runtime underneath. Today most use containerd or CRI-O directly through the Container Runtime Interface.

Docker as a developer tool for building images is still useful even in a Kubernetes world.

#### **Interviewer:**

Why would a team even need Kubernetes if Docker already lets you run containers?

#### **Himanshu:**

- Running a handful of containers by hand with Docker works fine for small setups
- Real production systems need automatic restarts when a container dies
- They need scheduling across many nodes rather than one single host
- They need rolling updates and rollback without downtime
- They need service discovery and load balancing between many replicas

#### **Interviewer:**

Have you run something in plain Docker before eventually moving it to Kubernetes and what changed?

#### **Himanshu:**

Yes an early internal tool ran as a handful of Docker containers on one EC2 instance managed by hand.

It worked fine until that single instance had a hardware issue and everything went down at once with nothing to fail over to.

Moving it into Kubernetes with a proper Deployment and multiple replicas across nodes meant a single node failure no longer took the whole service down.

That single incident was honestly the moment the value of real orchestration stopped being theoretical for our team.
