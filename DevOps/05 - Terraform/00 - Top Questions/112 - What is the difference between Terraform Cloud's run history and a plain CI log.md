# What is the difference between Terraform Cloud's run history and a plain CI log

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-terraform-clouds-run-history-and-a-plain-ci-log

#### **Interviewer:**

What is the actual difference between Terraform Cloud's run history and a plain CI log?

#### **Himanshu:**

Terraform Cloud's run history is purpose built specifically for Terraform. Structured plan output resource level detail and policy check results all in one place.

A plain CI log is generic text output that happens to include a plan somewhere within it. Not specifically structured around Terraform's own concepts.

#### **Interviewer:**

What kind of structured detail does Terraform Cloud's run history surface that a raw CI log would not?

#### **Himanshu:**

- A clean resource by resource breakdown of exactly what changed
- Policy check results shown clearly alongside the plan itself
- The ability to compare runs against each other over time in a structured way

#### **Interviewer:**

Why would that structured comparison across runs matter for a real team over time?

#### **Himanshu:**

Because it lets you spot patterns like a specific resource being repeatedly modified across many separate runs. Something hard to notice from scrolling through raw CI logs one at a time.

That kind of pattern recognition across runs is exactly the sort of insight a purpose built structured interface makes practical in a way plain logs do not.

#### **Interviewer:**

Would a team using plain CI logs be missing something important or is it mostly a convenience difference?

#### **Himanshu:**

It is a real capability difference beyond just convenience. Things like policy enforcement and structured historical comparison are harder to build well on top of raw logs alone.

A team could build some of this themselves through custom tooling around their CI logs but that is real additional engineering effort a purpose built platform already handles for you.

#### **Interviewer:**

Have you experienced the difference between these two approaches firsthand across different projects?

#### **Himanshu:**

Yes on a project using plain CI logs finding a specific historical apply required manually scrolling through pipeline run history hoping to spot the right one.

On a project using Terraform Cloud finding that exact same information took seconds through its structured searchable run history instead.

That difference in investigation speed during an actual incident was significant enough that it became a real factor in recommending Terraform Cloud for any team managing infrastructure at meaningful scale.
