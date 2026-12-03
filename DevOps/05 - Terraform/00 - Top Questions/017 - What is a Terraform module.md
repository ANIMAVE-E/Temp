# What is a Terraform module

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-terraform-module

#### **Interviewer:**

What is a Terraform module?

#### **Himanshu:**

A reusable container of Terraform configuration bundling related resources together behind a defined set of inputs and outputs.

It lets you package infrastructure patterns once and reuse them across many places without copying the same resource blocks repeatedly.

#### **Interviewer:**

What would motivate a team to extract part of their configuration into its own module rather than keeping everything flat?

#### **Himanshu:**

- The same pattern of resources is needed in more than one place
- A logical grouping of resources becomes easier to reason about as one named unit
- Different teams can consume a shared module without needing to understand its internal details

#### **Interviewer:**

How does a module expose the values other configuration might need after it creates its resources?

#### **Himanshu:**

Through output values defined inside the module.

Whoever calls that module can then reference those outputs directly to wire the module's results into the rest of their own configuration.

#### **Interviewer:**

Is there a real risk of over modularizing a configuration into too many tiny pieces?

#### **Himanshu:**

Yes splitting things too finely can make a configuration harder to follow rather than easier.

A module earns its existence when it represents a real reusable pattern. Extracting one purely for the sake of organization without real reuse can add indirection without real benefit.

#### **Interviewer:**

Have you built a real reusable module and what made it worth extracting?

#### **Himanshu:**

Yes we built a module for our standard VPC pattern including subnets route tables and security groups that every new environment needed identically.

Before that module existed each new environment copied and slightly modified the same block of resources. Leading to subtle inconsistencies across environments over time.

Once every environment consumed the same shared module a fix or improvement made once automatically applied everywhere the next time each environment ran its own apply.
