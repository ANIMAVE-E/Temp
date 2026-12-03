# How do you pass variables into a module

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-do-you-pass-variables-into-a-module

#### **Interviewer:**

How do you pass variables into a Terraform module?

#### **Himanshu:**

Through arguments in the module block matching the input variable names declared inside that module.

Each argument you set in the calling module block corresponds directly to a variable definition inside the module itself.

#### **Interviewer:**

What happens if you call a module without providing a value for one of its declared variables?

#### **Himanshu:**

- If the variable has a default value that default is used automatically
- If it has no default Terraform will error and refuse to proceed
- This makes required inputs enforced rather than silently ignored

#### **Interviewer:**

Can you pass the output of one module as an input into another module?

#### **Himanshu:**

Yes this is one of the most common patterns for wiring modules together.

A network module's output like a subnet ID can be passed directly as an input variable to a compute module that needs to launch instances into that subnet.

#### **Interviewer:**

Why does Terraform require variables to be explicitly declared inside a module rather than just accepting anything passed to it?

#### **Himanshu:**

Because explicit declaration lets Terraform validate types and catch mistakes before ever attempting to apply anything.

It also serves as useful documentation. Anyone reading the module's variables file immediately understands exactly what inputs it expects without needing to read through every resource block.

#### **Interviewer:**

Have you run into a real problem caused by a missing or mismatched module input?

#### **Himanshu:**

Yes a module update added a new required variable without a default and every existing caller of that module suddenly failed validation.

It was a useful reminder that adding a required variable to a shared module is a breaking change for every consumer. Not something to do carelessly without communicating it first.

After that we adopted a practice of always giving new module variables a sensible default whenever reasonably possible specifically to avoid that kind of breaking surprise.
