# What does terraform state list show you

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-does-terraform-state-list-show-you

#### **Interviewer:**

What does terraform state list show you?

#### **Himanshu:**

Every resource address currently tracked in state.

It gives you a quick complete inventory of exactly what Terraform believes it is managing at that moment.

#### **Interviewer:**

Why would you reach for this command rather than just reading through the raw state file directly?

#### **Himanshu:**

- It gives a clean readable list of addresses without needing to parse raw JSON
- It can be filtered to show only resources matching a specific pattern
- It is the fastest way to answer whether a specific resource is being tracked

#### **Interviewer:**

What would you do if a resource you expected to see was missing from that list?

#### **Himanshu:**

That would suggest it either was never created through Terraform or was somehow removed from state without being destroyed.

Checking whether it still exists in the real platform separately from state would be the next step to understand exactly what happened.

#### **Interviewer:**

Is there a real risk of relying too heavily on this command for large configurations with hundreds of resources?

#### **Himanshu:**

Not really a risk exactly. Just that scanning a very long output by eye becomes impractical and you would want to filter it with a pattern instead.

For large state files scripting against the JSON output through terraform show is often more practical than eyeballing a long plain text list.

#### **Interviewer:**

Have you used terraform state list to investigate a real discrepancy between expected and actual managed resources?

#### **Himanshu:**

Yes we suspected a resource had been accidentally removed from state during a previous manual state manipulation and used state list filtered against that resource's pattern to confirm it was missing.

That confirmation let us move directly to re importing it rather than wasting time investigating other possible causes first.

It is honestly one of the first commands I reach for whenever something about a configuration's actual tracked state seems uncertain.
