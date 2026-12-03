# How would you structure Terraform code for multiple environments like dev staging and prod

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-structure-terraform-code-for-multiple-environments-like-dev-staging-and-prod

#### **Interviewer:**

How would you structure Terraform code for multiple environments like dev staging and production?

#### **Himanshu:**

A shared module defining the reusable infrastructure pattern with separate directories per environment each calling that module.

Each environment directory has its own state its own variable values and its own isolated apply lifecycle.

#### **Interviewer:**

What does a typical directory layout for this kind of structure look like?

#### **Himanshu:**

- A modules directory holding the shared reusable infrastructure logic
- Separate environments directories like dev staging and prod
- Each environment directory calling the shared module with its own specific variable values

#### **Interviewer:**

Why would this directory based separation be preferred over using workspaces for critical environments?

#### **Himanshu:**

Because it makes the current environment visually obvious from your working directory rather than depending on remembering which workspace is currently active.

It also lets each environment have different backend configuration if needed. Something workspaces sharing one backend cannot easily express.

#### **Interviewer:**

Does this structure make it harder to keep environments consistent with each other compared to a single shared configuration?

#### **Himanshu:**

It can if the shared module is not well maintained since drift between environment specific values could accumulate over time.

Keeping the shared module itself as the single source of truth for structure while letting only intentional variable values differ per environment is what keeps this approach maintainable.

#### **Interviewer:**

Have you adopted this exact structure for a real multi environment setup and how did it hold up over time?

#### **Himanshu:**

Yes we structured our infrastructure exactly this way with a shared module and separate environment directories for dev staging and production.

It held up well over more than a year of active development. Any structural improvement to the shared module automatically benefited every environment on their next apply.

The clear visual separation between environment directories also meaningfully reduced the risk of anyone accidentally applying against the wrong environment by mistake.
