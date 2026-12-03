# What is a Terraform backend

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-terraform-backend

#### **Interviewer:**

What is a Terraform backend?

#### **Himanshu:**

The configuration that determines where Terraform stores its state and how operations like apply are executed.

It can be as simple as a local file or as sophisticated as a fully remote backend with locking and encryption.

#### **Interviewer:**

What are the actual categories of backends Terraform supports?

#### **Himanshu:**

- Local backend storing state as a plain file on disk
- Remote backends like S3 Azure Storage or GCS storing state in cloud storage
- Terraform Cloud's own backend which also handles remote execution of operations

#### **Interviewer:**

Does a backend change what commands you run or just where the resulting state ends up stored?

#### **Himanshu:**

For most backends the commands themselves stay exactly the same. Only where state is stored changes.

Terraform Cloud's backend is a bit different since it can also run the actual plan and apply operations remotely rather than just storing state.

#### **Interviewer:**

Why would running operations remotely through something like Terraform Cloud matter beyond just where state lives?

#### **Himanshu:**

Because it gives you a consistent execution environment regardless of who or what is triggering that run.

It also centralizes access control and audit logging for every apply in one place rather than depending on wherever each individual engineer's local machine happens to be configured.

#### **Interviewer:**

Have you migrated between two different backend types for a real project?

#### **Himanshu:**

Yes we migrated from a plain S3 backend to Terraform Cloud specifically to get centralized run history and policy enforcement across our whole team.

The actual state migration itself was straightforward using Terraform's built in backend migration support. Most of the real effort went into setting up the new workspace configuration and access controls correctly.

Having a single place to see every team member's plan and apply history turned out to be a valuable improvement we had not fully appreciated until we had it.
