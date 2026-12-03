# What is a Lambda cold start and what causes it

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-lambda-cold-start-and-what-causes-it

#### **Interviewer:**

What is a Lambda cold start and what causes it?

#### **Himanshu:**

A cold start is the extra latency incurred when Lambda has to initialize a new execution environment before running your code.

It happens when no warm environment is already available typically after a period of inactivity or during a scaling event.

#### **Interviewer:**

Why does this initialization overhead matter so much for latency sensitive applications built on Lambda?

#### **Himanshu:**

- A cold start can add hundreds of milliseconds or more depending on the runtime and package size
- That added latency directly affects user facing response time for the first request hitting a new environment
- Applications with strict latency requirements need to account for this variability in their design

#### **Interviewer:**

What factors influence how severe a specific function's cold start latency tends to be?

#### **Himanshu:**

Runtime choice package size and any initialization code that runs outside the handler all affect cold start duration.

A larger deployment package or heavier initialization logic generally means a longer cold start penalty.

#### **Interviewer:**

Would every Lambda invocation experience this cold start penalty or only some of them?

#### **Himanshu:**

Only invocations hitting a fresh environment experience it while subsequent requests reusing a warm environment do not.

That distinction is why cold starts are more noticeable for low traffic functions than consistently busy ones.

#### **Interviewer:**

Have you diagnosed a latency problem in production that traced back to Lambda cold starts?

#### **Himanshu:**

Yes an API showed occasional latency spikes that correlated directly with periods of low traffic followed by a sudden request.

Tracing those spikes to cold starts explained a pattern that had initially looked like random unexplained slowness.

That investigation directly led to evaluating provisioned concurrency for that specific latency sensitive function.
