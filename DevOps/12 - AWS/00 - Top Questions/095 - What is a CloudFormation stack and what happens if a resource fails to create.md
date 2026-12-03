# What is a CloudFormation stack and what happens if a resource fails to create

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-cloudformation-stack-and-what-happens-if-a-resource-fails-to-create

#### **Interviewer:**

What is a CloudFormation stack and what happens if a resource fails to create?

#### **Himanshu:**

A CloudFormation stack is the deployed collection of resources defined by a single template managed together as one unit.

If a resource fails to create CloudFormation automatically rolls back the entire stack to its previous known good state by default.

#### **Interviewer:**

Why does this automatic rollback behavior matter so much for keeping infrastructure in a predictable known state?

#### **Himanshu:**

- Without rollback a failed deployment could leave the stack in a confusing partially created state
- Automatic rollback ensures the stack always ends up either fully deployed or back to its prior working state
- That predictability removes the need to manually clean up a half finished deployment

#### **Interviewer:**

How would you troubleshoot a resource that keeps failing during stack creation and triggering repeated rollbacks?

#### **Himanshu:**

Check the stack's event log which records the specific error for each resource that failed during creation.

That detailed event history usually points directly to the specific misconfiguration causing the repeated failure.

#### **Interviewer:**

Would you ever disable this automatic rollback behavior and why might that be useful during debugging?

#### **Himanshu:**

Yes disabling rollback during active debugging preserves the partially created state for direct inspection of what went wrong.

That preserved state can reveal details a rolled back stack's event log alone might not fully capture.

#### **Interviewer:**

Have you debugged a CloudFormation deployment failure by examining the stack's event log to find the root cause?

#### **Himanshu:**

Yes a stack repeatedly failed and the event log revealed a specific IAM permission missing for one of the resources being created.

Fixing that missing permission resolved the failure and the stack deployed successfully on the very next attempt.

That investigation reinforced why the event log should always be the first place to look during a failed deployment.
