# What is the difference between terraform import and writing the resource block manually

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-terraform-import-and-writing-the-resource-block-manually

#### **Interviewer:**

What is the actual difference between terraform import and just writing a resource block manually?

#### **Himanshu:**

Writing a resource block manually and running apply creates a brand new resource from scratch.

Terraform import links an already existing resource to state without ever creating anything new. The resource already exists before import even happens.

#### **Interviewer:**

What would go wrong if you tried to just write a resource block for something that already exists rather than importing it?

#### **Himanshu:**

- Terraform would attempt to create a new resource
- Depending on the resource type this could fail due to a naming conflict
- Or worse it could succeed and create a duplicate resource

#### **Interviewer:**

Why is that duplicate resource outcome the more dangerous of those two possibilities?

#### **Himanshu:**

Because a naming conflict fails loudly and obviously while a duplicate might succeed silently without anyone noticing right away.

A duplicate resource means real cost and real confusion about which one is the one being used. Sometimes not discovered until much later.

#### **Interviewer:**

Does import still require you to write the resource block yourself even though the resource already exists?

#### **Himanshu:**

Yes you still need a resource block in your configuration for import to attach state to.

The difference is that import does not create anything new through that block. It only links the block to an existing real resource by its identifier.

#### **Interviewer:**

Have you seen someone accidentally create a duplicate resource by writing a resource block instead of using import?

#### **Himanshu:**

Yes a teammate wrote a resource block for what they believed was a new S3 bucket without realizing an identically named one already existed from earlier manual work.

The apply failed due to S3's global bucket naming uniqueness constraint which thankfully caught the mistake before it caused a duplicate.

For resource types without that kind of naming uniqueness constraint though that same mistake could have silently created a real duplicate instead of erroring out clearly.
