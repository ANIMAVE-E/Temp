# What is a pipeline's mean time to feedback and why does it matter

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-pipelines-mean-time-to-feedback-and-why-does-it-matter

#### **Interviewer:**

What is a pipeline's mean time to feedback and why does it matter?

#### **Himanshu:**

The average time between a developer pushing a change and receiving results back from the pipeline.

It matters because fast feedback lets developers fix a problem while the change is still fresh in their mind. Slow feedback means real context switching and lost productivity.

#### **Interviewer:**

Why does that context switching cost matter more than it might initially seem?

#### **Himanshu:**

- A developer has already moved on to something else by the time slow feedback finally arrives
- Reconstructing context to fix a problem takes real additional time
- Fast feedback avoids that entire cost by catching issues while context is still fresh

#### **Interviewer:**

What are the actual common levers a team would use to improve their pipeline's mean time to feedback?

#### **Himanshu:**

Parallelization caching and running only relevant tests for a specific change rather than the entire suite every single time.

Each of these reduces the actual time between pushing a change and getting a meaningful result back.

#### **Interviewer:**

Is there ever a tradeoff between optimizing for fast feedback and maintaining comprehensive test coverage?

#### **Himanshu:**

Yes a real tradeoff worth thinking through carefully. A fast but overly narrow subset of tests might miss something a fuller suite would have caught.

Many teams layer this. A fast subset for quick feedback on every push. A fuller comprehensive suite running less frequently to catch anything that narrower subset might have missed.

#### **Interviewer:**

Have you measured and improved a real pipeline's mean time to feedback and what impact did it have on your team's actual productivity?

#### **Himanshu:**

Yes we measured our mean time to feedback and found it had crept up significantly as our test suite grew over time without anyone actively managing it.

Introducing parallelization and running a faster relevant subset on every push while reserving the full suite for less frequent checkpoints cut that feedback time significantly.

Developers reported feeling more productive once they stopped needing to context switch away and back while waiting on slow pipeline results.
