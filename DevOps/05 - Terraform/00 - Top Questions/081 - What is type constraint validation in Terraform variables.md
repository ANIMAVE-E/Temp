# What is type constraint validation in Terraform variables

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-type-constraint-validation-in-terraform-variables

#### **Interviewer:**

What is type constraint validation in Terraform variables?

#### **Himanshu:**

Declaring a variable's expected type so Terraform can catch a mismatched value before ever attempting to use it.

If a caller passes the wrong type Terraform errors out clearly during validation rather than letting a subtle bug slip through into apply.

#### **Interviewer:**

What are the actual basic types you can declare a variable's constraint against?

#### **Himanshu:**

- String number and bool for simple scalar values
- List set and map for collections of a consistent type
- Object for a fixed structure with differently typed named attributes

#### **Interviewer:**

What would happen if you left a variable completely untyped with no constraint declared at all?

#### **Himanshu:**

Terraform would accept essentially any value without validating it against an expected shape.

That flexibility can hide real mistakes until much later. Possibly not even until apply fails against the real provider API.

#### **Interviewer:**

Why does catching a type mismatch early during plan matter more than catching it later during apply?

#### **Himanshu:**

Because catching it early is cheap and safe. Nothing has changed against real infrastructure yet.

A type error surfacing only during apply could mean a partially completed operation. Messier and riskier to clean up than a clean early validation failure.

#### **Interviewer:**

Have you caught a real mistake early because of proper type constraints on a variable?

#### **Himanshu:**

Yes a variable expecting a number accidentally received a string value from a misconfigured tfvars file during a refactor.

Terraform caught that mismatch immediately during validation rather than letting it silently propagate into a confusing failure much later during the actual apply.

That early clear error message saved real debugging time compared to what would have been a much more confusing failure surfacing deep into the apply process instead.
