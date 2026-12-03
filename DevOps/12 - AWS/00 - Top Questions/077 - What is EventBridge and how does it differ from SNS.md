# What is EventBridge and how does it differ from SNS

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-eventbridge-and-how-does-it-differ-from-sns

#### **Interviewer:**

What is EventBridge and how does it differ from SNS?

#### **Himanshu:**

EventBridge is an event bus service supporting rich content based routing rules across many event sources including AWS services and third party integrations.

SNS is simpler pure publish subscribe messaging while EventBridge adds sophisticated filtering and routing logic on top of that concept.

#### **Interviewer:**

Why would a team choose EventBridge's added complexity over SNS's simpler publish subscribe model?

#### **Himanshu:**

- EventBridge's content based filtering routes events to the right consumer without every subscriber needing to filter manually
- Native integrations with many AWS services and third party SaaS tools simplify connecting diverse event sources
- That richer routing logic reduces custom filtering code that would otherwise live inside each individual consumer

#### **Interviewer:**

What scenario would still favor SNS's simplicity over EventBridge's more sophisticated routing capability?

#### **Himanshu:**

A straightforward broadcast scenario without complex filtering needs is often simpler and cheaper to implement directly on SNS.

Adding EventBridge's complexity for a use case that never needs its advanced routing capability is unnecessary overhead.

#### **Interviewer:**

How would EventBridge's schema registry feature help teams working with a growing number of event types?

#### **Himanshu:**

It documents and validates event structure making it easier for teams to discover and correctly consume events across the organization.

That discoverability becomes increasingly valuable as the number of distinct event types and consuming teams grows over time.

#### **Interviewer:**

Have you chosen EventBridge over SNS specifically because a use case needed its content based routing capability?

#### **Himanshu:**

Yes an integration needed to route different event types to entirely different downstream systems based on event content.

EventBridge's native filtering handled that routing cleanly without requiring custom filtering logic in every single consumer.

That choice saved meaningful implementation effort compared to building the equivalent filtering logic manually on top of SNS.
