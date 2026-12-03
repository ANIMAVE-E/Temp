# How would you debug why an NSG is blocking expected traffic

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-how-would-you-debug-why-an-nsg-is-blocking-expected-traffic

#### **Interviewer:**

How would you debug why an NSG is blocking expected traffic?

#### **Himanshu:**

Use the effective security rules view to see the combined result of every NSG rule applying to that specific network interface.

That combined view reveals exactly which rule is responsible for the block rather than manually reviewing each individual NSG separately.

#### **Interviewer:**

Why does checking effective rules matter more than reviewing individual NSGs one at a time when multiple NSGs might apply?

#### **Himanshu:**

- Both subnet and interface level NSGs can apply simultaneously to the same piece of traffic
- Reviewing each individually risks missing how they combine to produce the actual final blocking behavior
- The effective rules view directly shows that combined outcome without requiring manual mental reconstruction

#### **Interviewer:**

What would you check if the effective rules view showed the traffic should be allowed but it was still being blocked?

#### **Himanshu:**

Verify the traffic is truly reaching that network interface at all since routing or a different resource might be the real blocker.

That check rules out an NSG explanation entirely and redirects the investigation toward routing or another layer instead.

#### **Interviewer:**

Would you use Network Watcher's connection troubleshoot tool as part of this NSG debugging process?

#### **Himanshu:**

Yes Network Watcher can directly test connectivity between two points and pinpoint exactly which specific rule is blocking traffic.

That direct testing capability often resolves the investigation faster than manually reasoning through effective rules alone.

#### **Interviewer:**

Have you used the effective security rules view or Network Watcher to debug a real NSG blocking issue in production?

#### **Himanshu:**

Yes a service could not reach a dependency and the effective rules view immediately revealed a subnet level NSG rule blocking that specific traffic.

The interface level NSG alone had looked correct which was why the block had initially been confusing before checking the combined effective view.

That investigation reinforced why the effective rules view should be an early step whenever multiple NSGs might be involved in a block.
