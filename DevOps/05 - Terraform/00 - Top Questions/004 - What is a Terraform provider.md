# What is a Terraform provider

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-terraform-provider

#### **Interviewer:**

What is a Terraform provider?

#### **Himanshu:**

A plugin that lets Terraform interact with a specific platform's API. AWS Azure GCP Kubernetes and hundreds of others each have their own.

It translates your Terraform configuration into actual API calls against that platform.

#### **Interviewer:**

How does a provider know how to translate a resource block into the correct API calls for that specific platform?

#### **Himanshu:**

Each provider ships its own resource type definitions mapping directly to that platform's actual API operations.

When you write a resource block Terraform hands it off to the matching provider which knows exactly how to create read update or delete that specific resource type.

#### **Interviewer:**

Can a single Terraform configuration use more than one provider at once?

#### **Himanshu:**

- Yes multiple providers can be declared and used together in the same configuration
- A common pattern uses an AWS provider alongside a Kubernetes provider for resources running inside an EKS cluster
- Each provider is configured independently with its own credentials and settings

#### **Interviewer:**

Why does provider version matter so much for keeping a Terraform configuration stable over time?

#### **Himanshu:**

Because providers are updated independently of Terraform itself and newer versions can introduce breaking changes to resource schemas.

Pinning a provider version protects you from an unexpected breaking change showing up the next time someone runs terraform init without anyone realizing the provider itself had updated.

#### **Interviewer:**

Have you been affected by an unexpected provider version change in a real project?

#### **Himanshu:**

Yes a provider upgrade changed the default value for a specific resource attribute we had never explicitly set ourselves.

The next terraform plan after that upgrade showed an unexpected diff across dozens of resources purely because of that changed default. Not because we had changed our configuration.

After that we started pinning provider versions explicitly everywhere and only upgrading deliberately after reviewing the provider's own changelog first.
