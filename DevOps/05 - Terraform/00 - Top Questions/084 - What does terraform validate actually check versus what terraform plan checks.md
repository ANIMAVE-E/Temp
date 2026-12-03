# What does terraform validate actually check versus what terraform plan checks

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-does-terraform-validate-actually-check-versus-what-terraform-plan-checks

#### **Interviewer:**

What does terraform validate check versus what terraform plan checks?

#### **Himanshu:**

Validate checks configuration correctness in isolation. Syntax valid references and correct argument usage. Without ever contacting any real provider.

Plan contacts providers to refresh state and computes a real diff against actual infrastructure. A deeper and more expensive check.

#### **Interviewer:**

Why does validate not need any real provider credentials to run at all?

#### **Himanshu:**

- It only checks your configuration's internal structure and correctness
- It never queries any real infrastructure or provider API
- This makes it fast and safe to run even without any actual cloud access configured

#### **Interviewer:**

What kind of mistake would validate miss that only plan would catch?

#### **Himanshu:**

Something like a resource that would fail due to an actual naming conflict with existing infrastructure. Validate has no visibility into real world state at all to catch that.

Anything requiring knowledge of actual current infrastructure state is beyond what validate alone was ever designed to check.

#### **Interviewer:**

Given that plan catches more why would you still bother running validate separately at all?

#### **Himanshu:**

Because validate is dramatically faster and requires no credentials. Running it first catches a whole category of mistakes before ever needing the slower more expensive plan step.

It is about failing fast on cheap checks before investing in the more expensive ones. Not about validate being a complete replacement for plan.

#### **Interviewer:**

Have you structured a real pipeline to run these checks in this specific fast to slow order?

#### **Himanshu:**

Yes our pipeline runs fmt check then validate and only proceeds to the actual plan step if both of those cheaper checks pass first.

That ordering meant a broken configuration failed within seconds through validate rather than waiting minutes for a full plan to fail on something validate could have caught immediately.

It kept our feedback loop fast for contributors making simple mistakes that did not deserve the full cost of a real plan run to discover.
