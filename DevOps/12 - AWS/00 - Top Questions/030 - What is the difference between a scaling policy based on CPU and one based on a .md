# What is the difference between a scaling policy based on CPU and one based on a custom CloudWatch metric

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-a-scaling-policy-based-on-cpu-and-one-based-on-a-custom-cloudwatch-metric

#### **Interviewer:**

What is the difference between a scaling policy based on CPU and one based on a custom CloudWatch metric?

#### **Himanshu:**

A CPU based policy reacts to a built in standard metric while a custom metric policy reacts to something specific to the application.

The custom option lets scaling reflect a signal that truly matters for that particular workload's real bottleneck.

#### **Interviewer:**

Why might the standard built in CPU metric fail to capture what truly matters for a specific application's scaling needs?

#### **Himanshu:**

- CPU usage does not always correlate with a service's real user facing performance
- A queue depth or request latency custom metric often reflects true pressure far more directly
- Relying only on CPU can mean scaling reacts to the wrong signal entirely

#### **Interviewer:**

What would be involved in setting up a custom CloudWatch metric to drive an Auto Scaling policy?

#### **Himanshu:**

The application needs to publish the relevant metric to CloudWatch which the scaling policy then monitors directly.

That extra instrumentation work pays off when the resulting metric truly reflects the workload's real scaling need.

#### **Interviewer:**

Would you ever combine both a CPU based policy and a custom metric policy on the same Auto Scaling Group?

#### **Himanshu:**

Yes combining multiple policies lets the group scale on whichever signal indicates pressure first for extra safety.

That layered approach provides a broader safety net than relying on a single metric alone.

#### **Interviewer:**

Have you implemented a custom CloudWatch metric scaling policy that outperformed a standard CPU based approach?

#### **Himanshu:**

Yes a messaging service scaled on CPU but message backlog kept growing even while CPU stayed comfortably low.

Switching to a custom backlog depth metric finally gave scaling decisions that matched the service's real processing pressure.

That change resolved a recurring pattern of backlog buildup the CPU based policy had never caught.
