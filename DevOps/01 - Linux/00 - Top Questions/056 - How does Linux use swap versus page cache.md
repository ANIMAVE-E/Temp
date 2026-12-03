# How does Linux use swap versus page cache

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-does-linux-use-swap-versus-page-cache

#### **Interviewer:**

How does swap differ from page cache?

#### **Himanshu:**

Page cache holds file data that Linux has recently read from disk. So it does not have to read it again from disk next time.

It gets freed instantly the moment a program needs that memory for something else.

Swap holds actual process memory that has been pushed out of RAM because things got tight.

#### **Interviewer:**

How is getting data back from swap different from getting it from page cache?

#### **Himanshu:**

Getting it back from swap means reading from disk. This is slow.

Page cache being reclaimed does not lose any data at all. Since it is just a copy of something already safely stored on disk.

Swap is holding actual working memory that has nowhere else to live. This makes it fundamentally different in both cost and risk.

#### **Interviewer:**

Why does that difference matter when reading output from the free command?

#### **Himanshu:**

Because high cache usage looks alarming at first glance. But it is not a problem.

It is instantly reclaimable the moment something else needs that memory.

High swap usage is the number that deserves attention. Since that reflects memory pressure the system is dealing with.

#### **Interviewer:**

Can you tune how aggressively Linux decides to swap?

#### **Himanshu:**

Yes. The swappiness setting controls that and a value from 0 to 100.

Lower values make the kernel prefer keeping things in RAM for longer before reaching for swap.

Databases often want a lower swappiness value specifically. Since even a small amount of swapping can noticeably hurt their performance.

#### **Interviewer:**

What would you watch to decide if swappiness needs adjusting on a particular server?

#### **Himanshu:**

I would watch swap usage patterns over time and alongside actual application performance.

If swap activity is high even while there still seems to be free memory available and that often points at swappiness being too aggressive for that particular workload and tuning it down usually helps.
