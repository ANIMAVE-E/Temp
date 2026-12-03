# What is the difference between HEALTHCHECK and an external monitoring probe

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-healthcheck-and-an-external-monitoring-probe

#### **Interviewer:**

What is the difference between Docker's built in HEALTHCHECK and an external monitoring probe?

#### **Himanshu:**

HEALTHCHECK runs from inside the container's own context checked by the Docker daemon on the same host.

Its result feeds directly into container level state and orchestration decisions.

An external monitoring probe checks the service from outside over the network the same way a real client would.

Its result typically feeds into alerting and dashboards not container lifecycle decisions.

#### **Interviewer:**

Why would you want both rather than relying on just one or the other?

#### **Himanshu:**

They catch different classes of problems from different vantage points.

A HEALTHCHECK can confirm the process itself is internally healthy even while something entirely outside the container is still preventing real users from reaching it at all.

An external probe would catch that immediately but an internal HEALTHCHECK would never see it.

#### **Interviewer:**

Can you give a concrete example of a failure that an external probe would catch but an internal HEALTHCHECK would completely miss?

#### **Himanshu:**

A security group or firewall rule blocking inbound traffic to a container's port is a good example.

The application inside is perfectly healthy from HEALTHCHECK's internal point of view.

No external traffic can reach it at all. Real users see nothing but timeouts.

#### **Interviewer:**

Does that mean external probes are strictly more valuable and internal HEALTHCHECK is somewhat redundant?

#### **Himanshu:**

Not redundant. They serve different purposes at different points in the response pipeline.

HEALTHCHECK feeds fast local automated decisions like an orchestrator restarting one specific bad instance within seconds.

An external probe is what validates the full end to end path a real user takes.

#### **Interviewer:**

Have you caught a real production issue specifically because you had both layers in place?

#### **Himanshu:**

Yes. An external probe started failing while every individual container's internal HEALTHCHECK kept reporting perfectly healthy the entire time.

That specific mismatch pointed us directly at the load balancer configuration rather than the application itself.

Having both signals available side by side made diagnosing that particular incident dramatically faster than either one alone.
