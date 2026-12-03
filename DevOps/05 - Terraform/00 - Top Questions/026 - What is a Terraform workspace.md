# What is a Terraform workspace

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-terraform-workspace

#### **Interviewer:**

What is a Terraform workspace?

#### **Himanshu:**

A named instance of state within the same configuration and backend.

It lets you maintain multiple separate states for the same configuration code without duplicating the code itself.

#### **Interviewer:**

What would a practical use of workspaces look like?

#### **Himanshu:**

Using the same module code to manage a dev and a staging environment where each workspace tracks its own independent state.

Switching between workspaces switches which state Terraform reads and writes against without touching the underlying configuration files at all.

#### **Interviewer:**

How does Terraform reference the current workspace from within the configuration itself?

#### **Himanshu:**

- Through a built in terraform.workspace expression
- Commonly used to vary things like resource naming or sizing based on the active workspace
- This lets one configuration adapt its behavior per workspace without duplicating code

#### **Interviewer:**

Are workspaces a good fit for every kind of multi environment setup or does that depend on how different the environments are?

#### **Himanshu:**

They work best when environments are similar and mostly differ in size or scale rather than in fundamental architecture.

If dev and production need meaningfully different resource structures rather than just different sizing workspaces alone can become an awkward fit compared to separate directories with their own configuration.

#### **Interviewer:**

Have you used workspaces for a real multi environment setup and did it hold up as environments diverged over time?

#### **Himanshu:**

Yes we used workspaces for dev staging and production early on when all three were structurally nearly identical.

As production eventually needed different architecture like multi region redundancy that dev never needed workspaces started feeling like an awkward fit for that specific divergence.

We eventually split production into its own separate configuration directory while keeping workspaces for the remaining similar environments. Recognizing when the tool's assumptions stopped matching our actual needs.
