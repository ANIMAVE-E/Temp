# What is Kubernetes and what problem does it solve

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-kubernetes-and-what-problem-does-it-solve

#### **Interviewer:**

What is Kubernetes and what problem does it solve?

#### **Himanshu:**

It is a container orchestration platform. It manages running containers across a whole cluster of machines automatically.

It handles scheduling scaling healing and networking so you do not have to manually manage each container on each individual server yourself.

#### **Interviewer:**

What did people do before something like Kubernetes existed to manage containers at scale?

#### **Himanshu:**

Manual scripts. Custom tooling. A lot of hand written automation trying to solve the same problems Kubernetes now handles natively.

Deciding which server should run which container. Restarting a crashed container. Scaling up during traffic spikes. All of that was bespoke and fragile.

#### **Interviewer:**

Can you walk through the core problems Kubernetes solves?

#### **Himanshu:**

- Scheduling deciding which machine in the cluster should run a given container
- Self healing automatically restarting or replacing containers that crash or become unhealthy
- Scaling adjusting how many instances of something are running based on demand
- Service discovery letting containers find and reach each other reliably even as they move around
- Rolling updates deploying new versions without downtime

#### **Interviewer:**

Given all of that capability why would a team ever choose not to use Kubernetes?

#### **Himanshu:**

It adds real operational complexity. Running Kubernetes itself is a nontrivial responsibility.

For a small application with modest scaling needs a simpler deployment approach can be considerably easier to operate and reason about.

Kubernetes tends to pay off specifically once you have enough services and enough scale that the problems it solves are painful to solve manually.

#### **Interviewer:**

Have you seen a team adopt Kubernetes before they needed it?

#### **Himanshu:**

Yes a small team adopted Kubernetes early for a handful of simple services that honestly could have run comfortably on a couple of plain servers.

The added operational overhead of running and maintaining a cluster ended up costing more team time than the problems it was solving were worth at that specific scale.

That experience is a good reminder that Kubernetes is a powerful tool for the right scale of problem. It is not automatically the right choice just because it is the popular default.
