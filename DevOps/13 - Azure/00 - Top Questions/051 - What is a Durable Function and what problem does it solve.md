# What is a Durable Function and what problem does it solve

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-durable-function-and-what-problem-does-it-solve

#### **Interviewer:**

What is a Durable Function and what problem does it solve?

#### **Himanshu:**

A Durable Function extends Azure Functions to support stateful orchestration of multiple steps within a serverless workflow.

It solves the problem of coordinating a sequence of dependent steps that a single stateless function cannot naturally handle on its own.

#### **Interviewer:**

Why does coordinating multiple steps through a Durable Function matter compared to chaining plain functions manually in code?

#### **Himanshu:**

- Manual chaining requires custom code to handle retries error states and step sequencing logic
- Durable Functions provides that orchestration natively with built in checkpointing and state management
- That built in support means the workflow's progress survives even if the underlying function restarts mid execution

#### **Interviewer:**

What kind of workflow would clearly benefit from a Durable Function rather than staying as a single stateless function?

#### **Himanshu:**

An order processing workflow with distinct steps like payment validation inventory check and shipment fits a stateful orchestration well.

Each step has its own retry and failure handling needs that a Durable Function manages far more cleanly than custom code would.

#### **Interviewer:**

Would you use a Durable Function for a simple single step task that does not need complex orchestration?

#### **Himanshu:**

No a simple task is better served by a plain Azure Function without the added overhead of stateful orchestration.

Durable Functions earn their complexity specifically when coordination between multiple steps is truly needed.

#### **Interviewer:**

Have you migrated a manually chained function workflow to a Durable Function and seen it become easier to manage?

#### **Himanshu:**

Yes a workflow chaining several functions through custom retry logic had become fragile and hard to reason about over time.

Migrating it to a Durable Function replaced that custom logic with built in orchestration and made failure points immediately visible.

That migration turned a confusing tangle of custom code into a clear reliable workflow anyone on the team could understand quickly.
