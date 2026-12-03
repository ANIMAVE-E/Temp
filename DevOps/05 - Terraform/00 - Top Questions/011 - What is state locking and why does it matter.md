# What is state locking and why does it matter

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-state-locking-and-why-does-it-matter

#### **Interviewer:**

What is state locking and why does it matter?

#### **Himanshu:**

A mechanism that prevents more than one Terraform operation from modifying the same state at the same time.

It matters because two simultaneous applies against the same state could corrupt it or produce conflicting infrastructure changes.

#### **Interviewer:**

What would happen without state locking if two people ran apply at nearly the same moment?

#### **Himanshu:**

- Both operations could read the same starting state before either one finished writing back
- One person's changes could silently overwrite the other's in the final state file
- The real infrastructure could end up out of sync with what state records

#### **Interviewer:**

How does a remote backend like S3 with DynamoDB implement that locking mechanism?

#### **Himanshu:**

Terraform writes a lock record to DynamoDB before starting any operation that would modify state.

A second operation attempting to start while that lock exists is blocked until the first one finishes and releases it.

#### **Interviewer:**

What would you do if a lock got stuck and would not release even though nothing was running anymore?

#### **Himanshu:**

Terraform provides a force unlock command specifically for this situation. Though it needs to be used carefully.

Before force unlocking you would want to be certain no other process is still running against that state to avoid the exact corruption locking was meant to prevent.

#### **Interviewer:**

Have you run into a stuck lock in a real environment and how did you handle it?

#### **Himanshu:**

Yes a CI pipeline run was killed abruptly due to an infrastructure issue and left its lock behind without releasing it properly.

We confirmed no other process was running against that state before using force unlock to clear it and let the next legitimate run proceed.

After that we added a cleanup step to our pipeline specifically to handle abrupt terminations more gracefully going forward.
