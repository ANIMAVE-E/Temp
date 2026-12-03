# What is an Ingress and how is it different from a Service

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-an-ingress-and-how-is-it-different-from-a-service

#### **Interviewer:**

What is an Ingress and how is it different from a Service?

#### **Himanshu:**

A Service provides basic networking to reach a set of Pods. This typically happens at layer four.

Ingress operates at layer seven specifically for HTTP and HTTPS. It adds routing rules based on hostname and path plus things like TLS termination.

#### **Interviewer:**

Can you give an example of routing logic Ingress can express that a plain Service cannot?

#### **Himanshu:**

- Routing api.example.com to one backend Service and app.example.com to a completely different one
- Routing example.com/api to one Service and example.com/admin to another entirely separate Service
- Terminating TLS centrally at the Ingress layer rather than in every single individual backend Service

#### **Interviewer:**

Does Ingress replace the need for Services underneath it entirely?

#### **Himanshu:**

No. Ingress rules ultimately still point at regular Services as their actual backend targets.

Ingress adds a smarter routing layer on top. It does not remove the need for the underlying Service abstraction at all.

#### **Interviewer:**

Why does Ingress specifically require a separate controller to function unlike a plain Service?

#### **Himanshu:**

A Service is handled directly by core Kubernetes networking components like kube-proxy that are always present in any cluster.

Ingress is just a set of rules with no built in implementation behind it at all.

An Ingress Controller is a separate piece of software you deliberately deploy. It is what reads those rules and does the real work of routing HTTP traffic accordingly.

#### **Interviewer:**

Have you had to set up Ingress for a real application with multiple backend services?

#### **Himanshu:**

Yes for an application with a separate API and a separate admin panel that needed to share one single public domain.

Ingress rules routed requests to slash api toward the API Service and everything else toward the main application Service.

That let us present one clean unified domain to users externally while still keeping the actual underlying services separate and independently deployable behind the scenes.
