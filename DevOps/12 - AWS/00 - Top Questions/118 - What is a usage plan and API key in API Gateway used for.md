# What is a usage plan and API key in API Gateway used for

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-usage-plan-and-api-key-in-api-gateway-used-for

#### **Interviewer:**

What is a usage plan and API key in API Gateway used for?

#### **Himanshu:**

A usage plan defines rate limits and quotas for a specific group of API consumers rather than applying one blanket limit to everyone.

An API key identifies which specific consumer is making a request letting API Gateway apply the right usage plan to them.

#### **Interviewer:**

Why would an API need different rate limits for different consumers rather than applying one uniform limit to everyone?

#### **Himanshu:**

- Different customers or partners often have different contracted tiers of access and usage volume
- A single uniform limit either overly restricts high volume customers or fails to protect against low tier abuse
- Per consumer usage plans let the API fairly serve a range of different customer needs simultaneously

#### **Interviewer:**

How would you use usage plans and API keys to implement a tiered pricing model for API access?

#### **Himanshu:**

Create separate usage plans for each pricing tier and issue API keys tied to the plan matching each customer's subscription level.

That mapping directly enforces the business's pricing model at the technical infrastructure level automatically.

#### **Interviewer:**

Would you rely on API keys alone for authentication or combine them with a stronger authentication mechanism?

#### **Himanshu:**

API keys alone are weak for true authentication and should be combined with a stronger mechanism for anything security sensitive.

Usage plans and API keys are better suited to usage tracking and rate limiting than to serving as a primary security control.

#### **Interviewer:**

Have you implemented usage plans and API keys to enforce a tiered access model for a real API product?

#### **Himanshu:**

Yes a public API offered free and paid tiers enforced through separate usage plans tied to each customer's issued API key.

That setup automatically enforced the business's pricing tiers without requiring any custom rate limiting logic built by hand.

It was a clean example of using a native AWS feature to directly implement a real business requirement.
