# What is a sidecar container

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-sidecar-container

#### **Interviewer:**

What is a sidecar container?

#### **Himanshu:**

A helper container running alongside the main application container inside the same Pod.

It extends or supports the main container without being part of its own image.

#### **Interviewer:**

What kinds of responsibilities usually get pulled out into a sidecar rather than living inside the main container?

#### **Himanshu:**

- Log collection and forwarding to a central logging backend
- Metrics collection and exposing them for scraping
- Proxying network traffic for a service mesh
- Syncing configuration or secrets from an external source

#### **Interviewer:**

Why pull that responsibility out into a separate container instead of just adding it to the main application code?

#### **Himanshu:**

Separation of concerns is the biggest reason. The application team should not need to own logging or proxy logic inside their own codebase.

A sidecar can be written once and reused across many completely different application teams without touching their code at all.

It can also be updated and redeployed independently from the application itself as long as the interface between them stays stable.

#### **Interviewer:**

Does a sidecar container share resource limits with the main container or does it get its own?

#### **Himanshu:**

Each container in a Pod gets its own resource requests and limits defined separately.

But they do share the Pod's overall scheduling. If either container needs more room the whole Pod needs a node with enough capacity for both combined.

#### **Interviewer:**

Have you deployed a sidecar in production and what value did it add?

#### **Himanshu:**

Yes we added an Envoy sidecar in front of several services as part of adopting a service mesh.

It handled mutual TLS between services and detailed traffic metrics without a single line of change inside any application codebase.

That separation meant the platform team could roll out mesh wide security improvements without ever needing application teams to redeploy their own code.
