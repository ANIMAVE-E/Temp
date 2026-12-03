# What does create_before_destroy do in a lifecycle block

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-does-create-before-destroy-do-in-a-lifecycle-block

#### **Interviewer:**

What does create_before_destroy do in a lifecycle block?

#### **Himanshu:**

It reverses Terraform's default replacement order. Creating the new resource before destroying the old one instead of the other way around.

This avoids a gap where neither the old nor the new resource exists during a replacement.

#### **Interviewer:**

Why does Terraform's default behavior destroy the old resource first rather than creating the new one first?

#### **Himanshu:**

Because many resources have unique constraints like a name that would conflict if both the old and new versions tried to exist simultaneously.

Create_before_destroy only works cleanly for resources that can tolerate two instances briefly coexisting. Not every resource type is compatible with it.

#### **Interviewer:**

What would go wrong if you enabled create_before_destroy on a resource with a hard uniqueness constraint on its name?

#### **Himanshu:**

- The new resource creation would fail immediately due to a naming conflict with the still existing old one
- You would typically need a name that incorporates some uniqueness like a random suffix to make this work
- Without that adjustment the whole replacement would simply error out

#### **Interviewer:**

Can you give a concrete real world example where create_before_destroy matters for avoiding downtime?

#### **Himanshu:**

A launch template referenced by an autoscaling group is a good example. Destroying it before the replacement exists briefly leaves the autoscaling group with nothing valid to reference.

With create_before_destroy the new template exists and is ready before the old one is ever removed. So the autoscaling group always has a valid template to reference throughout the entire process.

#### **Interviewer:**

Have you had to adjust a resource's naming specifically to make create_before_destroy work correctly?

#### **Himanshu:**

Yes a security group's name needed a random suffix appended since the original static name would have collided with the still existing old security group during replacement.

Once we added that uniqueness create_before_destroy worked cleanly and eliminated the brief connectivity gap that had previously happened during every security group replacement.

It was a small change but it required understanding exactly why the default destroy first ordering had been causing that gap in the first place.
