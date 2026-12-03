# What is the difference between a backend and a provider

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-a-backend-and-a-provider

#### **Interviewer:**

What is the actual difference between a backend and a provider in Terraform?

#### **Himanshu:**

A backend determines where state is stored and how operations are executed.

A provider determines how Terraform talks to a specific platform's API to manage resources.

#### **Interviewer:**

Can a single Terraform configuration use an AWS provider while storing state in an Azure backend or is that not allowed?

#### **Himanshu:**

- Yes backend and provider are independent of each other
- You could store state in an S3 backend while managing resources through an Azure provider
- The backend has no relationship to which platform your actual resources live on

#### **Interviewer:**

Why does that independence matter in practice for how teams structure their Terraform setup?

#### **Himanshu:**

Because it means your choice of where to store state is not constrained by which cloud you are provisioning resources in.

A team could standardize on one backend like Terraform Cloud across every configuration regardless of whether individual configurations manage AWS Azure or GCP resources.

#### **Interviewer:**

Is there ever a reason to want your backend and your primary provider to be the same cloud platform?

#### **Himanshu:**

Sometimes for simplicity or to avoid depending on an additional third party service beyond what you are already using.

An all AWS shop storing state in S3 rather than introducing a separate service just for state storage is a reasonable and common choice for that reason.

#### **Interviewer:**

Have you worked on a configuration where the backend and the primary provider were different platforms?

#### **Himanshu:**

Yes we used Terraform Cloud as our backend across configurations that separately managed AWS Azure and GCP resources.

Standardizing on one backend regardless of the target cloud gave us one consistent place for state management and access control across every team working across all three providers.

It simplified onboarding since every engineer only needed to understand one backend workflow no matter which specific cloud platform their particular project happened to target.
