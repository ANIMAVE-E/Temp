# What is a data source's refresh behavior and how does it affect plan output

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-data-sources-refresh-behavior-and-how-does-it-affect-plan-output

#### **Interviewer:**

What is a data source's refresh behavior and how does it affect plan output?

#### **Himanshu:**

A data source queries its underlying real data fresh during every plan and apply rather than relying on a cached value.

If that external data changed between runs plan output can reflect a difference. Even if your own configuration itself never changed at all.

#### **Interviewer:**

Can you give a concrete example of a real world situation where this refresh behavior would cause a plan to show an unexpected change?

#### **Himanshu:**

- A data source pulling the latest AMI ID could return a different value if a new image was published since the last run
- That new AMI value flowing into a resource could trigger an unexpected update or replacement
- Nothing in your own configuration changed but the external data it depends on did

#### **Interviewer:**

Why does this behavior matter enough to think carefully about when designing a configuration?

#### **Himanshu:**

Because it means a plan running today could differ from one run yesterday even with zero code changes in between.

Understanding this is important for correctly interpreting an unexpected plan diff rather than assuming your own configuration must have somehow changed when it did not.

#### **Interviewer:**

Would you want to pin a data source's result rather than always taking the freshest value in every situation?

#### **Himanshu:**

Sometimes yes. For something where stability matters more than always having the absolute latest value pinning to a specific known value rather than a dynamic data source might be preferable.

It is a real tradeoff between staying current automatically and having predictable stable behavior across repeated runs.

#### **Interviewer:**

Have you been surprised by a plan diff caused by this kind of data source refresh behavior?

#### **Himanshu:**

Yes a plan unexpectedly showed a resource update purely because an AMI data source returned a newer image than the previous run had.

Nothing in our own configuration had changed at all. Understanding that the data source itself was the actual source of that diff avoided a confusing investigation into our own code that would never have found anything wrong there.

For that specific resource we later decided to pin a known good AMI version explicitly rather than always taking whatever the latest happened to be at plan time.
