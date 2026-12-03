# What is Cost Explorer and how would you use it to identify wasted spend

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-cost-explorer-and-how-would-you-use-it-to-identify-wasted-spend

#### **Interviewer:**

What is Cost Explorer and how would you use it to identify wasted spend?

#### **Himanshu:**

Cost Explorer is AWS's cost visualization tool letting you break down spend by service account tag or time period.

You would use it to spot unusual spending patterns or resources with cost disproportionate to their actual business value.

#### **Interviewer:**

Why does the ability to break down cost by dimensions like tags matter so much for finding wasted spend?

#### **Himanshu:**

- A total bill alone gives no insight into which specific resource or team is driving that cost
- Tag based breakdowns let you attribute spend to specific projects or teams for real accountability
- That attribution is essential for identifying exactly what to investigate or optimize

#### **Interviewer:**

What kind of spending pattern would specifically signal wasted spend worth investigating further?

#### **Himanshu:**

A steadily growing cost trend with no corresponding growth in actual usage or business value often signals real waste.

Idle or underutilized resources running continuously without meaningful traffic are another common signal worth investigating.

#### **Interviewer:**

How would you turn a Cost Explorer finding into an actual concrete cost reduction rather than just an interesting observation?

#### **Himanshu:**

Pair the cost data with utilization metrics to confirm the resource is truly underused before taking action to right size or remove it.

That confirmation step avoids acting on cost data alone without understanding whether the spend reflects real necessary usage.

#### **Interviewer:**

Have you used Cost Explorer to identify and eliminate a real source of wasted spend in a production AWS account?

#### **Himanshu:**

Yes Cost Explorer revealed a steadily growing cost on unused EBS volumes left behind after instances had been terminated.

Cleaning up those orphaned volumes eliminated a recurring cost that had accumulated quietly over many months unnoticed.

That finding is a common example of the kind of waste that only surfaces once someone looks closely at the breakdown.
