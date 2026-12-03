# What is the difference between a state machine and a simple Lambda function chain

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-a-state-machine-and-a-simple-lambda-function-chain

#### **Interviewer:**

What is the difference between a state machine and a simple Lambda function chain?

#### **Himanshu:**

A state machine explicitly defines states transitions and error handling as configuration rather than as custom code.

A manual chain relies on each function invoking the next itself often with ad hoc error handling scattered across each step.

#### **Interviewer:**

Why does moving orchestration logic into explicit configuration provide meaningful value over embedding it in custom code?

#### **Himanshu:**

- Explicit configuration is easier to review and reason about than logic buried inside individual function code
- Changes to the workflow sequence become configuration updates rather than requiring code changes across multiple functions
- That separation keeps each function focused purely on its own task rather than also managing orchestration

#### **Interviewer:**

What would debugging look like differently between these two approaches when a step in the workflow fails?

#### **Himanshu:**

A state machine shows exactly which step failed and why directly in its execution history without digging through logs.

A manual chain often requires tracing through logs across multiple functions to reconstruct what happened during the failure.

#### **Interviewer:**

Would every multi step workflow benefit from becoming a formal state machine rather than staying a simple chain?

#### **Himanshu:**

Not every one a very simple two step chain might not justify the added structure that a formal state machine introduces.

The benefit grows clearer as the number of steps and the complexity of error handling needs increase.

#### **Interviewer:**

Have you compared debugging a failure in a manual Lambda chain versus a Step Functions state machine for the same kind of workflow?

#### **Himanshu:**

Yes a manual chain failure required piecing together logs from three separate functions to understand what had gone wrong.

The equivalent state machine's execution history showed the exact failed step immediately without any log reconstruction needed at all.

That difference in debugging speed alone made a strong case for preferring Step Functions on any workflow with real complexity.
