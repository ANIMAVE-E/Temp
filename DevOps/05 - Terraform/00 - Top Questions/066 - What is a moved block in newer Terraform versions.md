# What is a moved block in newer Terraform versions

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-moved-block-in-newer-terraform-versions

#### **Interviewer:**

What is a moved block in newer Terraform versions?

#### **Himanshu:**

A configuration block declaring that a resource previously known by one address should now be tracked under a new address.

It expresses the same intent as terraform state mv but directly in version controlled configuration rather than as a separate manual command.

#### **Interviewer:**

What are the actual practical advantages of a moved block over running state mv manually?

#### **Himanshu:**

- It lives in version controlled configuration that everyone applying the code automatically benefits from
- It documents the history of the rename directly in the codebase itself
- It removes the risk of someone forgetting to run a separate manual command

#### **Interviewer:**

Does a moved block need to stay in the configuration forever once the rename has been applied everywhere?

#### **Himanshu:**

Not necessarily. Many teams remove it after confirming every environment has successfully applied the rename.

Keeping it around a bit longer than strictly necessary is generally harmless though. It just documents the historical rename for anyone reading the code later.

#### **Interviewer:**

Can a moved block handle module level renames as well as individual resource renames?

#### **Himanshu:**

Yes it can express a move at the module level too. Not just individual resources.

This is useful when refactoring a larger configuration's module structure without wanting every consumer to see a disruptive destroy and recreate.

#### **Interviewer:**

Have you used a moved block for a larger module level refactor rather than just a single resource rename?

#### **Himanshu:**

Yes during a significant module reorganization we used several moved blocks to map old module paths to their new locations.

Every environment applying that updated configuration picked up the refactor cleanly without a single unnecessary resource being destroyed or recreated.

It made what could have been a risky large scale refactor into something we could confidently roll out across every environment with predictable safe behavior.
