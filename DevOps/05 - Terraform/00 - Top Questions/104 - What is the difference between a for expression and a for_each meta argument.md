# What is the difference between a for expression and a for_each meta argument

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-a-for-expression-and-a-for-each-meta-argument

#### **Interviewer:**

What is the actual difference between a for expression and a for_each meta argument?

#### **Himanshu:**

A for expression is a general purpose value transformation usable anywhere an expression is valid.

For_each is specifically a resource or module level construct that creates multiple instances based on a collection.

#### **Interviewer:**

Where can a for expression be used within a Terraform configuration?

#### **Himanshu:**

- Inside a local value to compute a derived collection
- Inside a variable's default value
- Inside any expression context including directly within a resource argument

#### **Interviewer:**

Where is for_each specifically restricted to being used compared to the more flexible for expression?

#### **Himanshu:**

It is only valid as a meta argument directly on a resource data source or module block.

You cannot use for_each inside an arbitrary expression the way you can with a for expression. It has a much narrower and more specific role.

#### **Interviewer:**

Why does Terraform separate these into two distinct constructs rather than having one unified iteration mechanism?

#### **Himanshu:**

Because they solve different problems. One transforms values. The other creates infrastructure instances.

Keeping them conceptually separate makes it clearer when you are just computing a value versus when you are causing real resources to be created.

#### **Interviewer:**

Have you confused these two constructs before understanding this distinction clearly?

#### **Himanshu:**

Yes early on I tried using for_each syntax inside a local value expecting it to behave like a for expression which simply is not valid syntax at all.

Understanding that for_each only belongs on resource data source and module blocks while for expressions belong everywhere else was a important distinction to internalize early.

Once that clicked choosing the right one for a given situation became straightforward rather than something I had to second guess every time.
