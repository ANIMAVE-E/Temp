# How would you write a script to validate that a Terraform plan does not include destructive changes

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-validate-that-a-terraform-plan-does-not-include-destructive-changes

#### **Interviewer:**

How would you write a script to validate that a Terraform plan does not include destructive changes?

#### **Himanshu:**

Generating the plan output in a structured format then parsing it to check for any actual destroy or replace actions.

If any destructive action is found the script fails the pipeline rather than letting it silently proceed.

#### **Interviewer:**

Why would you parse structured plan output rather than scanning the plain text summary Terraform prints by default?

#### **Himanshu:**

- Structured output is far more reliable to parse programmatically than free form text
- The plain text summary format could change between Terraform versions and break simple text matching
- Structured data gives precise access to exactly which resources are being destroyed or replaced

#### **Interviewer:**

Would you block every single destructive change or allow some through with extra approval?

#### **Himanshu:**

Blocking by default with an explicit override mechanism for cases where a destructive change is intentional.

That override should require clear justification rather than being a routine bypass anyone can casually invoke.

#### **Interviewer:**

What would you include in the failure message when this check blocks a plan?

#### **Himanshu:**

The specific resources flagged as destroyed or replaced so whoever submitted the change can understand why it was blocked.

That specificity helps them decide whether the destructive change was intentional or an unexpected mistake.

#### **Interviewer:**

Have you built and used this kind of destructive change check and did it prevent an accidental deletion?

#### **Himanshu:**

Yes a pipeline check parsed Terraform plan output and blocked any change involving an actual resource destroy action.

It once caught a plan that would have destroyed a production database due to an accidental configuration change.

That catch prevented what would have been a significant real incident before it ever reached apply.
