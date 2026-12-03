# What is IAM in GCP and how does it differ conceptually from AWS IAM

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-iam-in-gcp-and-how-does-it-differ-conceptually-from-aws-iam

#### **Interviewer:**

What is IAM in GCP and how does it differ conceptually from AWS IAM?

#### **Himanshu:**

GCP IAM controls who can perform what actions on which resources through role bindings applied at various levels of the hierarchy.

Conceptually it differs from AWS IAM by binding roles directly to resources at any hierarchy level rather than primarily attaching policies to identities.

#### **Interviewer:**

Why does this resource centric binding model matter for how access control gets applied across a GCP environment?

#### **Himanshu:**

- Bindings can apply at the Organization folder project or individual resource level all inheriting downward
- That flexibility lets access control apply at exactly the right scope for a given need
- AWS IAM's more identity centric model works differently even though both achieve similar overall access control goals

#### **Interviewer:**

What would an engineer experienced with AWS IAM need to unlearn or adjust when first working with GCP IAM?

#### **Himanshu:**

Getting comfortable with role bindings applying and inheriting at multiple hierarchy levels rather than primarily attaching to identities.

That inheritance model is central to how GCP IAM truly works and differs meaningfully from AWS's more identity focused approach.

#### **Interviewer:**

Would you say one of these two IAM models is objectively better or are they just different approaches to the same problem?

#### **Himanshu:**

They are different approaches to the same underlying problem rather than one being objectively better than the other.

Each reflects the broader architectural philosophy of its respective cloud platform rather than a simple quality difference.

#### **Interviewer:**

Have you helped an engineer experienced with AWS IAM transition to understanding GCP IAM's hierarchy based binding model?

#### **Himanshu:**

Yes an engineer strong in AWS IAM initially expected policies to attach primarily to identities the way AWS typically works.

Walking through how GCP IAM bindings inherit down the resource hierarchy helped that mental model click for them relatively quickly.

That transition reinforced how much foundational IAM knowledge transfers across platforms despite real differences in the specific model.
