# What is the difference between a dynamic block and count for repeated nested blocks

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-a-dynamic-block-and-count-for-repeated-nested-blocks

#### **Interviewer:**

What is the actual difference between a dynamic block and count when you need repeated nested blocks?

#### **Himanshu:**

Count repeats an entire resource itself a variable number of times.

A dynamic block repeats a nested block within a single resource. Not the whole resource itself.

#### **Interviewer:**

Why can't you just use count directly on a nested block the same way you would on a resource?

#### **Himanshu:**

- Count is a meta argument that only applies at the resource or module level
- Nested blocks inside a resource do not support count directly
- A dynamic block exists specifically to fill this gap for nested block repetition

#### **Interviewer:**

Can you give a concrete example contrasting when you would reach for count versus a dynamic block?

#### **Himanshu:**

Count with a list of subnet configurations would create multiple separate subnet resources.

A dynamic block within a single security group resource would generate multiple ingress rule nested blocks within that one resource rather than creating multiple separate security groups.

#### **Interviewer:**

Why does that distinction between repeating whole resources versus repeating nested blocks within one resource matter practically?

#### **Himanshu:**

Because the underlying platform's API itself often expects certain configuration as nested blocks within a single resource object. Not as multiple separate top level resources.

Using the wrong mechanism for the wrong situation would not even be possible since count and dynamic blocks solve fundamentally different structural problems.

#### **Interviewer:**

Have you mixed up when to use count versus a dynamic block before understanding this distinction clearly?

#### **Himanshu:**

Yes early on I tried applying count directly to a nested ingress block inside a security group resource which simply is not supported syntax at all.

Understanding that nested blocks needed a dynamic block instead of count was a important distinction to internalize before writing anything with repeated nested configuration.

Once that distinction clicked it became obvious which mechanism to reach for based on whether I needed multiple resources or multiple nested blocks within one resource.
