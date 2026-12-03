# What is Traffic Manager and how does it differ from Front Door

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-traffic-manager-and-how-does-it-differ-from-front-door

#### **Interviewer:**

What is Traffic Manager and how does it differ from Front Door?

#### **Himanshu:**

Traffic Manager is a DNS based traffic routing service directing clients to different endpoints based on defined routing policies.

Front Door operates at the application layer with actual traffic proxying while Traffic Manager only resolves DNS and never touches the traffic itself.

#### **Interviewer:**

Why does this DNS versus proxy distinction matter so much for how quickly each service can react to a backend failure?

#### **Himanshu:**

- DNS based routing depends on clients respecting record time to live values before picking up a change
- Front Door's proxy based approach reacts to failures immediately without waiting on DNS propagation delay
- That difference in failover speed is a meaningful practical consideration when choosing between the two

#### **Interviewer:**

What advantage would Traffic Manager's simpler DNS based approach offer that Front Door's proxy model does not naturally provide?

#### **Himanshu:**

Traffic Manager works with non HTTP protocols since it only handles DNS resolution rather than proxying application layer traffic.

Front Door being HTTP focused means Traffic Manager remains relevant for routing traffic types Front Door was never designed to handle.

#### **Interviewer:**

Would you recommend Front Door over Traffic Manager for every new project given its faster failover capability?

#### **Himanshu:**

Not necessarily Traffic Manager remains the right choice for non HTTP workloads or scenarios where DNS based routing is truly sufficient.

The right choice depends on protocol needs and how critical fast failover speed truly is for that specific application.

#### **Interviewer:**

Have you chosen between Traffic Manager and Front Door for a real workload based on protocol requirements or failover speed needs?

#### **Himanshu:**

Yes a non HTTP workload had no choice but Traffic Manager since Front Door's proxy model does not support that specific protocol at all.

A separate HTTP based critical service chose Front Door specifically for its faster failover given how important quick recovery was for that service.

Both choices reflected matching the tool to real protocol and failover requirements rather than defaulting to whichever service was more familiar.
