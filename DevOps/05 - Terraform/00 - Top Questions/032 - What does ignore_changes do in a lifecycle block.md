# What does ignore_changes do in a lifecycle block

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-does-ignore-changes-do-in-a-lifecycle-block

#### **Interviewer:**

What does ignore_changes do in a lifecycle block?

#### **Himanshu:**

It tells Terraform to stop tracking drift on specific attributes. Even if those attributes change outside of Terraform Terraform will not try to correct them.

This is useful for attributes that are legitimately managed by something else after initial creation.

#### **Interviewer:**

Can you give a concrete example of an attribute that needs to be ignored this way?

#### **Himanshu:**

- A desired count on an autoscaling group that an external autoscaler actively adjusts
- Tags added automatically by another system after resource creation
- An attribute set once during creation but intentionally never meant to be reconciled again afterward

#### **Interviewer:**

Why would ignoring drift on an attribute like autoscaling group desired count matter for avoiding a real problem?

#### **Himanshu:**

Because without ignoring it Terraform would keep trying to force the count back to whatever value was last set in configuration.

That would directly fight against the autoscaler's own legitimate real time scaling decisions. Causing a confusing tug of war between two systems both trying to control the same value.

#### **Interviewer:**

Is there a real risk of using ignore_changes too broadly across a configuration?

#### **Himanshu:**

Yes ignoring too much means Terraform stops being a reliable source of truth for those specific attributes.

If you ignore something that should be managed by Terraform you lose the ability to detect real drift that you cared about catching.

#### **Interviewer:**

Have you used ignore_changes to resolve a real conflict between Terraform and another system managing the same resource?

#### **Himanshu:**

Yes an autoscaling group's desired count kept getting fought over between Terraform's static configuration and our actual autoscaler adjusting it in real time.

Adding ignore_changes on that specific attribute let the autoscaler do its job freely while Terraform still managed every other aspect of that resource normally.

It resolved a recurring source of confusing plan diffs that had been showing up on nearly every single run before we understood what was causing them.
