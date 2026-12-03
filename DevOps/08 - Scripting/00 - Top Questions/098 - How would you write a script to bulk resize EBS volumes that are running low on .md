# How would you write a script to bulk resize EBS volumes that are running low on space

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-bulk-resize-ebs-volumes-that-are-running-low-on-space

#### **Interviewer:**

How would you write a script to bulk resize EBS volumes that are running low on space?

#### **Himanshu:**

Checking disk usage metrics for each volume and identifying those crossing a defined low space threshold.

Resizing each matching volume through the API then confirming the underlying filesystem recognizes the new size.

#### **Interviewer:**

Why would you need to confirm the filesystem recognizes the new size rather than just trusting the volume resize succeeded?

#### **Himanshu:**

- A volume level resize does not automatically expand the actual filesystem sitting on top of it
- Without that filesystem expansion step the extra space would not be usable
- Confirming both steps completed avoids a resize that looks successful but is not usable

#### **Interviewer:**

Would you resize every low space volume by the same fixed amount or calculate a appropriate size per volume?

#### **Himanshu:**

Calculating a size based on each volume's actual current usage trend gives a more appropriate result than a fixed blanket amount.

A fixed amount risks either resizing too little for a fast growing volume or too much for one barely over the threshold.

#### **Interviewer:**

What would you do if resizing a volume failed partway through the process?

#### **Himanshu:**

Logging that specific failure clearly and alerting the team rather than assuming the operation completed successfully.

A partial failure here could leave a volume in an inconsistent state that needs actual manual attention to resolve.

#### **Interviewer:**

Have you built and run this kind of bulk resize script against real volumes running low on space?

#### **Himanshu:**

Yes a scheduled script monitored volume usage and automatically resized anything crossing eighty five percent utilization.

It prevented several volumes from running completely out of space before anyone had manually noticed the trend.

That proactive resizing avoided what would have otherwise become real service disruptions from full disks.
