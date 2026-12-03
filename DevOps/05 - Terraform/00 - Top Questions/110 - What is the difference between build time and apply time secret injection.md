# What is the difference between build time and apply time secret injection

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-build-time-and-apply-time-secret-injection

#### **Interviewer:**

What is the actual difference between build time and apply time secret injection?

#### **Himanshu:**

Build time injection bakes a secret into an artifact like a machine image before Terraform ever runs.

Apply time injection has Terraform itself pull the secret live during plan and apply through a data source.

#### **Interviewer:**

What are the actual practical tradeoffs between these two approaches?

#### **Himanshu:**

- Build time injection means the secret is fixed at build time and does not automatically update without rebuilding
- Apply time injection always reflects the current live secret value on every run
- Build time keeps the secret out of Terraform state entirely while apply time means it ends up recorded there

#### **Interviewer:**

Why would that state exposure tradeoff matter enough to sometimes prefer build time injection despite its staleness downside?

#### **Himanshu:**

Because for highly sensitive credentials never having them touch Terraform state at all can be worth the inconvenience of needing a rebuild to rotate them.

It is a real security versus convenience tradeoff. Not a universally correct choice for every kind of secret.

#### **Interviewer:**

Would you recommend a hybrid approach using both build time and apply time injection depending on the specific secret?

#### **Himanshu:**

Yes. The most sensitive credentials baked in at build time and never touching Terraform at all. Less sensitive or more frequently rotated ones handled through apply time injection instead.

Making that call per secret based on its actual sensitivity and rotation frequency is more thoughtful than applying one single blanket policy across every secret regardless of its actual risk profile.

#### **Interviewer:**

Have you made this kind of per secret decision between build time and apply time injection for a real project?

#### **Himanshu:**

Yes our most sensitive root level credentials were baked into machine images at build time specifically so they would never touch Terraform state at all.

Less sensitive application level configuration values that changed more frequently were handled through apply time data sources for the convenience of automatic updates without needing a rebuild.

That split reflected a deliberate risk based decision rather than defaulting to one single approach applied uniformly regardless of how sensitive each specific secret was.
