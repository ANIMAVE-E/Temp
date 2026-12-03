# What is Helm and why would you use it over raw manifests

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-helm-and-why-would-you-use-it-over-raw-manifests

#### **Interviewer:**

What is Helm and why would you use it over raw manifests?

#### **Himanshu:**

Helm is a package manager for Kubernetes. It bundles a set of manifests into a reusable templated package called a chart.

You would use it to avoid duplicating near identical YAML across environments and to make deploying complex applications repeatable.

#### **Interviewer:**

What does that templating let you do that raw manifests on their own cannot?

#### **Himanshu:**

- Parameterize values like replica count or image tag through a single values file
- Reuse the exact same chart across dev staging and production with different values
- Package a full application's worth of resources as one versioned installable unit

#### **Interviewer:**

How does Helm track what it has installed so it can upgrade or roll back cleanly later?

#### **Himanshu:**

It keeps a release history for each install recording exactly which chart version and values were used.

That history is what lets helm rollback revert an entire release back to a previous known good state in one command.

#### **Interviewer:**

Is there ever a real downside to reaching for Helm rather than just writing plain manifests directly?

#### **Himanshu:**

Yes for something simple the templating adds a layer of indirection that can make debugging harder.

Reading a rendered template's actual final YAML sometimes takes an extra step compared to just reading a plain manifest file directly.

#### **Interviewer:**

Have you adopted Helm for a real application and what problem did it solve for your team?

#### **Himanshu:**

Yes we packaged a multi service application as a Helm chart after getting tired of maintaining nearly identical manifest copies for each environment.

One chart with different values files per environment replaced what had been dozens of slightly diverging YAML files scattered across our repository.

It also made rollbacks during a bad deploy dramatically faster since helm rollback reverted everything in one command instead of manually reapplying old manifests.
