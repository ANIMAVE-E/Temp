# What is the difference between a Job's completions and parallelism fields

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-jobs-completions-and-parallelism-fields

#### **Interviewer:**

What is the actual difference between a Job's completions field and its parallelism field?

#### **Himanshu:**

Completions defines the total number of successful Pod runs the Job needs before it is considered fully done.

Parallelism defines how many of those Pods are allowed to run at the same time while working toward that total.

#### **Interviewer:**

Can you walk through a concrete example of how those two numbers interact during a real run?

#### **Himanshu:**

With completions set to ten and parallelism set to three the Job starts three Pods immediately.

As each one finishes successfully a new one starts in its place until ten total successful completions have happened.

#### **Interviewer:**

What happens if completions is left unset entirely on a Job?

#### **Himanshu:**

- The Job defaults to needing just one successful completion
- This is the typical setup for a single one time task
- Parallelism above one without setting completions is unusual and rarely what you want

#### **Interviewer:**

Why would a team want to limit parallelism rather than just running every Pod at once for speed?

#### **Himanshu:**

Because running everything at once could overwhelm a downstream dependency like a database or an external API with too many simultaneous requests.

Parallelism lets you control the actual throughput of a batch task without needing separate rate limiting logic inside the application code itself.

#### **Interviewer:**

Have you tuned these two fields for a real batch workload?

#### **Himanshu:**

Yes for a Job processing a queue of image resize tasks against a completions count matching the total queue size.

We initially set parallelism far too high and it briefly overwhelmed our downstream storage API with request throttling errors.

Dropping parallelism down to a more conservative number smoothed that out completely while still finishing well within our required time window.
