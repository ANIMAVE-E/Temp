# What if load balancer becomes bottleneck?

*HLD › Scalability*

Difficulty: **Hard** · Read: 10 min · Tags: load-balancer, anycast, dsr

> L4 vs L7 LB, horizontal scaling of LBs, anycast routing, and DSR for high-throughput.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-load-balancer-bottleneck

#### **Interviewer:**

What if the load balancer itself becomes a bottleneck?

#### **Himanshu:**

A load balancer spreads incoming traffic across many servers, but it is also a component with its own limits on connections, bandwidth, and CPU. If all traffic flows through a single load balancer and it runs out of capacity, it becomes the bottleneck and a single point of failure, even though the servers behind it still have room.

When the load balancer is saturated we see:

- new connections are dropped or delayed
- latency rises for every request
- healthy backend servers sit underused because traffic cannot reach them
- if that one load balancer fails, the whole service goes down

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine a huge stadium with thousands of seats but only one entrance gate. No matter how many seats are free inside, everyone has to squeeze through that single gate, so a long queue forms outside. The gate, not the seating, is the limit.

The load balancer is that single gate and the servers are the seats. If the gate cannot let people in fast enough, the spare capacity inside does not help.

#### **Interviewer:**

How do you stop the load balancer from becoming the bottleneck?

#### **Himanshu:**

- run multiple load balancers instead of one, and put DNS based balancing in front of them
- use several IP addresses for the same hostname so clients spread across many entry points
- scale the load balancer tier horizontally and let it auto scale with traffic
- use layer 4 balancing for raw throughput and layer 7 only where you need smart routing
- offload heavy work like TLS termination so the balancer spends less effort per request

#### **Interviewer:**

How does DNS help here?

#### **Himanshu:**

DNS can hand out different load balancer addresses to different clients, which spreads traffic before it even reaches a balancer. Combined with anycast, users are also routed to the nearest entry point. This turns one gate into many gates across regions, so no single balancer carries all the load.

#### **Interviewer:**

What about availability, not just capacity?

#### **Himanshu:**

A single load balancer is also a single point of failure, so I would always run at least two in an active active or active passive setup with health checks and automatic failover. If one dies, traffic shifts to the others without taking the service down.

#### **Interviewer:**

How do you detect it?

#### **Himanshu:**

- monitor connections per second and active connections against the balancer limit
- watch balancer CPU, memory, and bandwidth usage
- track the latency added at the balancer layer
- alert when any single balancer approaches its capacity

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

A load balancer can become a bottleneck and a single point of failure if all traffic funnels through one instance at its capacity limit.

To avoid it I would:

- run multiple balancers and spread traffic with DNS and anycast
- scale the balancer tier horizontally and auto scale it
- offload expensive work like TLS termination
- always run redundant balancers with health checks and failover
- monitor connections and bandwidth to act before saturation

The key idea is that the thing distributing the load must itself be distributed and redundant.
