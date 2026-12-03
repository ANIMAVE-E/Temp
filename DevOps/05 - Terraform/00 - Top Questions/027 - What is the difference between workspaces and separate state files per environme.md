# What is the difference between workspaces and separate state files per environment

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-workspaces-and-separate-state-files-per-environment

#### **Interviewer:**

What is the actual difference between using workspaces versus separate state files per environment?

#### **Himanshu:**

Workspaces share the same configuration code and backend but track separate state within that same backend.

Separate state files per environment usually means separate directories or separate backend configurations entirely. Independent from each other.

#### **Interviewer:**

What real risk does the shared backend nature of workspaces introduce that separate directories avoid?

#### **Himanshu:**

- A mistake in the shared configuration code affects every workspace at once
- Accidentally running apply against the wrong workspace is a easy mistake to make
- Separate directories physically force you to be in the correct location before applying

#### **Interviewer:**

Why would that accidental wrong workspace apply be easier to make than you might expect?

#### **Himanshu:**

Because switching workspaces is just a quick command and it is easy to forget which one is currently active before running apply.

Separate directories make the current environment visually obvious from your current working directory alone. Workspaces require actively checking rather than it being immediately visible.

#### **Interviewer:**

Given that risk would you recommend workspaces for critical environments like production?

#### **Himanshu:**

Generally no. For anything critical the extra safety of a physically separate directory and often a separate backend is worth the small amount of code duplication.

Workspaces are a better fit for lower stakes environments like ephemeral feature branch environments where the convenience outweighs that accidental apply risk.

#### **Interviewer:**

Have you had a near miss caused by applying against the wrong workspace?

#### **Himanshu:**

Yes someone intended to apply against staging but had forgotten they were still switched to the production workspace from an earlier session.

We caught it during plan review since the proposed changes clearly did not match what staging should have looked like at that point.

That near miss was directly what pushed us to move production onto its own separate directory and backend rather than continuing to rely on workspace switching for anything that critical.
