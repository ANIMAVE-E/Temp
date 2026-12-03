# What is Route 53 and what DNS record types does it support

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-route-53-and-what-dns-record-types-does-it-support

#### **Interviewer:**

What is Route 53 and what DNS record types does it support?

#### **Himanshu:**

Route 53 is AWS's managed DNS service handling domain resolution and routing traffic to the right infrastructure.

It supports standard record types like A and CNAME plus AWS specific alias records that map directly to AWS resources.

#### **Interviewer:**

Why do alias records specifically matter compared to just using a standard CNAME for an AWS resource?

#### **Himanshu:**

- Alias records can be used at the root domain where a standard CNAME is not technically allowed
- They automatically track changes to the underlying resource's IP without any manual update needed
- That automatic tracking removes the need to manually update DNS whenever an underlying resource changes

#### **Interviewer:**

What would happen if you tried to point a root domain directly at a load balancer using a standard CNAME record?

#### **Himanshu:**

Standard DNS rules technically prohibit a CNAME at the root domain which is exactly the gap alias records fill.

Without alias records teams would need workarounds that add unnecessary complexity to a simple routing need.

#### **Interviewer:**

Would you use Route 53 purely for simple DNS resolution or does it offer more advanced routing capability?

#### **Himanshu:**

It offers advanced capability like weighted latency based and failover routing beyond simple static resolution.

Those advanced policies let DNS itself participate in traffic management rather than being purely a static lookup.

#### **Interviewer:**

Have you used Route 53's alias record capability to solve a root domain routing need standard DNS could not handle?

#### **Himanshu:**

Yes a root domain needed to point directly at a load balancer which a standard CNAME record could not technically support.

An alias record solved that cleanly while also automatically tracking the load balancer's underlying address changes.

It was a simple example of an AWS specific feature solving a limitation inherent to standard DNS rules.
