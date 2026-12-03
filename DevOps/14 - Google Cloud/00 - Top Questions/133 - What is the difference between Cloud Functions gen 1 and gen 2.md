# What is the difference between Cloud Functions gen 1 and gen 2

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-cloud-functions-gen-1-and-gen-2

#### **Interviewer:**

What is the difference between Cloud Functions gen 1 and gen 2?

#### **Himanshu:**

Gen 1 runs on an older simpler execution model with tighter limits on request size concurrency and execution time.

Gen 2 runs on Cloud Run underneath giving larger request limits longer execution time and concurrent request handling within a single instance.

#### **Interviewer:**

Why does gen 2 running on Cloud Run underneath matter for a function handling higher traffic or longer running work than gen 1 comfortably supports?

#### **Himanshu:**

- Gen 1's tighter execution time and concurrency limits can bottleneck a function under heavier or longer running workloads
- Gen 2 inherits Cloud Run's more generous limits letting the same function handle more demanding requirements
- That inherited capability makes gen 2 a better fit for a function outgrowing gen 1's more constrained execution model

#### **Interviewer:**

What kind of function would specifically outgrow gen 1's execution model and need to move to gen 2 instead?

#### **Himanshu:**

A function handling longer running processing tasks or needing to serve multiple concurrent requests from a single instance efficiently.

Gen 1's tighter limits would bottleneck that kind of function while gen 2's Cloud Run foundation comfortably supports it.

#### **Interviewer:**

Would you migrate every existing gen 1 function to gen 2 regardless of whether it needs gen 2's added capability?

#### **Himanshu:**

Migrate deliberately where the added capability solves a real limitation rather than migrating everything simply because gen 2 exists.

A simple lightweight function well within gen 1's limits gets little practical benefit from migrating unnecessarily.

#### **Interviewer:**

Have you migrated a real function from gen 1 to gen 2 to solve a limitation the older execution model was creating?

#### **Himanshu:**

Yes a function was hitting gen 1's execution time limit during periods of heavier processing load causing repeated timeout failures.

Migrating that function to gen 2 removed the timeout issue entirely by inheriting Cloud Run's more generous execution limits.

That migration was driven by a real limitation gen 1 had been causing rather than migrating simply for its own sake.
