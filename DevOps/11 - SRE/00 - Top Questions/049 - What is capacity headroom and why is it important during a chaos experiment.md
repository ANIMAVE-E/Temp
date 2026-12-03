# What is capacity headroom and why is it important during a chaos experiment

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-capacity-headroom-and-why-is-it-important-during-a-chaos-experiment

#### **Interviewer:**

What is capacity headroom and why is it important during a chaos experiment?

#### **Himanshu:**

Capacity headroom is the spare capacity a system has beyond what current load requires at any given moment.

It matters during a chaos experiment because remaining components need enough headroom to absorb the load shifted from the failed one.

#### **Interviewer:**

Why would insufficient headroom turn a controlled chaos experiment into an unplanned real incident?

#### **Himanshu:**

- Failing a component shifts its load onto the remaining capacity in the system
- Without spare headroom the remaining components can become overloaded themselves
- That secondary overload can cascade into a wider outage the experiment never intended to cause

#### **Interviewer:**

How would you check that a system has enough headroom before running a chaos experiment on it?

#### **Himanshu:**

Review current utilization metrics and confirm the remaining capacity can absorb the failed component's typical load.

If headroom looks thin it is safer to scale up temporarily before running the experiment at all.

#### **Interviewer:**

Would you say headroom requirements differ for a production chaos experiment versus one in staging?

#### **Himanshu:**

Yes production experiments need a much larger safety margin since real user traffic is directly at stake.

Staging experiments can tolerate tighter headroom since the consequences of running short are far less severe.

#### **Interviewer:**

Have you had a chaos experiment nearly go wrong because of insufficient capacity headroom?

#### **Himanshu:**

Yes an experiment killed one of only two replicas and the remaining one nearly hit its resource limits under the shifted load.

We aborted just before it tipped into a real outage and added a third replica before ever attempting that experiment again.

It was a close call that reinforced how seriously headroom needs to be checked before any failure injection.
