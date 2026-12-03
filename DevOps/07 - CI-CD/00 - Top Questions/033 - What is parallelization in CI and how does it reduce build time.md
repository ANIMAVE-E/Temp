# What is parallelization in CI and how does it reduce build time

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-parallelization-in-ci-and-how-does-it-reduce-build-time

#### **Interviewer:**

What is parallelization in CI and how does it reduce build time?

#### **Himanshu:**

Running independent pieces of work concurrently rather than one after another in sequence.

It reduces overall build time since the total wall clock time becomes bounded by the slowest independent piece rather than the sum of every piece added together.

#### **Interviewer:**

What makes a piece of pipeline work a good candidate for parallelization?

#### **Himanshu:**

- It does not depend on the output of another piece of work
- It can run on its own separate runner or process without shared state conflicts
- Its own individual duration is significant enough that parallelizing it delivers a real meaningful benefit

#### **Interviewer:**

What would go wrong if you tried parallelizing work that did have a real dependency between the pieces?

#### **Himanshu:**

You would risk a race condition or incorrect result since one piece might run before its actual prerequisite had finished.

Correctly identifying independence before parallelizing is exactly what separates safe optimization from introducing a real subtle bug into your pipeline.

#### **Interviewer:**

Is there a limit to how much parallelization helps as you add more and more concurrent pieces?

#### **Himanshu:**

Yes. Beyond a certain point the overhead of coordinating many parallel pieces and actual available compute capacity start limiting further improvement.

Diminishing returns are real. The biggest wins typically come from parallelizing your few most significant independent pieces rather than splitting everything as finely as theoretically possible.

#### **Interviewer:**

Have you parallelized a real pipeline and measured the improvement it delivered?

#### **Himanshu:**

Yes splitting our test suite into three independent parallel jobs based on test category reduced our overall test stage time to roughly the duration of the single slowest category.

That measured improvement was significant compared to running all three categories sequentially as we had originally structured it.

It was a good concrete demonstration of exactly how parallelization's theoretical benefit translated into a real measurable improvement for our specific pipeline.
