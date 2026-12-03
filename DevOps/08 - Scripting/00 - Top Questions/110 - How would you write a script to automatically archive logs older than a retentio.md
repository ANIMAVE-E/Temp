# How would you write a script to automatically archive logs older than a retention period

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-automatically-archive-logs-older-than-a-retention-period

#### **Interviewer:**

How would you write a script to automatically archive logs older than a retention period?

#### **Himanshu:**

Listing log files or objects and checking each against the actual defined retention threshold based on their age.

Moving anything past that threshold to cheaper long term storage rather than deleting it outright immediately.

#### **Interviewer:**

Why would you archive to cheaper storage rather than simply deleting logs once they cross the retention threshold?

#### **Himanshu:**

- A compliance or investigation need could still require access to older logs occasionally
- Archiving to cheaper storage balances real cost savings against keeping the data available
- Outright deletion removes any option to recover that data if it were ever needed later

#### **Interviewer:**

Would you eventually delete archived logs after some further extended period or keep them indefinitely?

#### **Himanshu:**

Eventually deleting them after a defined extended retention period balances long term storage cost against actual compliance needs.

Keeping everything indefinitely accumulates unnecessary cost for data that realistically will never be accessed again.

#### **Interviewer:**

What would you verify before deleting an archived log that has crossed its final extended retention period?

#### **Himanshu:**

Confirming no active legal hold or investigation requires retaining that specific data before allowing deletion.

That check prevents accidentally deleting something that despite its age is still required to be retained.

#### **Interviewer:**

Have you built and run this kind of log archiving script and did it balance cost and compliance well?

#### **Himanshu:**

Yes a scheduled script moved logs older than thirty days into cheaper archival storage automatically.

That archiving significantly reduced our storage costs while still keeping older logs accessible if needed.

After a further extended retention period those archived logs were automatically deleted unless flagged by an active legal hold.
