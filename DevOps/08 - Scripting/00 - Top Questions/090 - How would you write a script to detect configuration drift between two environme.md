# How would you write a script to detect configuration drift between two environments

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-detect-configuration-drift-between-two-environments

#### **Interviewer:**

How would you write a script to detect configuration drift between two environments?

#### **Himanshu:**

Pulling actual configuration from both environments through their respective APIs then comparing them field by field.

Reporting any differences found rather than assuming both environments are identical without verification.

#### **Interviewer:**

Why would you compare structured configuration data rather than a raw text diff of exported configuration files?

#### **Himanshu:**

- A raw text diff could show noisy formatting differences that carry no actual meaning
- Structured comparison highlights actual meaningful differences rather than cosmetic ones
- It makes real drift much easier to spot at a glance in the report

#### **Interviewer:**

What would you do if the script found drift between two environments that were supposed to match exactly?

#### **Himanshu:**

Flagging it clearly in a report and investigating whether the drift was intentional or a mistake.

Some drift might be an intentional environment specific override rather than an actual unintended mistake worth fixing.

#### **Interviewer:**

Would you run this drift detection script continuously or only occasionally as a manual check?

#### **Himanshu:**

Running it on a schedule catches drift proactively rather than discovering it only when something breaks.

A continuous scheduled check turns drift detection into an early warning system instead of a purely reactive investigation tool.

#### **Interviewer:**

Have you built and run this kind of drift detection script and did it catch a real problem?

#### **Himanshu:**

Yes a scheduled script compared configuration between our staging and production environments weekly.

It once caught an unintentional drift where a setting had been manually changed in production without ever updating staging.

That catch prevented staging tests from continuing to validate against configuration that no longer matched production.
