# How do you find which process is using the most memory

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-find-which-process-is-using-the-most-memory

#### **Interviewer:**

How would you find the process eating the most memory on a server?

#### **Himanshu:**

Top and sorted by memory and press shift M to switch the sort order.

That puts the biggest memory consumer right at the top of the list.

#### **Interviewer:**

Is there a quick command line way to do that instead of using top?

#### **Himanshu:**

Ps aux --sort=-%mem.

That gives a quick list with the top offenders right at the beginning of the output. This is easy to pipe into head if you only want the top few.

#### **Interviewer:**

How would you check memory usage for one specific process by name?

#### **Himanshu:**

Ps aux | grep processname narrows it down quickly.

Or grab the PID first and then use something like lsof or a more detailed inspection tool if you need a full per process breakdown of memory usage.

#### **Interviewer:**

Is memory usage shown by ps always completely accurate?

#### **Himanshu:**

Mostly. But a couple of things can trip people up.

Shared memory can get counted in more than one process at once. So simply adding up several processes can overstate the actual total usage.

For an accurate system wide total and I would trust the free command over manually summing individual ps numbers.

#### **Interviewer:**

If you found one process consistently using far more memory than expected and what would your next step be?

#### **Himanshu:**

Check if that memory usage is stable or if it is climbing over time.

A stable high number might just be normal for that workload and a large cache for example.

A number that keeps climbing steadily and never comes back down is the real warning sign and that is when I would start looking into it as a potential memory leak rather than just expected behavior.
