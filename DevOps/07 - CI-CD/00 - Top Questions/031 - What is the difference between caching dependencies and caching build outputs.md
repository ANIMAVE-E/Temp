# What is the difference between caching dependencies and caching build outputs

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-caching-dependencies-and-caching-build-outputs

#### **Interviewer:**

What is the actual difference between caching dependencies and caching build outputs?

#### **Himanshu:**

Caching dependencies avoids redownloading external packages your project relies on.

Caching build outputs avoids recompiling or rebuilding code that has not changed since the previous run.

#### **Interviewer:**

Why would a team want both kinds of caching rather than just one or the other?

#### **Himanshu:**

- Dependency caching saves network time downloading the same packages repeatedly
- Build output caching saves compute time recompiling unchanged code
- Together they address two separate sources of wasted repeated work

#### **Interviewer:**

Which of these two kinds of caching tends to deliver bigger real time savings for a typical project?

#### **Himanshu:**

Depends on the project. A project with many heavy dependencies benefits more from dependency caching. A project with slow compilation benefits more from build output caching.

Measuring your own actual pipeline's time breakdown reveals which one matters more for your specific situation rather than assuming based on general intuition alone.

#### **Interviewer:**

Is build output caching harder to get correct than dependency caching?

#### **Himanshu:**

Yes often trickier. Correctly determining exactly which parts of a build did not change requires more careful cache key design than dependency caching typically needs.

A poorly designed build output cache risks either missing changes or invalidating too aggressively and providing little real benefit.

#### **Interviewer:**

Have you implemented both kinds of caching for a real pipeline and which delivered the bigger measured improvement?

#### **Himanshu:**

Yes we implemented dependency caching first which delivered a real noticeable speedup given how many external packages our project depended on.

Build output caching came later and delivered an even bigger improvement once correctly configured since our actual compilation step had been our slowest pipeline stage all along.

Measuring our actual pipeline timing before and after each change was what let us confirm which optimization mattered most rather than guessing based on assumption.
