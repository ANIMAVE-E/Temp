# What is the difference between an automated gate and a manual approval gate

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-an-automated-gate-and-a-manual-approval-gate

#### **Interviewer:**

What is the actual difference between an automated gate and a manual approval gate?

#### **Himanshu:**

An automated gate evaluates a objective condition like test coverage or a passing test suite without needing a human involved.

A manual approval gate requires an actual person to review and explicitly approve before the pipeline can continue.

#### **Interviewer:**

Why would a team choose one type over the other for a specific checkpoint in their pipeline?

#### **Himanshu:**

- Automated gates fit objective measurable conditions well
- Manual gates fit decisions requiring human judgment or broader context
- Using an automated gate for something requiring judgment would be inappropriate and vice versa

#### **Interviewer:**

What would go wrong if you tried to use an automated gate for a decision that required human judgment?

#### **Himanshu:**

The gate would either fail to catch what mattered or block on something that was never a real problem. Since it has no way to evaluate subjective context.

Recognizing which category a specific decision falls into is exactly what determines which type of gate belongs at that point in your pipeline.

#### **Interviewer:**

Does a pipeline ever combine both types of gates together in the same overall flow?

#### **Himanshu:**

Yes common. Automated gates handling objective checks like test coverage earlier. A manual gate reserved specifically for the final judgment based production decision.

That combination lets automation handle everything it can while reserving human judgment specifically for what requires it.

#### **Interviewer:**

Have you structured a real pipeline combining both gate types and what did each one specifically evaluate?

#### **Himanshu:**

Yes our pipeline used automated gates for test coverage and security scan results earlier on. Reserving a manual approval gate specifically for the final production deployment decision.

That structure meant automation caught every objective issue early while a human still made the final judgment based call about actual production timing and readiness.

It struck a good balance between letting automation handle what it does well and preserving human judgment exactly where it mattered most.
