# What is a lifecycle block used for

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-lifecycle-block-used-for

#### **Interviewer:**

What is a lifecycle block used for in Terraform?

#### **Himanshu:**

Overriding Terraform's default behavior for how a specific resource is created updated or destroyed.

It gives you fine grained control over things like replacement order and which changes should be ignored.

#### **Interviewer:**

What are the actual common settings you would find inside a lifecycle block?

#### **Himanshu:**

- Create_before_destroy to control the order of replacement operations
- Prevent_destroy to block accidental destruction of a critical resource
- Ignore_changes to tell Terraform to stop tracking specific attribute changes

#### **Interviewer:**

Why would a team need to override Terraform's default create update or destroy behavior in the first place?

#### **Himanshu:**

Because the default behavior does not always match what is safe or correct for every specific resource and situation.

A database that absolutely cannot tolerate any downtime during replacement needs different handling than a stateless compute instance that can be freely destroyed and recreated.

#### **Interviewer:**

Does a lifecycle block apply at the resource level or can it be set globally across a whole configuration?

#### **Himanshu:**

It applies per resource. Each resource block defines its own lifecycle settings independently.

This granularity matters since different resources need different lifecycle handling even within the exact same configuration.

#### **Interviewer:**

Have you used a lifecycle block to solve a real operational problem?

#### **Himanshu:**

Yes we added create_before_destroy to a launch template resource that was being replaced during routine updates.

Without it the old launch template was destroyed before the new one existed which briefly broke an autoscaling group that referenced it during that gap.

Adding that lifecycle setting ensured the new template existed before the old one was ever removed which eliminated that entire gap completely.
