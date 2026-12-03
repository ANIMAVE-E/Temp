# What is the difference between ClusterIP NodePort and LoadBalancer Services

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-clusterip-nodeport-and-loadbalancer-services

#### **Interviewer:**

What is the difference between ClusterIP NodePort and LoadBalancer Service types?

#### **Himanshu:**

ClusterIP is only reachable from inside the cluster. It is the default type.

NodePort exposes the Service on a specific fixed port on every node making it reachable from outside the cluster.

LoadBalancer provisions an actual external cloud load balancer pointing at the Service.

#### **Interviewer:**

Why would you choose ClusterIP if it cannot even be reached from outside the cluster at all?

#### **Himanshu:**

Most services never need direct external exposure at all.

An internal database or an internal API that only other services within the cluster need to reach is a perfect fit for ClusterIP specifically.

It is the safest default since nothing outside the cluster can reach it without an explicit deliberate additional step.

#### **Interviewer:**

When would you reach for NodePort specifically rather than LoadBalancer?

#### **Himanshu:**

- In an environment without native cloud load balancer support like many bare metal clusters
- For quick testing or development where provisioning a real external load balancer is unnecessary overhead
- When you already have your own external load balancing solution and just need a fixed accessible port to point it at

#### **Interviewer:**

What is the actual practical downside of NodePort compared to LoadBalancer for a production use case?

#### **Himanshu:**

NodePort exposes that same port on every single node in the cluster whether or not that node happens to be running a matching Pod.

You typically still need something else in front of it. A real external load balancer or DNS pointing at node IPs to distribute traffic sensibly across those nodes.

LoadBalancer handles that external distribution automatically for you instead as a built in part of the Service type itself.

#### **Interviewer:**

Have you had to choose between these Service types for a real deployment?

#### **Himanshu:**

Yes for a cluster running on bare metal infrastructure without any native cloud load balancer integration available at all.

We used NodePort combined with an external hardware load balancer we already had in place. It pointed at the fixed NodePort across every node.

On a separate cluster running in a cloud environment we used LoadBalancer directly since the cloud provider's integration handled all of that external distribution automatically without needing any extra separate hardware at all.
