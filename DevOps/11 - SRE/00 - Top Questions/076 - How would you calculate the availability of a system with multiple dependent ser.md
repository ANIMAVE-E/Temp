# How would you calculate the availability of a system with multiple dependent services

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-calculate-the-availability-of-a-system-with-multiple-dependent-services

#### **Interviewer:**

How would you calculate the availability of a system with multiple dependent services?

#### **Himanshu:**

Multiply the individual availability of each service in the critical dependency chain together for the combined result.

A system depending on three services each at ninety nine point nine percent ends up below any single one of them alone.

#### **Interviewer:**

Why does combining dependent services always push the overall availability lower rather than staying the same or improving?

#### **Himanshu:**

- Every additional dependency introduces one more independent chance for something to fail
- Multiplying probabilities below one hundred percent together always produces a smaller combined number
- More dependencies in a hard chain mean more total points of possible failure

#### **Interviewer:**

What would you do if this calculation shows a system's theoretical availability is lower than its target SLO?

#### **Himanshu:**

Either improve individual dependency availability or redesign the architecture to remove hard dependencies where possible.

Sometimes a fallback path that removes a dependency from the critical chain entirely is the more practical fix.

#### **Interviewer:**

Does this multiplication rule apply the same way to dependencies running in parallel as redundant options?

#### **Himanshu:**

No parallel redundant dependencies improve combined availability rather than reducing it the way serial ones do.

That distinction between serial and parallel dependency structure is central to designing for higher availability.

#### **Interviewer:**

Have you used this calculation to convince a team their architecture could never meet its stated SLO?

#### **Himanshu:**

Yes multiplying out five serial dependencies showed a theoretical ceiling well below the SLO the team had promised.

That math forced a redesign that removed two dependencies from the critical path and finally made the target achievable.

It was a concrete example of how simple math can expose an architectural problem no amount of tuning would fix.
