# What is the difference between on-failure and always restart policies

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-on-failure-and-always-restart-policies

#### **Interviewer:**

What is the difference between the on-failure and always restart policies in Docker?

#### **Himanshu:**

On-failure only restarts the container if it exited with a non zero exit code.

A clean intentional zero exit is left alone. No restart happens.

Always restarts the container no matter how it exited including a clean exit or even a manual stop.

#### **Interviewer:**

Can you give an example of a workload where on-failure is clearly the more appropriate choice?

#### **Himanshu:**

A batch job container that is supposed to run once do its work and exit cleanly with code zero when finished successfully.

With on-failure that clean successful exit is respected. The container just stays stopped exactly as intended.

With always that same clean exit would trigger an unwanted restart running the batch job again immediately.

#### **Interviewer:**

And conversely where would always make more sense than on-failure?

#### **Himanshu:**

A long running service that should basically never be intentionally stopped under normal circumstances.

Always ensures it comes back regardless of exactly how or why it stopped including a clean exit that probably should not have happened.

If a long running service exits cleanly that is arguably unexpected and worth restarting to investigate.

#### **Interviewer:**

Does on-failure support limiting how many times it will retry in case a container keeps failing repeatedly?

#### **Himanshu:**

Yes. On-failure accepts a maximum retry count restarting up to that many times before giving up entirely.

Without a retry limit specified a container that keeps failing immediately could restart in a very tight loop indefinitely.

Consuming resources and cluttering logs without any actual limit at all.

#### **Interviewer:**

Have you seen a container stuck in a restart loop because the wrong policy or retry limit was chosen?

#### **Himanshu:**

Yes. A container using plain always with a startup bug that made it crash immediately every single time restarted in an extremely tight loop.

It consumed meaningful CPU just from the sheer overhead of constant repeated startup attempts.

It also completely flooded the logs with the exact same startup crash trace over and over.

Switching it to on-failure with a sensible retry limit gave us a clear bounded signal that something was broken.
