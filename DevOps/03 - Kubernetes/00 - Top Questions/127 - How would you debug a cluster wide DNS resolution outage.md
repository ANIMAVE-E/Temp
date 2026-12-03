# How would you debug a cluster wide DNS resolution outage

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-would-you-debug-a-cluster-wide-dns-resolution-outage

#### **Interviewer:**

How would you debug a cluster wide DNS resolution outage?

#### **Himanshu:**

Start by checking whether CoreDNS Pods themselves are healthy and running.

If CoreDNS is down or crash looping that alone explains every Pod across the cluster suddenly failing to resolve internal names.

#### **Interviewer:**

If CoreDNS Pods look healthy but resolution still is not working what would you check next?

#### **Himanshu:**

- Whether CoreDNS itself is reachable from a test Pod using its Service IP
- Whether the CoreDNS Service's Endpoints are populated correctly
- Whether a recent NetworkPolicy change accidentally blocked traffic to CoreDNS

#### **Interviewer:**

Why would a recent NetworkPolicy change be a common real cause of a sudden DNS outage?

#### **Himanshu:**

Because a default deny policy rolled out without an explicit exception for DNS traffic will silently block every Pod's ability to reach CoreDNS.

This is exactly the kind of mistake that looks like a DNS problem on the surface but is a networking policy problem underneath.

#### **Interviewer:**

What would you check if CoreDNS is healthy reachable and correctly configured but resolution is still somehow inconsistent?

#### **Himanshu:**

Whether CoreDNS itself is under resource pressure and struggling to keep up with query volume during periods of high load.

Checking its own CPU and memory usage alongside its logs for any signs of throttling or dropped queries would be the next place to look.

#### **Interviewer:**

Have you debugged a real cluster wide DNS outage down to its actual root cause?

#### **Himanshu:**

Yes a default deny NetworkPolicy rollout across several namespaces caused a sudden cluster wide DNS resolution failure almost immediately.

CoreDNS itself was completely healthy the entire time. It was simply unreachable because nobody had added an explicit egress rule allowing DNS traffic through the new policy.

Adding that DNS exception to the policy resolved it within minutes and it became a mandatory checklist item for every future NetworkPolicy rollout after that incident.
