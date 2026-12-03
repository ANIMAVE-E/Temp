# What is Azure Logic Apps and how does it differ from Azure Functions for orchestration

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-logic-apps-and-how-does-it-differ-from-azure-functions-for-orchestration

#### **Interviewer:**

What is Azure Logic Apps and how does it differ from Azure Functions for orchestration?

#### **Himanshu:**

Logic Apps is a low code visual workflow designer specifically built for connecting services and orchestrating multi step processes.

Azure Functions handles orchestration through Durable Functions requiring actual code rather than a visual workflow definition.

#### **Interviewer:**

Why would a team choose Logic Apps's visual orchestration over writing custom orchestration code with Durable Functions?

#### **Himanshu:**

- Logic Apps lets non developers or less technical team members build and understand orchestration workflows
- Its large library of prebuilt connectors speeds up integrating with common external services significantly
- That accessibility matters for straightforward orchestration scenarios that do not need complex custom logic

#### **Interviewer:**

What kind of scenario would clearly favor Durable Functions's code first approach over Logic Apps's visual designer?

#### **Himanshu:**

Complex orchestration logic with intricate conditional handling is often easier to express and maintain as actual code rather than a visual workflow.

Durable Functions gives developers the full expressiveness of a programming language that a visual designer cannot always match.

#### **Interviewer:**

Would you ever use both Logic Apps and Durable Functions together within the same overall solution?

#### **Himanshu:**

Yes a common pattern uses Logic Apps for simple integration orchestration while calling into Functions for any complex custom logic needed.

That combination captures Logic Apps's connector ecosystem alongside Functions's full programming flexibility where each is truly needed.

#### **Interviewer:**

Have you chosen between Logic Apps and Durable Functions for a real orchestration need and explained that tradeoff to a team?

#### **Himanshu:**

Yes a team wanted a simple integration between two SaaS tools and Logic Apps's prebuilt connectors solved it without writing any custom code.

A separate need involving complex conditional business logic was better served by Durable Functions given the limits of the visual designer for that complexity.

Both choices reflected matching the tool to the actual complexity of the orchestration rather than defaulting to one option for everything.
