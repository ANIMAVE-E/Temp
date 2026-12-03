# What is idempotency in the context of an automation script

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-idempotency-in-the-context-of-an-automation-script

#### **Interviewer:**

What is idempotency in the context of an automation script?

#### **Himanshu:**

Idempotency means running the script multiple times produces the same actual end state as running it just once.

A idempotent script can safely be rerun after a failure or by mistake without causing any actual unintended side effects.

#### **Interviewer:**

Why would idempotency matter so much specifically for automation scripts compared to other kinds of code?

#### **Himanshu:**

- Automation scripts get rerun often due to failures retries or manual reruns
- A non idempotent script risks duplicating resources or corrupting state on a rerun
- Idempotency turns rerunning from a risky action into a completely safe one

#### **Interviewer:**

What would a non idempotent script look like as a concrete example?

#### **Himanshu:**

A script creating a resource without first checking whether it already exists would create a duplicate on every rerun.

That duplication is exactly the kind of unintended side effect idempotent design is specifically meant to prevent.

#### **Interviewer:**

How would you convert that non idempotent example into a idempotent one?

#### **Himanshu:**

Checking whether the resource already exists first and only creating it if that check comes back negative.

That existence check is the core pattern behind idempotent design across almost every kind of automation task.

#### **Interviewer:**

Have you fixed a real script that was not idempotent and caused a problem as a result?

#### **Himanshu:**

Yes a provisioning script lacked an existence check and a rerun after a transient failure created duplicate resources.

Adding that existence check before creation fixed the issue and made reruns safe going forward.

That incident became the reason idempotency became a hard requirement for every automation script the team wrote afterward.
