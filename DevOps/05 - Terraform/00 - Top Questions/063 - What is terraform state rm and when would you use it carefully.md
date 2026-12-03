# What is terraform state rm and when would you use it carefully

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-terraform-state-rm-and-when-would-you-use-it-carefully

#### **Interviewer:**

What is terraform state rm and when would you need to use it carefully?

#### **Himanshu:**

It removes a resource from state without destroying the real underlying resource itself.

You would use it when you want Terraform to stop managing something while leaving the real resource completely untouched.

#### **Interviewer:**

What are some legitimate reasons to remove a resource from state this way?

#### **Himanshu:**

- Handing ownership of a resource off to a different team's separate Terraform configuration
- Deliberately taking a resource out of Terraform management permanently
- Cleaning up a state entry that got corrupted or duplicated by mistake

#### **Interviewer:**

Why does this command require careful handling rather than being something you run casually?

#### **Himanshu:**

Because once removed from state Terraform has no memory of that resource at all. Running apply afterward could try to recreate it as if it never existed.

If you intend for the resource to keep existing outside Terraform's management you need to make sure nothing in your configuration still tries to define it.

#### **Interviewer:**

What would you do immediately after running state rm to avoid that accidental recreation risk?

#### **Himanshu:**

Also remove the corresponding resource block from your configuration itself if you no longer want Terraform managing it.

Running a plan right after confirms Terraform no longer proposes creating that resource. Which is the real verification that the removal was clean.

#### **Interviewer:**

Have you used state rm for a real legitimate handoff or cleanup scenario?

#### **Himanshu:**

Yes we handed off ownership of a shared VPC resource to a dedicated platform team's own separate Terraform configuration.

We used state rm to remove it from our configuration's state while they simultaneously imported it into their own. So the actual VPC itself was never touched or recreated during that whole transition.

Coordinating that handoff carefully between both teams was important since running either side's operation out of sequence could have caused real confusion or a duplicate management conflict.
