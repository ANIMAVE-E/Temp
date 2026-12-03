# What is the difference between a liveness and a readiness probe

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-liveness-and-a-readiness-probe

#### **Interviewer:**

What is the difference between a liveness probe and a readiness probe?

#### **Himanshu:**

A liveness probe checks whether a container is still alive and functioning. Failing it causes Kubernetes to restart that container.

A readiness probe checks whether a container is currently ready to receive traffic. Failing it just removes the container from Service Endpoints without restarting anything.

#### **Interviewer:**

Can you give a concrete example of a situation where a container should fail readiness but must never fail liveness?

#### **Himanshu:**

A container temporarily overloaded and unable to handle new requests right now but still fundamentally healthy and running correctly.

It should fail readiness so traffic stops flowing to it during that overload. It should absolutely not fail liveness since restarting it would not fix the overload and would just add unnecessary further disruption.

#### **Interviewer:**

What would go wrong if you mistakenly used the same check for both probes?

#### **Himanshu:**

- A temporary overload correctly detected by that shared check would trigger an unnecessary restart
- That restart does nothing to fix the actual underlying overload since the container was never broken to begin with
- It can even make the overload measurably worse since a fresh restarting container temporarily has zero capacity at all

#### **Interviewer:**

How would you design these two checks differently to avoid that specific problem?

#### **Himanshu:**

A liveness check should verify something fundamental. Is the process still able to respond at all in some basic minimal sense.

A readiness check can be considerably more thorough. It can verify real dependencies like a database connection since a temporary readiness failure has a much less severe consequence than an unwanted restart would.

#### **Interviewer:**

Have you had to fix a real service where liveness and readiness were incorrectly configured the same way?

#### **Himanshu:**

Yes a service used the identical health check endpoint for both probes and that endpoint checked several downstream dependencies.

Whenever one specific downstream dependency had a brief hiccup the service would get restarted unnecessarily. That made a temporary downstream issue considerably worse instead of just gracefully riding it out.

Separating the two checks. A minimal liveness check and a more thorough readiness check. Fixed that unnecessary restart behavior completely.
