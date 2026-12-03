# What is a dynamic block in Terraform and when would you use one

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-dynamic-block-in-terraform-and-when-would-you-use-one

#### **Interviewer:**

What is a dynamic block in Terraform and when would you use one?

#### **Himanshu:**

A construct that generates repeated nested blocks within a resource based on a collection of values.

You would use it when a resource's schema requires a nested block repeated a variable number of times based on input rather than a fixed known count.

#### **Interviewer:**

Can you give a concrete example of a resource attribute that needs this kind of dynamic generation?

#### **Himanshu:**

- Security group rules where the number of rules varies depending on input
- Ingress or egress rules on a firewall resource
- Any nested block whose count is only known from a variable rather than fixed in advance

#### **Interviewer:**

Why can't you just write out a fixed number of these nested blocks directly in the resource instead of using a dynamic block?

#### **Himanshu:**

Because the actual number needed varies depending on what the caller passes in. A fixed set of hardcoded blocks could not flexibly handle every possible input.

A dynamic block iterates over whatever collection you provide and generates exactly the right number of nested blocks to match it.

#### **Interviewer:**

Is there ever a real downside to using dynamic blocks compared to writing nested blocks out explicitly?

#### **Himanshu:**

Yes they can reduce readability for someone unfamiliar with the pattern since the actual final structure is not immediately visible just from reading the code.

For a fixed and small number of nested blocks writing them explicitly is often clearer than reaching for a dynamic block purely out of habit.

#### **Interviewer:**

Have you used a dynamic block to solve a real variable configuration need?

#### **Himanshu:**

Yes we used one to generate ingress rules on a security group where the actual number and content of rules varied per environment.

Without the dynamic block we would have needed a separate resource block or a lot of duplicated code for every possible number of rules across different environments.

It made that specific piece of configuration flexible enough to support every environment's differing needs from one single well structured resource block.
