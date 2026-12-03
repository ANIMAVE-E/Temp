# How do you check system load average and interpret the numbers

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-check-system-load-average-and-interpret-the-numbers

#### **Interviewer:**

How do you read load average and say something like 2.5 and 1.8 and 1.2?

#### **Himanshu:**

Those are averages over three separate time windows.

- 1 minute
- 5 minutes
- 15 minutes

Roughly and that number represents how many processes were wanting CPU time at once and averaged over each window.

#### **Interviewer:**

How do you know if that number is bad or not?

#### **Himanshu:**

You always check it relative to how many CPU cores the machine has.

On a 4 core machine and a load of 4 means the CPU is fully used. But not necessarily overloaded.

A load of 8 on that same machine means processes are waiting in line for CPU time.

#### **Interviewer:**

What would you learn by comparing those three different time windows against each other?

#### **Himanshu:**

Comparing them tells you the trend.

If the 1 minute number is way higher than the 15 minute number and load just spiked recently and might already be settling back down.

If all three numbers are climbing together and that points at a sustained problem and not just a brief blip that will resolve on its own.

#### **Interviewer:**

Where do you see this number and day to day?

#### **Himanshu:**

Uptime is the quickest way and it shows all three numbers right there in one short line.

Top also shows the same numbers at the very top of its output and alongside everything else it displays.

#### **Interviewer:**

Can load average be high even if CPU usage itself looks low? What would that mean?

#### **Himanshu:**

Yes. That is a really important distinction people often miss.

Load average includes processes waiting on I O and like disk access and not just processes waiting on CPU time.

A high load average alongside low CPU usage often points at a disk bottleneck instead and processes stuck waiting for storage rather than competing for the processor.
