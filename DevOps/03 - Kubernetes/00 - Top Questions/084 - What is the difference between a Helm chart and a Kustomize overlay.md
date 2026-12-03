# What is the difference between a Helm chart and a Kustomize overlay

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-helm-chart-and-a-kustomize-overlay

#### **Interviewer:**

What is the actual difference between a Helm chart and a Kustomize overlay?

#### **Himanshu:**

A Helm chart uses templating with placeholder syntax that gets rendered into final YAML at install time.

A Kustomize overlay starts from plain valid YAML and applies patches on top of a shared base rather than templating anything.

#### **Interviewer:**

Why would some teams prefer Kustomize's patch based approach over Helm's templating approach?

#### **Himanshu:**

Because every file in a Kustomize setup stays valid readable YAML the whole way through. Nothing needs a rendering step to become human readable.

Some teams find that easier to review in a pull request compared to Helm's template syntax mixed into otherwise normal looking YAML.

#### **Interviewer:**

How does a Kustomize overlay structure environment specific differences compared to Helm's values file approach?

#### **Himanshu:**

- A base directory holds the common shared manifests
- Separate overlay directories per environment hold small patch files
- Kustomize merges the base and the relevant overlay together at apply time

#### **Interviewer:**

Does Kustomize have anything equivalent to Helm's packaging and release history features?

#### **Himanshu:**

Not really in the same way. Kustomize is fundamentally a manifest transformation tool. Not a package manager with its own release tracking.

Helm's release history and rollback command are a different category of feature that Kustomize was never designed to replicate.

#### **Interviewer:**

Have you had to choose between Helm and Kustomize for a real project and what tipped the decision?

#### **Himanshu:**

Yes for a project already deeply invested in plain YAML manifests we chose Kustomize specifically to avoid introducing a templating layer the team was not already familiar with.

For a separate project that needed to be distributed and installed by other teams as a reusable package Helm was the clearly better fit because of its packaging and versioning support.

Neither one is universally better. It depends on whether you need packaging and distribution or just clean environment specific patches.
