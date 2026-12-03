# What is a Lambda layer and what problem does it solve for shared code

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-lambda-layer-and-what-problem-does-it-solve-for-shared-code

#### **Interviewer:**

What is a Lambda layer and what problem does it solve for shared code?

#### **Himanshu:**

A Lambda layer is a package of shared code or dependencies that multiple functions can reference without duplicating it in each one.

It solves the problem of repeating the same dependency code across many functions by centralizing it in one reusable layer.

#### **Interviewer:**

Why does avoiding that duplication matter beyond simply saving a bit of storage space across functions?

#### **Himanshu:**

- Updating a shared dependency without layers means updating every single function that includes it individually
- That duplicated maintenance burden grows significantly as the number of functions sharing the dependency increases
- A layer lets one update propagate to every function referencing it without touching each function's own code

#### **Interviewer:**

What kind of code would be a good candidate for a shared layer versus staying inside an individual function?

#### **Himanshu:**

Common libraries or utility code used across multiple functions fits a layer well while function specific business logic should not.

Keeping business logic inside the function itself preserves clarity about what each function truly does uniquely.

#### **Interviewer:**

Would you use a Lambda layer for a dependency used by only one single function?

#### **Himanshu:**

No a layer only earns its added structure once the dependency is truly shared across multiple functions.

Using a layer for single function code just adds unnecessary indirection without any real deduplication benefit.

#### **Interviewer:**

Have you introduced a Lambda layer to solve a real maintenance burden from duplicated shared code across many functions?

#### **Himanshu:**

Yes a shared logging utility was copy pasted across a dozen Lambda functions and updating it meant touching every single one.

Moving that utility into a shared layer meant future updates only needed to happen in one place and every function referencing it benefited.

That change turned a recurring tedious maintenance task into a single quick update applied consistently everywhere at once.
