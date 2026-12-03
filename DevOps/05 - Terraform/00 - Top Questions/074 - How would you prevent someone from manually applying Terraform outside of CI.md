# How would you prevent someone from manually applying Terraform outside of CI

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-prevent-someone-from-manually-applying-terraform-outside-of-ci

#### **Interviewer:**

How would you prevent someone from manually applying Terraform outside of your CI pipeline?

#### **Himanshu:**

Restricting the credentials capable of applying changes so only the CI pipeline's own identity has that level of access.

Individual engineers would have read only or plan only access. Never full apply level credentials on their own local machines.

#### **Interviewer:**

What are the actual practical mechanisms for enforcing this kind of restriction?

#### **Himanshu:**

- IAM policies scoping apply level permissions to only the CI pipeline's own service identity
- State backend locking that only the CI environment is configured to properly authenticate against
- Terraform Cloud or similar platforms enforcing that applies only happen through their own managed workflow

#### **Interviewer:**

Why does restricting credentials matter more than just relying on team policy and trust alone?

#### **Himanshu:**

Because policy alone depends entirely on everyone following it correctly every single time without exception.

A technical restriction enforces the boundary regardless of whether someone forgets or deliberately decides to bypass the agreed process during a moment of pressure.

#### **Interviewer:**

Is there ever a legitimate emergency scenario where bypassing this restriction might be necessary?

#### **Himanshu:**

Yes for a break glass emergency scenario some teams maintain a separate tightly controlled emergency access path.

That path should still be logged and reviewed after the fact even if it bypasses the normal CI enforced flow for the sake of emergency speed.

#### **Interviewer:**

Have you implemented this kind of credential restriction and did it ever get tested by a real attempted bypass?

#### **Himanshu:**

Yes we scoped apply level IAM permissions to only our CI pipeline's own service role after finding several engineers still had local apply access left over from before we tightened things.

A later attempt to apply locally correctly failed with a permissions error. Confirming the restriction was working as intended rather than just existing as an unenforced policy on paper.

That real test gave us confidence the restriction was protecting production rather than being something people could still work around if they wanted to.
