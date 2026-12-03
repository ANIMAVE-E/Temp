# How would you migrate state from a local backend to a remote backend safely

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-migrate-state-from-a-local-backend-to-a-remote-backend-safely

#### **Interviewer:**

How would you migrate state from a local backend to a remote backend safely?

#### **Himanshu:**

Adding the new backend configuration and running terraform init which detects the change and prompts to copy existing state into the new location.

Terraform handles the actual copy for you as part of that init process rather than requiring manual state manipulation.

#### **Interviewer:**

What would you want to verify before and after running that migration to make sure it went cleanly?

#### **Himanshu:**

- Taking a manual backup of the local state file before starting just in case
- Confirming the new remote backend is reachable and properly configured beforehand
- Running terraform plan after migration to confirm it shows zero unexpected changes

#### **Interviewer:**

Why does that backup step matter given Terraform handles the migration itself automatically?

#### **Himanshu:**

Because even a reliable automated process deserves a safety net in case something unexpected happens during the migration itself.

Having that backup means you could always restore from it if the migration somehow went wrong. Rather than being left with no recovery option at all.

#### **Interviewer:**

Does everyone on the team need to coordinate around this kind of migration or can it just happen silently?

#### **Himanshu:**

It needs coordination. Anyone else running Terraform against the old local state location during the transition could create a real conflict.

Communicating clearly with the team about exactly when the migration is happening and confirming everyone has pulled the updated backend configuration afterward avoids that kind of confusion.

#### **Interviewer:**

Have you performed this kind of local to remote state migration for a real project?

#### **Himanshu:**

Yes for an early stage project that started with local state before we had properly set up a remote backend.

We backed up the local state file manually added the S3 backend configuration and ran init which handled the actual copy cleanly. A follow up plan confirmed zero unexpected changes afterward.

The whole migration took maybe fifteen minutes and the manual backup we took beforehand ended up being unnecessary in the end. Though having it gave us confidence to proceed without unnecessary anxiety.
