# What is the difference between deallocate and delete eviction policies for Spot VMs

*Azure › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-deallocate-and-delete-eviction-policies-for-spot-vms

#### **Interviewer:**

What is the difference between deallocate and delete eviction policies for Spot VMs?

#### **Himanshu:**

Deallocate stops the VM but preserves its disk allowing a potential future restart on new capacity.

Delete removes the VM entirely along with its resources rather than preserving anything for a later restart.

#### **Interviewer:**

Why would a workload choose delete over deallocate given that deallocate preserves more state for potential recovery?

#### **Himanshu:**

- Delete avoids paying for a preserved disk sitting idle after an eviction event
- Some fully stateless workloads gain nothing from preserving disk state since they can simply relaunch fresh
- That cost saving matters for workloads that never rely on the preserved disk state anyway

#### **Interviewer:**

What kind of workload would specifically benefit from choosing deallocate rather than delete after an eviction?

#### **Himanshu:**

A workload with meaningful local state that benefits from a potential quick restart on the same preserved disk favors deallocate.

That preserved state lets the workload resume more quickly than a fully stateless workload that would rebuild everything from scratch.

#### **Interviewer:**

Would you say the right eviction policy choice depends more on workload statefulness or on cost sensitivity?

#### **Himanshu:**

Both matter together since a stateful workload benefits from deallocate while a highly cost sensitive stateless one favors delete instead.

Understanding the workload's actual characteristics is essential before choosing between these two meaningfully different eviction behaviors.

#### **Interviewer:**

Have you chosen between deallocate and delete eviction policies for a real Spot VM workload based on its actual statefulness?

#### **Himanshu:**

Yes a stateful batch processing workload used deallocate to potentially resume quickly on the same disk after a reclamation event.

A separate fully stateless rendering workload on the same team used delete since preserving disk state provided no real benefit for it.

Both choices reflected matching the eviction policy to each workload's actual statefulness rather than defaulting to one option universally.
