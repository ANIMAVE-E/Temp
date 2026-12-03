# What is Azure Spot VM eviction policy and how would you design for it

*Azure › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-spot-vm-eviction-policy-and-how-would-you-design-for-it

#### **Interviewer:**

What is Azure Spot VM eviction policy and how would you design for it?

#### **Himanshu:**

Eviction policy determines what happens to a Spot VM when Azure reclaims its capacity either deallocating or deleting the instance.

You would design for it by making the workload checkpoint progress regularly and handle interruption as a routine expected event.

#### **Interviewer:**

Why does understanding the specific eviction policy chosen matter for how an application should handle a Spot VM reclamation event?

#### **Himanshu:**

- A deallocate policy preserves the VM's disk letting it potentially restart later while delete removes it entirely
- That difference affects whether an application can expect to resume from local disk state after eviction
- Designing around the wrong assumption about eviction behavior risks losing data unexpectedly

#### **Interviewer:**

How would an application detect and react to an eviction notice before the reclamation happens?

#### **Himanshu:**

Polling the instance metadata service reveals an eviction notice appearing shortly before the actual reclamation happens.

An application checking that endpoint regularly can trigger its own graceful shutdown or checkpoint logic in response.

#### **Interviewer:**

Would you design every workload to tolerate Spot VM eviction or reserve Spot capacity for specific fault tolerant workloads only?

#### **Himanshu:**

Reserve Spot specifically for workloads truly designed to tolerate interruption rather than assuming every workload can handle it safely.

A stateful workload without proper eviction handling risks real data loss if placed on Spot capacity without that deliberate design.

#### **Interviewer:**

Have you designed a workload specifically to handle Spot VM eviction gracefully and captured meaningful savings from it?

#### **Himanshu:**

Yes a batch processing job was redesigned to checkpoint progress regularly so an eviction never lost significant completed work.

That redesign let the team run the entire job on Spot capacity and captured savings far beyond what standard pricing would have allowed.

It was a clear example of designing for interruption tolerance specifically to unlock Spot's meaningful cost advantage.
