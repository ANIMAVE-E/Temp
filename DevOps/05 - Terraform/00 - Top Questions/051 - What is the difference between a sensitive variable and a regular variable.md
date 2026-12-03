# What is the difference between a sensitive variable and a regular variable

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-a-sensitive-variable-and-a-regular-variable

#### **Interviewer:**

What is the actual difference between a sensitive variable and a regular variable?

#### **Himanshu:**

A sensitive variable has its value redacted from plan and apply output shown in the terminal.

A regular variable's value is shown plainly wherever it appears in that output.

#### **Interviewer:**

What happens in practice when a sensitive variable's value flows into a resource attribute?

#### **Himanshu:**

- The plan output shows that attribute as redacted rather than the actual value
- Any other value derived from a sensitive one also becomes marked sensitive automatically
- This propagation happens without you needing to manually mark every downstream reference

#### **Interviewer:**

Does marking a variable sensitive prevent its value from being stored in the state file at all?

#### **Himanshu:**

No the actual value is still stored in state in plain form. Sensitive only affects what shows up in CLI output.

This is a common misunderstanding. Protecting the state file itself through proper access control is still necessary regardless of the sensitive flag.

#### **Interviewer:**

Why would that automatic propagation to derived values matter for keeping sensitive data properly protected?

#### **Himanshu:**

Because it means you do not have to manually track and mark every single place a sensitive value eventually flows through your configuration.

Without that automatic propagation a sensitive database password could easily end up displayed in plain text through some downstream expression nobody thought to mark separately.

#### **Interviewer:**

Have you caught a real case where a sensitive value would have leaked into output without this protection?

#### **Himanshu:**

Yes a generated database password fed into a connection string local value and that automatic propagation correctly kept the whole connection string redacted in plan output.

Without that propagation the connection string containing the raw password would have shown up in plain text in our CI logs every single time that plan ran.

It reinforced why relying on Terraform's built in sensitive handling rather than manually trying to track every derived value yourself is the safer approach.
