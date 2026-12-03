# What is the difference between anycast IP routing and DNS based routing for global traffic

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-anycast-ip-routing-and-dns-based-routing-for-global-traffic

#### **Interviewer:**

What is the difference between anycast IP routing and DNS based routing for global traffic?

#### **Himanshu:**

Anycast routing advertises the same IP address from multiple locations letting the network route to the nearest one automatically.

DNS based routing resolves a domain name to different IP addresses depending on the client's location or a configured routing policy.

#### **Interviewer:**

Why would anycast routing generally react faster to a regional outage compared to DNS based routing?

#### **Himanshu:**

- Anycast routing decisions happen at the network layer without any client side caching delay
- DNS based routing depends on DNS record time to live values that can delay how quickly clients pick up a change
- That difference in propagation speed matters significantly during a fast moving regional failure event

#### **Interviewer:**

What would cause DNS based routing to sometimes fail to reroute traffic quickly enough during a real outage?

#### **Himanshu:**

Clients or resolvers caching the old DNS record for its full time to live continue directing traffic to the now unhealthy endpoint.

That caching delay is a fundamental limitation of DNS as a routing mechanism that anycast does not share at all.

#### **Interviewer:**

Would you say anycast routing is always the better choice given its faster failover characteristics?

#### **Himanshu:**

Not necessarily DNS based routing is often simpler to set up and sufficient for workloads where that failover speed does not matter as much.

Anycast's added infrastructure complexity should be justified by a real need for that faster failover response.

#### **Interviewer:**

Have you compared anycast and DNS based routing for a real workload and seen the failover speed difference matter in practice?

#### **Himanshu:**

Yes a service using DNS based failover experienced a noticeable delay before clients fully shifted away from a failed region.

Migrating that specific service to an anycast based routing approach eliminated that delay during subsequent regional failure tests.

That comparison made the failover speed difference concrete rather than just a theoretical distinction between the two approaches.
