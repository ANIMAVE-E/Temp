# What is Kustomize and how does it differ from Helm

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-kustomize-and-how-does-it-differ-from-helm

#### **Interviewer:**

What is Kustomize and how does it differ from Helm?

#### **Himanshu:**

A tool built into kubectl for customizing raw Kubernetes manifests without templating.

It applies patches on top of a shared base rather than rendering placeholder syntax the way Helm does.

#### **Interviewer:**

What does a typical Kustomize directory structure look like in practice?

#### **Himanshu:**

- A base folder containing the common manifests shared across environments
- A kustomization.yaml file listing those manifests and any transformations
- Overlay folders per environment each with their own smaller kustomization.yaml applying specific patches

#### **Interviewer:**

What kinds of changes can a Kustomize overlay make to the base manifests?

#### **Himanshu:**

Things like changing image tags adjusting replica counts adding labels or patching specific fields on a specific resource.

Each patch targets a specific resource by name and kind so changes stay precise rather than needing to rewrite the entire manifest.

#### **Interviewer:**

Since Kustomize is built directly into kubectl does that mean it needs no separate tooling to use at all?

#### **Himanshu:**

Correct. Running kubectl apply with the dash k flag against a kustomization directory works without installing anything extra.

That built in availability is part of why some teams reach for it. There is zero additional tooling to onboard beyond kubectl itself.

#### **Interviewer:**

Have you set up a Kustomize base and overlay structure for a real multi environment deployment?

#### **Himanshu:**

Yes we had a base directory with the common Deployment and Service manifests shared across dev staging and production.

Each environment's overlay patched just the replica count and resource limits specific to that environment while everything else stayed inherited from the shared base.

It made the actual per environment differences extremely easy to review since each overlay file was small and focused only on what changed.
