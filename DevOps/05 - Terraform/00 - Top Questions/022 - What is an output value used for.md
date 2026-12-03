# What is an output value used for

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-an-output-value-used-for

#### **Interviewer:**

What is an output value used for in Terraform?

#### **Himanshu:**

Exposing a specific value from a module or root configuration so it can be referenced elsewhere or displayed after apply.

Things like a resource's ID or a load balancer's DNS name are common examples of values worth exposing as outputs.

#### **Interviewer:**

What are the actual different ways an output value ends up being used once it is defined?

#### **Himanshu:**

- Displayed directly in the terminal after a successful apply for quick visibility
- Referenced by another module that calls this one
- Read by a separate Terraform configuration through remote state data sources
- Consumed by external tooling parsing Terraform's own output in JSON format

#### **Interviewer:**

Why would you mark an output as sensitive rather than leaving it as a plain output?

#### **Himanshu:**

Because a sensitive output gets its value redacted from the normal terminal output during plan and apply.

Something like a generated database password should never appear in plain text in a terminal log or CI pipeline output that others might see.

#### **Interviewer:**

Does marking an output as sensitive prevent it from being stored in the state file itself?

#### **Himanshu:**

No the actual value is still stored in state regardless of the sensitive flag. That flag only affects what gets displayed in the CLI output.

This is exactly why protecting the state file itself with proper access control matters just as much as marking outputs sensitive in the first place.

#### **Interviewer:**

Have you used outputs to wire together a real multi module or multi configuration setup?

#### **Himanshu:**

Yes a networking configuration exposed its VPC and subnet IDs as outputs that a completely separate application configuration then read through a remote state data source.

That let two separate teams manage their own Terraform configurations independently while still staying properly connected through those explicit output values.

It kept ownership boundaries clean without either team needing direct access to the other's actual configuration code.
