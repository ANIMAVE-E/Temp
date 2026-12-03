# What is the difference between Ingress and a LoadBalancer Service

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-ingress-and-a-loadbalancer-service

#### **Interviewer:**

What is the difference between Ingress and a LoadBalancer Service?

#### **Himanshu:**

A LoadBalancer Service exposes one single Service externally through its own dedicated external load balancer.

Ingress instead provides routing rules for HTTP and HTTPS traffic. It typically lets many different Services share just one single external entry point.

#### **Interviewer:**

Why would sharing one entry point across multiple Services be preferable to giving each Service its own LoadBalancer?

#### **Himanshu:**

Cost is a real factor. Each LoadBalancer Service typically provisions its own separate cloud load balancer which has real ongoing cost.

Having ten separate Services each with their own LoadBalancer means paying for ten separate external load balancers.

Ingress lets all of those share just one entry point. Routing rules direct traffic to the correct backend Service based on the actual request path or hostname.

#### **Interviewer:**

How does Ingress decide which backend Service should handle a given incoming request?

#### **Himanshu:**

- Based on the request's hostname routing different domains to different backend Services
- Based on the request's URL path routing different paths to different backend Services
- Often some combination of both used together in the same set of rules

#### **Interviewer:**

Does Ingress do this routing work itself or does something else handle the real traffic?

#### **Himanshu:**

Ingress resources themselves are just rules. An actual Ingress Controller is what reads those rules and does the real work of routing traffic.

Without an Ingress Controller running in the cluster Ingress resources exist purely as configuration with nothing enforcing them at all.

#### **Interviewer:**

Have you migrated a set of services from individual LoadBalancers to a shared Ingress setup?

#### **Himanshu:**

Yes we had grown to having a large number of separate LoadBalancer Services each with their own real ongoing cost.

Consolidating them behind a single Ingress Controller with path and hostname based routing rules cut our external load balancer costs down considerably.

It also gave us one single consistent place to apply things like TLS termination and rate limiting across every single service instead of configuring that separately and repeatedly for each one.
