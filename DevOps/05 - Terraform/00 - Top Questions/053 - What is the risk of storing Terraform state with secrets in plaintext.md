# What is the risk of storing Terraform state with secrets in plaintext

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-risk-of-storing-terraform-state-with-secrets-in-plaintext

#### **Interviewer:**

What is the actual risk of storing Terraform state containing secrets in plaintext?

#### **Himanshu:**

Anyone with read access to that state file can see those secrets directly regardless of how they were originally marked in configuration.

A generated database password an API key or any other sensitive attribute stored by a resource ends up sitting there in plain readable form.

#### **Interviewer:**

What are the actual concrete ways this risk could realistically be exploited in a real environment?

#### **Himanshu:**

- An overly broad IAM permission letting more people read the state backend than need to
- A state file accidentally committed to a git repository instead of a proper remote backend
- A backup or log of the state backend itself being less carefully protected than the primary storage

#### **Interviewer:**

Why does that second scenario about accidentally committing state to git happen more often than people expect?

#### **Himanshu:**

Because early in a project before remote state is set up local state files can easily get swept into a git add without anyone specifically checking what was included.

A proper gitignore entry for state files is a small thing that prevents a serious mistake if forgotten.

#### **Interviewer:**

What would you recommend as baseline protections against this risk for any real Terraform setup?

#### **Himanshu:**

A remote backend with encryption at rest tightly scoped IAM access and a gitignore entry preventing any local state file from ever being committed.

Treating the state backend with the same seriousness as a secrets manager rather than as just another storage location is the right mental model.

#### **Interviewer:**

Have you caught or prevented a real exposure risk related to state containing secrets?

#### **Himanshu:**

Yes during a security review we found our state backend's read permissions were far broader than necessary. Letting nearly the entire engineering org read state containing several database credentials.

Scoping that access down to just the infrastructure team who needed it closed a real and previously unnoticed exposure risk.

It was a good reminder to periodically audit exactly who can read state. Not just assume the initial setup stayed appropriately scoped over time as the team grew.
