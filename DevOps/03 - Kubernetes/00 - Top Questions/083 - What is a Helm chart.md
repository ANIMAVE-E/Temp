# What is a Helm chart

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-helm-chart

#### **Interviewer:**

What is a Helm chart exactly?

#### **Himanshu:**

A packaged collection of templated Kubernetes manifests along with metadata describing that package.

It is the actual unit Helm installs upgrades and rolls back as a whole.

#### **Interviewer:**

What does the actual internal structure of a Helm chart typically look like?

#### **Himanshu:**

- A Chart.yaml file holding metadata like the chart name and version
- A values.yaml file holding default configuration values
- A templates directory holding the actual templated manifest files
- Optionally a charts directory holding dependency subcharts

#### **Interviewer:**

How do the values.yaml file and the templates directory work together at install time?

#### **Himanshu:**

Templates reference values using Helm's templating syntax rather than hardcoding them directly.

At install time Helm renders those templates by substituting in the actual values. Either the chart's defaults or ones you explicitly override.

#### **Interviewer:**

Can a chart depend on other charts rather than being fully self contained?

#### **Himanshu:**

Yes through subcharts declared as dependencies in the parent chart's metadata.

This is common for something like a chart that bundles both an application and a dependent piece of infrastructure like a Redis cache as a subchart.

#### **Interviewer:**

Have you authored a Helm chart from scratch for a real application?

#### **Himanshu:**

Yes for an internal service we templated its Deployment Service and ConfigMap into a chart with a values file controlling replica count resource limits and image tag.

That let every environment from local development through production reuse the exact same chart with only the values file changing between them.

Keeping that single source of chart logic meant a fix to one template applied consistently everywhere instead of needing to be copied across separate environment specific files.
