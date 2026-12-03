# How would you handle Terraform managing resources that were originally created manually

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-handle-terraform-managing-resources-that-were-originally-created-manually

#### **Interviewer:**

How would you handle bringing resources that were originally created manually under Terraform's management?

#### **Himanshu:**

Writing matching resource blocks and using terraform import to link them to the actual existing real resources.

Running plan immediately afterward to confirm zero unexpected diff is the key verification step that the import was done correctly.

#### **Interviewer:**

What would be your process for tackling this across a large number of manually created resources rather than just one or two?

#### **Himanshu:**

- Prioritizing critical resources first rather than trying to import everything at once
- Working through them systematically in manageable batches
- Verifying each batch with plan before moving on to the next

#### **Interviewer:**

Why would prioritizing critical resources first make sense over just working through the full list in whatever order it happens to be in?

#### **Himanshu:**

Because bringing your most important infrastructure under proper management and version control sooner delivers real value earlier.

Less critical resources can wait without the same urgency while you work through the full list methodically over time.

#### **Interviewer:**

What would you do if a manually created resource's real configuration did not quite match what you initially wrote in your resource block?

#### **Himanshu:**

Adjusting your resource block to match the actual real configuration rather than the other way around.

The goal of import is capturing what already exists accurately. Not forcing the existing resource to immediately match some new idealized configuration you had in mind.

#### **Interviewer:**

Have you undertaken a real project bringing a significant number of manually created resources under Terraform's management?

#### **Himanshu:**

Yes we inherited an environment with dozens of manually created resources built up over years with no consistent record of their actual configuration.

We worked through them systematically starting with critical production databases and networking. Confirming a clean plan after each import before moving on to the next resource.

It took several weeks of careful methodical work but by the end every single resource in that environment was finally properly tracked and reproducible through version controlled configuration rather than existing only as tribal knowledge.
