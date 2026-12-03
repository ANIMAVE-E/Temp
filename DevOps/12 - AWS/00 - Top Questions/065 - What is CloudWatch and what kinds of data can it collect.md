# What is CloudWatch and what kinds of data can it collect

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-cloudwatch-and-what-kinds-of-data-can-it-collect

#### **Interviewer:**

What is CloudWatch and what kinds of data can it collect?

#### **Himanshu:**

CloudWatch is AWS's native monitoring service collecting metrics logs and events across nearly every AWS resource.

It gathers numeric performance metrics raw application logs and custom application data you choose to publish yourself.

#### **Interviewer:**

Why does having one unified service for metrics logs and events matter for building an effective monitoring practice?

#### **Himanshu:**

- Correlating a metric spike with related log entries is far easier when both live in the same service
- A unified platform avoids stitching together data from several disconnected monitoring tools
- That correlation speeds up diagnosis significantly during a real incident investigation

#### **Interviewer:**

What would you publish as a custom CloudWatch metric that AWS does not automatically provide out of the box?

#### **Himanshu:**

Application specific signals like business transaction counts or a custom error rate meaningful to that particular application.

Those custom metrics often matter more for real reliability decisions than the generic infrastructure metrics AWS provides by default.

#### **Interviewer:**

Would you rely on CloudWatch alone for a comprehensive observability strategy or combine it with other tooling?

#### **Himanshu:**

Many teams combine it with dedicated observability tools for deeper tracing while still using CloudWatch as the AWS native foundation.

CloudWatch's tight AWS integration makes it a natural starting point even when a team adopts additional specialized tooling.

#### **Interviewer:**

Have you built a monitoring setup that relied on CloudWatch's ability to correlate metrics logs and events together?

#### **Himanshu:**

Yes an incident investigation used a CloudWatch dashboard combining error metrics and related log entries in one unified view.

That correlation made the root cause obvious far faster than switching between separate disconnected monitoring tools would have.

It reinforced why keeping metrics and logs close together truly speeds up incident diagnosis in practice.
