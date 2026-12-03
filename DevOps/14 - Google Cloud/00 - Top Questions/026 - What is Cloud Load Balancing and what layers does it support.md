# What is Cloud Load Balancing and what layers does it support

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-cloud-load-balancing-and-what-layers-does-it-support

#### **Interviewer:**

What is Cloud Load Balancing and what layers does it support?

#### **Himanshu:**

Cloud Load Balancing is GCP's fully managed load balancing service supporting both Layer 4 network level and Layer 7 application level traffic.

It offers multiple load balancer types each optimized for a specific combination of protocol scope and layer of operation.

#### **Interviewer:**

Why does offering multiple load balancer types matter rather than having one single general purpose option?

#### **Himanshu:**

- Layer 4 and Layer 7 traffic have fundamentally different routing and inspection needs
- Global and regional scope also serve distinctly different architectural requirements
- Matching the right load balancer type to a workload's actual needs avoids unnecessary overhead or missing capability

#### **Interviewer:**

What kind of workload would specifically benefit from Layer 7 capability rather than a simpler Layer 4 approach?

#### **Himanshu:**

A web application needing path based routing or SSL termination benefits from Layer 7's content aware routing capability.

Layer 4 has no visibility into HTTP content so it cannot make that kind of content based routing decision at all.

#### **Interviewer:**

Would you default to the most feature rich load balancer type for every workload regardless of its actual needs?

#### **Himanshu:**

No matching the load balancer type to the workload's real requirements avoids unnecessary cost and complexity for simpler needs.

A workload needing only raw Layer 4 throughput gets no real benefit from the added overhead of Layer 7 features.

#### **Interviewer:**

Have you chosen a specific Cloud Load Balancing type for a real workload based on its actual layer and scope requirements?

#### **Himanshu:**

Yes a globally distributed web application needed Layer 7 content aware routing across multiple regions which pointed clearly toward a global HTTP load balancer.

A separate internal Layer 4 workload within one region used a simpler regional network load balancer given its more modest requirements.

Both choices reflected matching the load balancer type to the real workload characteristics rather than defaulting to one option universally.
