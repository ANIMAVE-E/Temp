# How would you write a script to generate a report of unused cloud resources for cost savings

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-generate-a-report-of-unused-cloud-resources-for-cost-savings

#### **Interviewer:**

How would you write a script to generate a report of unused cloud resources for cost savings?

#### **Himanshu:**

Listing resources across relevant services and checking each against actual usage signals like recent activity or connections.

Anything showing no real recent usage gets flagged into a report rather than being deleted automatically outright.

#### **Interviewer:**

Why would you flag resources in a report rather than deleting them automatically as soon as they look unused?

#### **Himanshu:**

- A quiet resource might still serve a legitimate purpose despite low visible activity
- Automatic deletion risks removing something still needed without any human review
- A report lets a human make the actual final call before anything gets removed

#### **Interviewer:**

What usage signals would you check to determine whether a resource looks unused?

#### **Himanshu:**

Things like recent network traffic CPU utilization or whether anything else references the resource at all.

Combining multiple signals reduces the risk of falsely flagging something that just happens to be quiet temporarily.

#### **Interviewer:**

Would you estimate the actual cost savings for each flagged resource in the report?

#### **Himanshu:**

Yes including an estimated cost next to each flagged resource makes the report far more actionable for prioritization.

That cost estimate helps the team focus first on the resources offering the biggest potential savings.

#### **Interviewer:**

Have you built and run this kind of unused resource report and did it surface meaningful savings?

#### **Himanshu:**

Yes I built a scheduled script generating a weekly report of resources showing no real recent usage across our account.

That report surfaced several forgotten resources nobody had noticed were still running and costing money.

Reviewing and cleaning up those flagged resources led to meaningful real monthly cost savings for the team.
