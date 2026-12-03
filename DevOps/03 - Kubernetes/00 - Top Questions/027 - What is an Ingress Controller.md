# What is an Ingress Controller

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-an-ingress-controller

#### **Interviewer:**

What is an Ingress Controller?

#### **Himanshu:**

It is the actual piece of software that reads Ingress resources and does the real work of routing traffic according to those rules.

Ingress resources alone are just declarative rules. The controller is what makes them functional.

#### **Interviewer:**

Does every Kubernetes cluster come with an Ingress Controller already built in by default?

#### **Himanshu:**

No unlike core components like kube-proxy an Ingress Controller is not automatically included.

You have to deliberately choose and deploy one yourself. Popular options include nginx ingress controller Traefik and various cloud provider specific ones.

#### **Interviewer:**

What would happen if you created Ingress resources but never deployed any Ingress Controller at all?

#### **Himanshu:**

The Ingress resources would simply sit there as inert configuration doing nothing at all.

No traffic routing would happen since nothing exists to read those rules and act on them. Traffic would just fail to reach any backend through that path entirely.

#### **Interviewer:**

Are all Ingress Controllers functionally identical to each other or are there real meaningful differences?

#### **Himanshu:**

- They support the core Ingress specification similarly but often differ meaningfully in additional advanced features
- Some support more sophisticated traffic splitting or canary routing capabilities than others
- Performance characteristics and resource overhead can differ quite a bit between different implementations

#### **Interviewer:**

Have you had to choose or migrate between different Ingress Controllers for a real cluster?

#### **Himanshu:**

Yes we started with a basic Ingress Controller and later migrated to one supporting more advanced traffic splitting features.

We specifically needed for a canary deployment strategy we wanted to implement.

The migration itself took real careful planning since Ingress resources written for one controller do not always translate perfectly to another without some adjustment.
