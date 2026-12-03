# What is the difference between Network Watcher's IP flow verify and NSG flow logs

*Azure › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-network-watchers-ip-flow-verify-and-nsg-flow-logs

#### **Interviewer:**

What is the difference between Network Watcher's IP flow verify and NSG flow logs?

#### **Himanshu:**

IP flow verify tests a specific hypothetical traffic flow immediately telling you whether it would be allowed or denied.

NSG flow logs record actual historical traffic flows over time giving a broader picture of real traffic patterns rather than a single point in time check.

#### **Interviewer:**

Why would you use IP flow verify for a specific investigation rather than searching through the broader NSG flow logs?

#### **Himanshu:**

- IP flow verify gives an immediate direct answer for one specific traffic scenario being investigated
- Searching through flow logs for that same specific scenario would take longer and require more manual filtering
- That speed makes IP flow verify ideal for quickly confirming or ruling out a specific suspected blocking rule

#### **Interviewer:**

What kind of investigation would specifically require NSG flow logs rather than the quicker IP flow verify tool?

#### **Himanshu:**

Understanding broader traffic patterns over time like identifying unusual or unexpected traffic requires the historical data flow logs provide.

IP flow verify only answers a single specific hypothetical scenario rather than revealing patterns across real historical traffic.

#### **Interviewer:**

Would you enable NSG flow logs proactively or only turn them on after a connectivity problem has already occurred?

#### **Himanshu:**

Proactively enabling them on critical NSGs means the data is already available the moment a problem needs investigating.

Turning them on reactively after a problem starts means losing visibility into exactly what happened before that point.

#### **Interviewer:**

Have you used both IP flow verify and NSG flow logs together to fully investigate a real connectivity or security concern?

#### **Himanshu:**

Yes IP flow verify quickly confirmed a specific rule was blocking traffic while flow logs later revealed the broader pattern of that same traffic over time.

Combining both tools gave both an immediate answer and the broader historical context needed to fully understand the situation.

It was a clear example of how these two tools complement each other rather than one making the other unnecessary.
