# How does Terraform handle sensitive values in state and in plan output

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-does-terraform-handle-sensitive-values-in-state-and-in-plan-output

#### **Interviewer:**

How does Terraform handle sensitive values differently in state versus in plan output?

#### **Himanshu:**

In plan and apply output sensitive values are redacted and shown as a placeholder rather than the real value.

In state the actual real value is still stored in plain form regardless of whether it was marked sensitive.

#### **Interviewer:**

Why does that distinction between output redaction and state storage matter for how you protect a real configuration?

#### **Himanshu:**

- Marking something sensitive protects against accidental exposure in logs and terminal output
- It does nothing to protect the value once it is sitting in state itself
- Protecting state access through encryption and strict permissions is a separate and equally necessary concern

#### **Interviewer:**

What would happen if someone with read access to your state file wanted to see a value marked sensitive?

#### **Himanshu:**

They could read it directly from the state file itself since the sensitive marking only affects CLI output. Not the underlying stored data.

This is exactly why access to the state backend itself needs to be treated with the same seriousness as access to a secrets manager.

#### **Interviewer:**

Does using a proper remote backend with encryption at rest solve this state exposure concern completely?

#### **Himanshu:**

It helps significantly but is not a complete answer on its own. Anyone with legitimate read access to that backend can still read the plain values.

Tight IAM permissions scoping who can read that specific state file is what closes the remaining gap that encryption at rest alone does not fully address.

#### **Interviewer:**

Have you had to tighten state access specifically because of this gap between output redaction and actual state storage?

#### **Himanshu:**

Yes we found our state backend's read permissions were broader than they needed to be. Letting more engineers read raw state than needed access to those specific sensitive values.

Scoping that access down to just the specific team responsible for that infrastructure closed a real gap that sensitive variable marking alone had never addressed.

It was a good reminder that sensitive marking and state access control are two separate protections that both need real deliberate attention.
