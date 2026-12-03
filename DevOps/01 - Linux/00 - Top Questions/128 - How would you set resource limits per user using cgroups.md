# How would you set resource limits per user using cgroups

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-would-you-set-resource-limits-per-user-using-cgroups

#### **Interviewer:**

How would you set resource limits per user using cgroups?

#### **Himanshu:**

On a modern systemd based distro the cleanest way is through systemd's own cgroup integration rather than managing raw cgroup files by hand.

Systemd creates a slice for every logged in user automatically and you can set resource limits directly on that slice.

#### **Interviewer:**

Can you walk through doing that with systemd?

#### **Himanshu:**

Systemctl set-property against a user slice with MemoryMax and CPUQuota applies a memory ceiling and CPU quota to that specific user's slice.

Every process that user starts directly or indirectly gets placed under that slice so the limit applies to their entire session as a whole.

#### **Interviewer:**

Why would you want to limit resources per user rather than per individual process?

#### **Himanshu:**

On a shared server a per process limit does not stop one user from running many processes each individually under the limit but collectively consuming everything.

A per user slice limit caps their total footprint no matter how they choose to split their work across processes.

#### **Interviewer:**

What if you are not on a systemd based system or need finer control than the slice level default gives you?

#### **Himanshu:**

You can work with cgroups directly under sys fs cgroup creating a cgroup and adding process IDs to its cgroup.procs file.

- Memory.max controls the memory ceiling for the cgroup
- Cpu.max controls CPU quota as a fraction of a period
- Pids.max limits how many processes or threads can exist within the cgroup useful against fork bombs

#### **Interviewer:**

Have you had to set per user limits like this to solve a real problem?

#### **Himanshu:**

Yes a shared development server kept having one user's runaway build process eat all available memory and slow the box down for everyone else.

Setting a MemoryMax on each user's systemd slice meant a runaway process would now hit its own limit rather than take the whole machine down.

Pids.max on top of that also stopped an accidental fork bomb from a broken script a few weeks later.
