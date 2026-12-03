# What happens if two people run terraform apply at the same time without locking

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-happens-if-two-people-run-terraform-apply-at-the-same-time-without-locking

#### **Interviewer:**

What happens if two people run terraform apply at the same time without any state locking in place?

#### **Himanshu:**

Both operations could read the same starting state and independently compute their own separate plans.

Whichever one writes back to state last can silently overwrite the other's changes. Leaving state out of sync with what exists.

#### **Interviewer:**

Can you walk through a concrete example of how that mismatch would manifest?

#### **Himanshu:**

- Person A creates a new resource and writes it to state
- Person B started from state before that write and does not know about it
- Person B's own apply completes and overwrites state without ever including person A's new resource
- State now believes person A's resource does not exist even though it is running

#### **Interviewer:**

What would the practical consequence of that mismatch look like on the next terraform plan?

#### **Himanshu:**

Terraform would think that orphaned resource needs to be created again since state has no record of it.

Depending on the resource type this could mean a duplicate resource getting created or a confusing error if the platform rejects a naming conflict.

#### **Interviewer:**

Is this kind of corruption recoverable once it has already happened?

#### **Himanshu:**

Often yes through careful manual state manipulation like importing the orphaned resource back into state.

It is tedious and risky work though. Preventing the race condition in the first place through proper locking is far better than needing to recover from it after the fact.

#### **Interviewer:**

Have you experienced this kind of state race condition before your team adopted proper locking?

#### **Himanshu:**

Yes early on two of us applied nearly simultaneously against a shared local state file we had not yet moved to a proper remote backend.

It resulted in exactly this kind of silent overwrite and we spent a stressful afternoon manually reconciling state against what existed in the cloud console.

That incident was directly what pushed us to migrate to remote state with proper locking within the same week rather than treating it as a someday improvement.
