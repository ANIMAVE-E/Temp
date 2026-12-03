# What is a Fargate task and what does serverless mean in this context

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-fargate-task-and-what-does-serverless-mean-in-this-context

#### **Interviewer:**

What is a Fargate task and what does serverless mean in this context?

#### **Himanshu:**

A Fargate task runs a containerized workload without you provisioning or managing any underlying EC2 instances yourself.

Serverless here means the compute infrastructure is fully abstracted away even though your code still runs inside a container.

#### **Interviewer:**

Why does this abstraction matter for how a team's operational responsibilities shift when adopting Fargate?

#### **Himanshu:**

- There are no instances to patch scale or monitor at the host level anymore
- Capacity planning shifts from instance sizing to simply specifying resource needs per task
- That shift removes an entire category of infrastructure operations work from the team's plate

#### **Interviewer:**

How does Fargate's serverless model differ from how Lambda implements its own serverless execution model?

#### **Himanshu:**

Fargate runs your own container image with full control over the runtime while Lambda runs a specific function handler within its managed runtime.

Fargate suits longer running or more complex containerized applications that do not fit Lambda's shorter execution model.

#### **Interviewer:**

Would you say Fargate eliminates infrastructure concerns entirely or just shifts where those concerns live?

#### **Himanshu:**

It shifts them rather than eliminating them entirely since resource sizing and container configuration still require real attention.

The difference is those concerns now live at the task level rather than the underlying host infrastructure level.

#### **Interviewer:**

Have you migrated a containerized workload to Fargate and experienced that operational shift firsthand?

#### **Himanshu:**

Yes migrating a service from self managed EC2 instances to Fargate removed the recurring instance patching work entirely.

The team still had to think carefully about task resource sizing but no longer worried about the underlying host at all.

That shift in responsibility is exactly what people mean when describing Fargate as a serverless container experience.
