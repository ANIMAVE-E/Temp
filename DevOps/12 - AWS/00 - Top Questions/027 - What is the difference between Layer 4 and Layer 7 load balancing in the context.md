# What is the difference between Layer 4 and Layer 7 load balancing in the context of NLB and ALB

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-layer-4-and-layer-7-load-balancing-in-the-context-of-nlb-and-alb

#### **Interviewer:**

What is the difference between Layer 4 and Layer 7 load balancing in the context of NLB and ALB?

#### **Himanshu:**

Layer 4 routes based on network information like IP and port without inspecting the actual content of the traffic.

Layer 7 inspects the actual application content like HTTP headers and paths to make smarter routing decisions.

#### **Interviewer:**

Why does inspecting application content at Layer 7 enable capabilities Layer 4 simply cannot provide?

#### **Himanshu:**

- Layer 4 has no visibility into HTTP paths headers or cookies to route requests intelligently
- Layer 7 can route different URL paths to entirely different backend services based on content
- That content awareness enables features like path based routing that Layer 4 architecturally cannot support

#### **Interviewer:**

What is the tradeoff of that added Layer 7 intelligence compared to the simpler Layer 4 approach?

#### **Himanshu:**

Inspecting content adds processing overhead and latency that a pure Layer 4 approach avoids entirely.

For workloads that do not need content based routing that extra overhead provides no real benefit.

#### **Interviewer:**

Could you give a concrete example of a routing decision only possible at Layer 7?

#### **Himanshu:**

Routing requests to different backend services based on whether the URL path starts with api or static content.

A Layer 4 load balancer has no way to make that kind of content based distinction at all.

#### **Interviewer:**

Have you chosen Layer 7 routing specifically because a workload needed that kind of content aware decision?

#### **Himanshu:**

Yes an application needed different backend services for its API traffic versus its static asset traffic on the same domain.

ALB's path based routing handled that split cleanly in a way a Layer 4 load balancer simply could not have supported.

It was a clear case where the Layer 7 capability was not optional but the actual requirement driving the choice.
