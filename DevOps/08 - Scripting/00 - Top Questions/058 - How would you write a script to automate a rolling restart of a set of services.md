# How would you write a script to automate a rolling restart of a set of services

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-automate-a-rolling-restart-of-a-set-of-services

#### **Interviewer:**

How would you write a script to automate a rolling restart of a set of services?

#### **Himanshu:**

Restarting one service at a time and waiting for a health check to pass before moving to the next one.

That sequential approach avoids taking down every service simultaneously and losing all capacity at once.

#### **Interviewer:**

Why would you wait for a health check between each restart rather than restarting every service back to back quickly?

#### **Himanshu:**

- Restarting too quickly could overlap downtime windows across multiple services
- Waiting for health confirmation ensures each service recovered before moving on
- That pacing keeps overall capacity available throughout the entire rolling restart

#### **Interviewer:**

What would you do if one service in the set failed its health check after restarting?

#### **Himanshu:**

Halting the rolling restart immediately rather than continuing on to restart the remaining services blindly.

That halt gives someone a chance to investigate before the problem spreads to every other service in the set.

#### **Interviewer:**

Would you restart services in a specific order or does the order not matter?

#### **Himanshu:**

Order can matter if some services depend on others being available. Restarting dependencies last reduces cascading disruption.

For independent services with no such dependency the order matters much less and any reasonable sequence works fine.

#### **Interviewer:**

Have you built and used a rolling restart script for a real set of services?

#### **Himanshu:**

Yes I built a script rolling restarts across a set of backend instances one at a time with health checks between each.

It once caught a bad configuration change by halting the restart after the second instance failed its health check.

That halt prevented the same bad configuration from taking down every remaining instance in the set.
