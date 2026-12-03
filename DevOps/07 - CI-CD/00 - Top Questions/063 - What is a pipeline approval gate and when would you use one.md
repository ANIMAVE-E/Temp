# What is a pipeline approval gate and when would you use one

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-pipeline-approval-gate-and-when-would-you-use-one

#### **Interviewer:**

What is a pipeline approval gate and when would you use one?

#### **Himanshu:**

A checkpoint in a pipeline that pauses progress until someone explicitly approves it continuing.

You would use one before a high stakes action like a production deployment where a deliberate human decision point adds real value.

#### **Interviewer:**

What are some concrete real world scenarios where an approval gate earns its place in a pipeline?

#### **Himanshu:**

- Before a deployment to production where the stakes justify a human checkpoint
- Before a destructive action like deleting infrastructure
- Before a release that needs to align with external business timing

#### **Interviewer:**

Why would a team want an approval gate rather than trusting their automated testing to catch everything on its own?

#### **Himanshu:**

Because some considerations like business timing or a final sanity check against context automated testing simply cannot evaluate on its own.

An approval gate adds human judgment for exactly the kind of decision that does not reduce cleanly to a pass or fail automated check.

#### **Interviewer:**

Would you recommend adding approval gates liberally throughout a pipeline or reserving them for justified moments?

#### **Himanshu:**

Reserving them for justified moments. Too many gates slow a pipeline down without adding proportional real value and can erode a team's overall deployment velocity.

Each gate should earn its place by addressing something automated testing truly cannot evaluate on its own.

#### **Interviewer:**

Have you placed a real approval gate at a specific point in a pipeline and what consideration justified it being there?

#### **Himanshu:**

Yes we placed an approval gate specifically before deployments to production for our most critical customer facing service.

That gate gave our on call engineer a final chance to confirm timing made sense and no other relevant context was being missed before that specific deployment proceeded.

For less critical internal services we did not add that same gate since the stakes there did not justify the added friction it would have introduced.
