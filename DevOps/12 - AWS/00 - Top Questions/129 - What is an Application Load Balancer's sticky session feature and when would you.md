# What is an Application Load Balancer's sticky session feature and when would you enable it

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-an-application-load-balancers-sticky-session-feature-and-when-would-you-enable-it

#### **Interviewer:**

What is an Application Load Balancer's sticky session feature and when would you enable it?

#### **Himanshu:**

Sticky sessions route a client's subsequent requests to the same backend target rather than distributing them freely across the pool.

You would enable it when an application stores session state locally on a specific instance rather than in shared external storage.

#### **Interviewer:**

Why would relying on sticky sessions be considered a less resilient pattern compared to storing session state externally?

#### **Himanshu:**

- If the sticky target becomes unhealthy the client's session state is lost entirely along with it
- Sticky sessions also reduce even load distribution across the target pool compared to free routing
- Externalized session state avoids both of these downsides at the cost of some added architectural complexity

#### **Interviewer:**

What would a more resilient alternative to sticky sessions look like for managing application session state?

#### **Himanshu:**

Storing session state in a shared external store like ElastiCache or DynamoDB rather than on any single backend instance.

That externalization means any target can serve any request since session state no longer lives on the instance itself.

#### **Interviewer:**

Would you recommend enabling sticky sessions for a new application being designed today?

#### **Himanshu:**

Generally no designing for externalized session state from the start avoids the resilience tradeoffs sticky sessions introduce.

Sticky sessions are more often a pragmatic fix for existing legacy applications than a recommended pattern for new design.

#### **Interviewer:**

Have you had to enable sticky sessions as a workaround for a legacy application not designed with externalized state?

#### **Himanshu:**

Yes a legacy application stored session data locally and migrating it to externalized storage was not feasible in the short term.

Enabling sticky sessions was a pragmatic interim fix while the team planned a longer term migration toward externalized session state.

It was a reasonable tradeoff for that specific situation even though it was not the ideal long term architectural pattern.
