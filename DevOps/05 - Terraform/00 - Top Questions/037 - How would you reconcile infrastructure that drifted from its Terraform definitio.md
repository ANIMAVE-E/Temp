# How would you reconcile infrastructure that drifted from its Terraform definition

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-reconcile-infrastructure-that-drifted-from-its-terraform-definition

#### **Interviewer:**

How would you reconcile infrastructure that has drifted from its Terraform definition?

#### **Himanshu:**

Start by understanding exactly what drifted and why before deciding whether to accept it or revert it.

If the drift was intentional update the configuration to match reality. If it was accidental let Terraform correct it back to the defined state.

#### **Interviewer:**

Why does that first step of understanding why the drift happened matter so much before taking action?

#### **Himanshu:**

Because blindly applying to correct drift without understanding it could undo a important emergency change nobody had documented yet.

Understanding the reason behind the drift is what determines the correct next step. Not just running apply reflexively.

#### **Interviewer:**

What would the actual process look like for updating configuration to match an intentional drifted change?

#### **Himanshu:**

- Identify exactly which attribute changed and to what value
- Update the Terraform configuration to reflect that new intended value
- Run plan to confirm it now shows no diff against the current real state

#### **Interviewer:**

What would you do differently if the drift was clearly accidental and needed to be reverted?

#### **Himanshu:**

Simply running apply would revert it back to the configured state since Terraform would propose exactly that correction.

The main care needed there is confirming the plan output matches what you expect before applying. Not assuming it is correct without reviewing it.

#### **Interviewer:**

Have you reconciled a real drift situation and how did you decide which direction to go?

#### **Himanshu:**

Yes we found a load balancer's health check interval had been manually changed through the console during an incident and never reverted.

After confirming with the team that the change had been intentional and was working well we updated our configuration to match it rather than reverting it back to the old value.

That reconciliation kept our configuration honest about what was running rather than leaving a permanent mismatch that would keep confusing every future plan.
