# What is a Terraform variable and how do you define one

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-terraform-variable-and-how-do-you-define-one

#### **Interviewer:**

What is a Terraform variable and how do you define one?

#### **Himanshu:**

An input parameter that lets a configuration accept values from outside rather than hardcoding everything directly.

You define one with a variable block specifying a name and optionally a type description and default value.

#### **Interviewer:**

What are the actual different ways you can supply a value for a declared variable at runtime?

#### **Himanshu:**

- A default value defined directly in the variable block itself
- A command line flag passed to plan or apply
- A variable definitions file with a tfvars extension
- An environment variable prefixed with TF_VAR

#### **Interviewer:**

If a variable has values supplied through multiple of those methods at once which one wins?

#### **Himanshu:**

Terraform follows a defined precedence order where command line flags and explicit tfvars files generally override environment variables and defaults.

Understanding that precedence matters when debugging why a variable seems to have an unexpected value despite what you thought you had set.

#### **Interviewer:**

Why would a team prefer a tfvars file over passing values directly on the command line?

#### **Himanshu:**

Because a tfvars file can be version controlled and reviewed just like any other configuration.

Command line flags are easy to forget or type inconsistently between runs. A tfvars file gives you one reliable durable source for those values instead.

#### **Interviewer:**

Have you been confused by variable precedence during a real debugging session?

#### **Himanshu:**

Yes a variable seemed to have the wrong value during a plan despite our tfvars file clearly showing the correct one.

It turned out a leftover environment variable from an earlier test session was overriding it since environment variables take precedence over defaults but we had forgotten it was even set.

Clearing that stray environment variable resolved it immediately and it became a habit to check for exactly that kind of leftover state whenever a variable value looks unexpectedly wrong.
