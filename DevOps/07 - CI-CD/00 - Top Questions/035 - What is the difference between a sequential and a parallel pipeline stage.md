# What is the difference between a sequential and a parallel pipeline stage

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-a-sequential-and-a-parallel-pipeline-stage

#### **Interviewer:**

What is the actual difference between a sequential and a parallel pipeline stage?

#### **Himanshu:**

A sequential stage runs its work one step after another. A parallel stage runs multiple independent pieces of work concurrently.

Choosing between them depends on whether the work within that stage has real dependencies between its individual pieces.

#### **Interviewer:**

How would you decide whether a specific stage's work qualifies for parallel execution?

#### **Himanshu:**

- Checking whether any piece depends on another piece's output
- Confirming pieces do not share mutable state that could conflict if run concurrently
- Verifying the actual infrastructure can support running them truly concurrently

#### **Interviewer:**

What would happen if you mistakenly ran dependent work in parallel assuming it was independent?

#### **Himanshu:**

You could get a race condition or an incorrect result since one piece might execute before its actual real prerequisite had finished.

This is exactly why careful analysis of dependencies before parallelizing matters. Not just assuming independence because pieces look superficially unrelated.

#### **Interviewer:**

Would you default to sequential execution unless you have confirmed independence or would you default to parallel and only pull back if problems emerge?

#### **Himanshu:**

Defaulting to sequential and deliberately confirming independence before parallelizing is the safer approach.

Defaulting to parallel and discovering a race condition only after it caused a real production problem is a riskier way to learn that same lesson.

#### **Interviewer:**

Have you caught a real case where work was mistakenly parallelized despite having a hidden dependency?

#### **Himanshu:**

Yes two jobs assumed to be independent both wrote to the same shared output location. Causing intermittent conflicts once we ran them in parallel.

Catching that hidden dependency and either properly isolating their outputs or reverting to sequential execution for those two specific jobs resolved the intermittent failures completely.

It reinforced why verifying independence rather than just assuming it based on how unrelated two jobs might superficially seem is worth the extra upfront diligence.
