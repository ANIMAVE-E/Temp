# When would you use terraform apply -target and why is it discouraged generally

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-when-would-you-use-terraform-apply-target-and-why-is-it-discouraged-generally

#### **Interviewer:**

When would you use terraform apply with the target flag and why is it generally discouraged?

#### **Himanshu:**

Narrow emergency scenarios where you need to fix or create one specific resource quickly without a full plan across everything.

It is discouraged generally because it bypasses Terraform's normal complete dependency and consistency checking across your whole configuration.

#### **Interviewer:**

What are some concrete scenarios where reaching for target might be justified despite the general discouragement?

#### **Himanshu:**

- A single resource is broken and blocking a full plan from even completing successfully
- An urgent fix is needed and there is not time to resolve every other pending change first
- Debugging a specific resource's behavior in isolation without triggering changes elsewhere

#### **Interviewer:**

What would you need to do immediately after using target to make sure your configuration stayed consistent?

#### **Himanshu:**

Running a full plan without any target restriction to confirm nothing was left in an inconsistent or partially applied state.

Treating target as a temporary narrow fix rather than a normal everyday workflow is what keeps this practice from becoming a real long term liability.

#### **Interviewer:**

Why does Terraform's own documentation warn against using target as a routine practice rather than an occasional emergency tool?

#### **Himanshu:**

Because routinely narrowing scope means you are routinely skipping the full dependency and consistency validation that makes Terraform's plan trustworthy.

Over time that habit can lead to configuration and real infrastructure drifting apart without anyone noticing since a full comprehensive plan was never run to catch it.

#### **Interviewer:**

Have you seen a team overuse target as a routine workflow and what problems did that habit eventually cause?

#### **Himanshu:**

Yes a team habitually used target to apply specific changes quickly without ever running a full plan across their broader configuration.

Over time drift accumulated in parts of their infrastructure that a comprehensive plan would have caught much earlier if it had been run regularly.

Breaking that habit and returning to full plans as the default with target reserved strictly for real emergencies took some discipline but caught and resolved a surprising amount of accumulated drift almost immediately.
