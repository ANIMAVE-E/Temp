# What is the blast radius of a Terraform change and how do you minimize it

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-blast-radius-of-a-terraform-change-and-how-do-you-minimize-it

#### **Interviewer:**

What is the actual blast radius of a Terraform change and how would you minimize it?

#### **Himanshu:**

The scope of resources a given apply could affect if something went wrong.

Minimizing it means structuring configuration so a mistake in one area cannot easily cascade into affecting completely unrelated infrastructure.

#### **Interviewer:**

What are the actual concrete techniques for keeping blast radius small in a real configuration?

#### **Himanshu:**

- Splitting a large monolithic configuration into smaller independently applied pieces
- Using separate state per logical grouping rather than one giant shared state file
- Applying changes to lower stakes environments before ever touching production

#### **Interviewer:**

Why does splitting into separate state matter more than just organizing code into separate files within one shared state?

#### **Himanshu:**

Because a shared state file means every apply against it touches the full set of resources tracked there. Even if your specific change was narrowly scoped.

Separate state per logical grouping limits what a single apply operation can reach and potentially affect if something unexpected happens.

#### **Interviewer:**

Is there a real tradeoff to splitting into many smaller states rather than keeping fewer larger ones?

#### **Himanshu:**

Yes more state files mean more operational overhead managing dependencies and outputs between them.

Finding the right granularity is a balance between limiting blast radius and not creating excessive operational complexity managing too many separate pieces.

#### **Interviewer:**

Have you restructured a real configuration specifically to reduce its blast radius after an incident?

#### **Himanshu:**

Yes after an incident where a single mistaken apply against one large shared state accidentally affected several unrelated services we split that state into smaller logical groupings.

Each grouping now has its own independent state so a mistake in one area cannot reach unrelated infrastructure the way it could before.

That restructuring directly traced back to lessons learned from that specific incident rather than being a purely theoretical best practice we adopted preemptively.
