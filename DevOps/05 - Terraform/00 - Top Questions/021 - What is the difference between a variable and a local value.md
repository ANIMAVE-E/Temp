# What is the difference between a variable and a local value

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-a-variable-and-a-local-value

#### **Interviewer:**

What is the actual difference between a variable and a local value in Terraform?

#### **Himanshu:**

A variable is an external input someone else supplies to your configuration.

A local value is computed internally from expressions within the configuration itself and cannot be set from outside.

#### **Interviewer:**

What would motivate using a local value instead of just repeating an expression everywhere it is needed?

#### **Himanshu:**

- Avoiding duplicating the same computed expression across many resource blocks
- Giving a complex expression a clear descriptive name that documents its purpose
- Making a later change to that computation only require editing one place

#### **Interviewer:**

Can a local value reference a variable or does it need to be fully self contained?

#### **Himanshu:**

Yes locals commonly reference variables along with resource attributes and other locals to build up derived values.

A local is just an expression evaluated once and reused. It can reference anything else available in that same module's scope.

#### **Interviewer:**

Why would you choose to expose something as a variable rather than just computing it as a local?

#### **Himanshu:**

Because a variable is meant for something external that the caller needs control over.

If a value should never change based on external input and is purely derived from other configuration a local is the more appropriate and honest choice.

#### **Interviewer:**

Have you used a local value to clean up a messy repeated expression in a real configuration?

#### **Himanshu:**

Yes we had the same tag merging expression combining common tags with resource specific ones repeated across a dozen different resource blocks.

Extracting that into a single local value meant every resource referenced the same clean computed result and updating the tagging logic only required changing it in one place.

It also made every individual resource block noticeably easier to read once that repeated expression was no longer cluttering each one.
