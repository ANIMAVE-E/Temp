# Step Functions

*AWS › Messaging & Event-Driven Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-step-functions

Samar was a backend engineer at a digital lending startup in Gurugram that gave small personal loans through a mobile app. Disbursing a loan took five steps: verify KYC documents, fetch a credit score from a bureau, create the loan account, send money through the bank payout API, and notify the customer. Each step was a Lambda function that called the next one directly, with a cron job every 15 minutes that tried to restart anything that looked stuck.

One Tuesday the credit bureau API went down for 40 minutes. Lambdas timed out at different points, the cron job retried some of them twice, and by evening 620 applications were in strange half states. Some had accounts but no money sent. Eleven customers had been paid twice. The operations team spent two full days in spreadsheets matching bank UTR numbers against the database, and getting ₹9.4 lakh of duplicate payouts back took weeks. In the review, the head of engineering said the problem was not the bureau. The problem was that nobody could see where each loan was. Samar was asked to rebuild the flow on AWS Step Functions.

![Map of this topic. A black header node says Step Functions and points to a dashed group of six parts. State machines, workflows as JSON states. Retry, Catch and redrive, failures handled by design. Standard vs Express, long and exact or fast. Waiting for humans, Samar's loan flow fix. Service integrations, call AWS without glue code. And interview questions, what they really ask, in grey.](../images/aws-step-functions/1796034162073-244341270.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Step Functions Is

> 💡 **In one line**
> 
> AWS Step Functions is a managed workflow service: you describe your process as a state machine in JSON, and AWS runs each step, passes data between steps, retries failures, waits as long as needed and records exactly where every execution is.

The definition is written in the **Amazon States Language** (ASL). Each step is a **state**, and one run of the workflow with a given input is an **execution**. Step Functions keeps the state of every execution for you, so a function no longer needs to know what comes next. You can open the console, pick an execution and see a graph with each step coloured by result, along with its input and output.

| State type | What it does | Example in a loan flow |
|---|---|---|
| Task | Does work: calls Lambda or an AWS service API | Fetch the credit score |
| Choice | Branches on data in the state | Score of 700 or more goes straight to approval |
| Parallel | Runs fixed branches at the same time | Fraud check and bank account check together |
| Map | Runs the same steps for each item in a list | Process every EMI in a repayment schedule |
| Wait | Pauses for a time or until a timestamp | Wait 24 hours before a reminder |
| Pass | Shapes data without doing work | Add a default field |
| Succeed and Fail | End the execution with a clear result | Rejected loan or payout failed |

---

## 2. Standard and Express Workflows

You pick a workflow type when you create the state machine, and it cannot be changed later.

|  | Standard | Express |
|---|---|---|
| Longest execution | Up to 1 year | Up to 5 minutes |
| Step semantics | Exactly once per step, unless you add Retry | At least once (async) or at most once (sync) |
| Pricing | Per state transition | Per request plus duration and memory |
| Execution history | Kept by the service for 90 days and shown in the console | Sent to CloudWatch Logs if you enable logging |
| Callbacks and .sync jobs | Supported | Not supported |
| Good for | Payments, orders, approvals, long jobs | High volume event processing, IoT, streaming |

A loan touches real money, can wait a day for a human and must never run a payout step twice by accident, so Samar chose **Standard**. The free tier covers 4,000 state transitions a month, which is plenty for learning.

---

## 3. Service Integrations: Less Glue Code

A Task state can call far more than Lambda. **Optimized integrations** exist for common services like DynamoDB, SQS, SNS, ECS, Glue and Bedrock, and **AWS SDK integrations** let a state call almost any AWS API directly with a resource like `arn:aws:states:::aws-sdk:s3:getObject`. Writing a row to DynamoDB no longer needs a Lambda function at all.

Each integration supports one or more patterns, chosen by the suffix on the resource ARN:

- **Request Response:** the default. Call the API and move on as soon as it answers.
- **Run a Job (.sync):** start something like an ECS task or Glue job and wait until it finishes.
- **Wait for Callback (.waitForTaskToken):** send a task token somewhere and pause until someone returns it with SendTaskSuccess or SendTaskFailure.

> **Note**
> 
> ASL has two ways to select and shape data. JSONPath, with fields like ResultPath and Parameters, is the default and what the examples here use. JSONata, turned on with "QueryLanguage": "JSONata", uses Arguments and Output with richer expressions. Both are supported; pick one per state machine and stay consistent.

---

## 4. Samar's Loan Workflow

![Loan workflow from top to bottom. VerifyKyc, a Lambda that checks documents. FetchCreditScore, highlighted in yellow, retried up to 6 times. CheckScore, a yellow Choice state, with three branches side by side: 700 or more goes to CreateLoanAccount, a DynamoDB putItem. 650 to 699 goes to ManualReview, which waits for a human and then also leads to CreateLoanAccount. Below 650 goes to LoanRejected, a grey Succeed state. CreateLoanAccount leads to Disburse, the bank payout Lambda, which leads to NotifyCustomer, an SNS publish with the UTR, shown in black.](../images/aws-step-functions/1796034163226-966722380.png)

*Every loan follows the same visible path, and every branch is in the definition.*

Here are the key parts of `loan.asl.json`. The full file also has a Catch on Disburse that marks the loan PAYOUT_FAILED and ends in a Fail state.

```json
"FetchCreditScore": {
  "Type": "Task",
  "Resource": "arn:aws:states:::lambda:invoke",
  "Parameters": {
    "FunctionName": "arn:aws:lambda:ap-south-1:123456789012:function:fetch-credit-score",
    "Payload.$": "$"
  },
  "ResultSelector": {"score.$": "$.Payload.score"},
  "ResultPath": "$.credit",
  "TimeoutSeconds": 30,
  "Retry": [
    {
      "ErrorEquals": ["BureauTimeout", "States.Timeout"],
      "IntervalSeconds": 5,
      "BackoffRate": 2,
      "MaxAttempts": 6,
      "MaxDelaySeconds": 120,
      "JitterStrategy": "FULL"
    }
  ],
  "Next": "CheckScore"
},
"CheckScore": {
  "Type": "Choice",
  "Choices": [
    {"Variable": "$.credit.score", "NumericGreaterThanEquals": 700, "Next": "CreateLoanAccount"},
    {"Variable": "$.credit.score", "NumericGreaterThanEquals": 650, "Next": "ManualReview"}
  ],
  "Default": "LoanRejected"
},
"CreateLoanAccount": {
  "Type": "Task",
  "Resource": "arn:aws:states:::dynamodb:putItem",
  "Parameters": {
    "TableName": "loans",
    "Item": {
      "loanId": {"S.$": "$.loanId"},
      "amount": {"N.$": "States.Format('{}', $.amount)"},
      "status": {"S": "APPROVED"}
    },
    "ConditionExpression": "attribute_not_exists(loanId)"
  },
  "ResultPath": null,
  "Next": "Disburse"
}
```

*An excerpt of the States object. ResultPath puts each result under its own key so the original input is kept.*

- **Retry:** on a bureau timeout, wait 5 seconds, then 10, 20 and so on up to 120, with jitter so thousands of executions do not retry at the same moment.
- **TimeoutSeconds:** a stuck call fails after 30 seconds as States.Timeout instead of hanging.
- **Choice:** branches are checked in order, so 720 matches the first rule and never reaches the second.
- **ConditionExpression:** the DynamoDB write fails if the loan already exists, so a repeated step can never create a second account.

---

## 5. Waiting for a Human with a Task Token

Borderline scores between 650 and 699 go to a credit officer. The workflow must pause, sometimes for hours, without paying for a running server.

![Callback flow in two rows. Top row from left to right: the ManualReview task sends the case and a task token. The SQS queue loan-review, which the review app reads. The reviewer decides, approve or reject. Second row: SendTaskSuccess, in yellow, is called with the token. Then the execution resumes at CreateLoanAccount, shown in black.](../images/aws-step-functions/1796034165443-543164046.png)

*The execution sleeps at no cost until the token comes back.*

```json
"ManualReview": {
  "Type": "Task",
  "Resource": "arn:aws:states:::sqs:sendMessage.waitForTaskToken",
  "Parameters": {
    "QueueUrl": "https://sqs.ap-south-1.amazonaws.com/123456789012/loan-review",
    "MessageBody": {
      "loanId.$": "$.loanId",
      "score.$": "$.credit.score",
      "taskToken.$": "$$.Task.Token"
    }
  },
  "ResultPath": "$.review",
  "TimeoutSeconds": 86400,
  "Catch": [
    {"ErrorEquals": ["ReviewRejected", "States.Timeout"], "ResultPath": "$.error", "Next": "LoanRejected"}
  ],
  "Next": "CreateLoanAccount"
}
```

*$$.Task.Token reads the token from the context object. If nobody answers within 24 hours, the loan is rejected.*

---

## 6. Hands On With the AWS CLI

The commands below use AWS CLI v2 in the Mumbai region. The outputs are from a test account; ARNs and times will differ.

```bash
export AWS_REGION=ap-south-1
SM=arn:aws:states:ap-south-1:123456789012:stateMachine:loan-disbursal

aws stepfunctions create-state-machine \
  --name loan-disbursal \
  --type STANDARD \
  --definition file://loan.asl.json \
  --role-arn arn:aws:iam::123456789012:role/sfn-loan-disbursal

aws stepfunctions start-execution \
  --state-machine-arn "$SM" \
  --name LN-20931 \
  --input '{"loanId":"LN-20931","amount":150000}'
```

*The role must allow every Lambda, DynamoDB, SQS and SNS call in the definition. Using the loan ID as the execution name blocks accidental duplicate runs.*

```plaintext
{
    "stateMachineArn": "arn:aws:states:ap-south-1:123456789012:stateMachine:loan-disbursal",
    "creationDate": "2026-11-12T10:42:08.117000+05:30"
}
{
    "executionArn": "arn:aws:states:ap-south-1:123456789012:execution:loan-disbursal:LN-20931",
    "startDate": "2026-11-12T10:44:31.502000+05:30"
}
```

Execution names must be unique within a Standard state machine for 90 days. Starting LN-20931 again with the same input while it is still running returns the existing execution; once it has finished, or with a different input, the call fails with ExecutionAlreadyExists.

#### Check, find failures, resume

```bash
aws stepfunctions describe-execution \
  --execution-arn arn:aws:states:ap-south-1:123456789012:execution:loan-disbursal:LN-20931 \
  --query '{status: status, started: startDate, stopped: stopDate}'

aws stepfunctions list-executions \
  --state-machine-arn "$SM" \
  --status-filter FAILED \
  --query 'executions[].name'
```

*describe-execution shows one run. list-executions with FAILED finds everything that needs attention.*

```plaintext
{
    "status": "SUCCEEDED",
    "started": "2026-11-12T10:44:31.502000+05:30",
    "stopped": "2026-11-12T10:44:36.918000+05:30"
}
[
    "LN-20944",
    "LN-20951"
]
```

```bash
SM=arn:aws:states:ap-south-1:123456789012:stateMachine:loan-disbursal

for arn in $(aws stepfunctions list-executions \
  --state-machine-arn "$SM" \
  --status-filter FAILED \
  --query 'executions[].executionArn' --output text); do
  aws stepfunctions redrive-execution --execution-arn "$arn"
done
```

*redrive-all.sh: redrive restarts each failed Standard execution from the state that failed, keeping all the steps that already succeeded.*

The review app answers a waiting task with `aws stepfunctions send-task-success --task-token "$TOKEN" --task-output '{"approvedBy":"ops-reviewer-07"}'`, or with `send-task-failure` and the error ReviewRejected.

#### The state machine in Terraform

```hcl
variable "sfn_role_arn" {
  type = string
}

resource "aws_cloudwatch_log_group" "loan" {
  name              = "/aws/vendedlogs/states/loan-disbursal"
  retention_in_days = 30
}

resource "aws_sfn_state_machine" "loan_disbursal" {
  name       = "loan-disbursal"
  type       = "STANDARD"
  role_arn   = var.sfn_role_arn
  definition = file("${path.module}/loan.asl.json")

  logging_configuration {
    log_destination        = "${aws_cloudwatch_log_group.loan.arn}:*"
    include_execution_data = false
    level                  = "ERROR"
  }
}
```

*Execution data stays out of the logs because loan inputs contain personal details.*

---

## 7. Samar's Bureau Outage, Replayed Properly

Three months after the rebuild, the credit bureau went down again, this time for 55 minutes.

1. **Retries absorb the short blips:** the first few minutes of timeouts were retried with backoff and jitter, and most of those loans went through.
2. **Failures stop at one clear step:** 212 executions used up their retries and failed exactly at FetchCreditScore. No account was created and no money moved for any of them.
3. **The alarm is specific:** a CloudWatch alarm on the ExecutionsFailed metric told on call which state machine and which step.
4. **Nothing is guessed:** list-executions with FAILED gave the exact 212 loan IDs.
5. **Redrive after recovery:** once the bureau was back, the redrive loop resumed all 212 from FetchCreditScore.
6. **Duplicates are impossible:** the DynamoDB condition and unique execution names meant a loan could not be created or paid twice.

All 212 customers had their money within 20 minutes of the bureau coming back. No spreadsheets, no double payouts and no lost weekend. The operations lead asked for the console link and now checks it every morning.

> 💡 **What changed**
> 
> The Lambda functions barely changed. What changed was that the order of steps, the retries and the waiting moved out of the code and into one state machine that AWS runs and records. When something fails, you know exactly where, and you can resume from that point.

---

## 8. Common Myths

**✅ Pros**

- Reality: a waiting Standard execution costs nothing while it waits; you pay per state transition.
- Reality: Task states can call DynamoDB, SQS, SNS and hundreds of AWS APIs without Lambda.
- Reality: Standard runs each step once unless you add Retry, which makes duplicates a design choice.
- Reality: the definition is JSON you keep in Git and deploy with Terraform or SAM.

**❌ Cons**

- Myth: a workflow that waits a day for a human burns money all day.
- Myth: every step in Step Functions must be a Lambda function.
- Myth: workflows retry steps randomly, so double payments are unavoidable.
- Myth: Step Functions is a console drag and drop tool, not real code.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No TimeoutSeconds on tasks | A stuck call or lost callback waits for a very long time | Set a timeout on every Task, especially callbacks |
| Retrying States.ALL on payment steps | A non idempotent call runs again and pays twice | Retry only known transient errors and make steps idempotent |
| Leaving ResultPath at its default | The step result replaces the whole input and later steps lose data | Set ResultPath like $.credit, or null to keep input |
| Choosing Express for long approvals | Executions are cut off at 5 minutes and callbacks are unavailable | Use Standard for long or human steps |
| Logging full execution data | Personal details like PAN numbers land in logs | Keep include_execution_data false for sensitive flows |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Step Functions? | Managed state machines in ASL, executions tracked step by step, retries and waits handled by AWS |
| Standard vs Express? | 1 year vs 5 minutes, exactly once vs at least or at most once, pricing, callbacks only in Standard |
| How do you handle failures? | Retry with backoff on transient errors, Catch to a cleanup path, redrive after a fix |
| How do you pause for a human or external system? | waitForTaskToken, send the token, resume with SendTaskSuccess, set a timeout |
| Why not just chain Lambdas? | No visibility, retries in code, hard to resume, risk of duplicate side effects |

#### A weak answer and a strong one

> Step Functions is used to connect Lambda functions together in a flow.

> Step Functions runs a state machine defined in ASL and records every execution, so you can see exactly which step failed. I use Standard for money flows: Retry with backoff and jitter on transient errors, Catch to a cleanup state, idempotent steps with a DynamoDB condition, and waitForTaskToken for manual review. When our credit bureau was down for 55 minutes, 212 loans failed at one step and we redrove them all after recovery with no double payouts.

---

## 11. Try This Today

This fits inside the free tier of 4,000 state transitions a month.

- **Create:** a Standard state machine in the console with Workflow Studio: a Pass state, a Choice on `$.score`, and two Succeed states.
- **Add a Wait:** of 10 seconds before the Choice and watch the graph update live during an execution.
- **Break it:** add a Fail state on one branch, start an execution that reaches it, and read the error in the execution history.
- **Use the CLI:** run `start-execution` and `describe-execution` from your terminal with your own input.
- **Clean up:** delete the state machine and its IAM role.

---

## 12. Key Takeaways

- Step Functions runs workflows defined as state machines in the Amazon States Language and records every execution step by step.
- Standard workflows last up to a year with exactly once steps; Express workflows are short, high volume and cheaper per run.
- Service integrations call DynamoDB, SQS, SNS and many AWS APIs directly, and .sync and task tokens let a workflow wait.
- Retry, Catch, timeouts, idempotent steps and redrive turn outages into a list of executions to resume.
- Next up is **CloudFormation**, which shows how to describe and deploy whole AWS stacks, workflows included, as templates.
