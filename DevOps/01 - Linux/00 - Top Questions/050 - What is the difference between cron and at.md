# What is the difference between cron and at

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-cron-and-at

#### **Interviewer:**

Cron versus at and what is the actual split there?

#### **Himanshu:**

Cron is for recurring jobs and ones that run on a repeating schedule.

At is for something one time only and run this once at a specific point and that is it and it never repeats.

#### **Interviewer:**

When would you reach for at instead of cron?

#### **Himanshu:**

Something like scheduling a one off restart during a maintenance window.

It is not worth writing a permanent cron entry for that. Since it is a single event and not a recurring need.

At lets you queue it up and walk away and without leaving a leftover schedule entry behind afterward.

#### **Interviewer:**

How do you check what jobs are currently queued with at?

#### **Himanshu:**

Atq shows the list of pending jobs.

Atrm followed by a job number removes one. If you change your mind before it runs.

#### **Interviewer:**

Is at commonly used in production environments or is it more of a niche tool?

#### **Himanshu:**

Honestly. It is fairly niche in modern production work.

Most one time scheduled actions today get handled through deployment tooling or through a scheduling feature built into whatever orchestration platform is already in use and rather than raw at commands on a single server.

It still shows up in smaller setups and it is useful to know for things like personal scripting or quick one off tasks on a single machine.
