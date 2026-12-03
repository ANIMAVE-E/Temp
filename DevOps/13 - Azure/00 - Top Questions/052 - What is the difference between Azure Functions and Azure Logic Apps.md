# What is the difference between Azure Functions and Azure Logic Apps

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-azure-functions-and-azure-logic-apps

#### **Interviewer:**

What is the difference between Azure Functions and Azure Logic Apps?

#### **Himanshu:**

Azure Functions is code first letting developers write custom logic while Logic Apps is a low code visual workflow designer.

Logic Apps focuses on connecting services together through prebuilt connectors while Functions focuses on custom business logic execution.

#### **Interviewer:**

Why would a team choose Logic Apps's visual low code approach over writing custom code in Functions?

#### **Himanshu:**

- Logic Apps lets non developers or less technical team members build and understand simple integration workflows
- Its large library of prebuilt connectors speeds up integrating with common external services significantly
- That accessibility matters for straightforward integration scenarios that do not need complex custom logic

#### **Interviewer:**

What kind of scenario would clearly favor Functions's code first approach over Logic Apps's visual designer?

#### **Himanshu:**

Complex business logic with intricate conditional handling is often easier to express and maintain as actual code rather than a visual workflow.

Functions gives developers the full expressiveness of a programming language that a visual designer cannot always match.

#### **Interviewer:**

Would you ever use both Functions and Logic Apps together within the same overall solution?

#### **Himanshu:**

Yes a common pattern uses Logic Apps for simple integration orchestration while calling into Functions for any complex custom logic needed.

That combination captures Logic Apps's connector ecosystem alongside Functions's full programming flexibility where each is truly needed.

#### **Interviewer:**

Have you chosen between Functions and Logic Apps for a real integration need and explained that tradeoff to a team?

#### **Himanshu:**

Yes a team wanted a simple integration between two SaaS tools and Logic Apps's prebuilt connectors solved it without writing any custom code.

A separate need involving complex conditional business logic was better served by Functions given the limits of the visual designer for that complexity.

Both choices reflected matching the tool to the actual complexity of the integration rather than defaulting to one option for everything.
