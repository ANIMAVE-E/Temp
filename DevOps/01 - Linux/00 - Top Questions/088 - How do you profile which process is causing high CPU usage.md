# How do you profile which process is causing high CPU usage

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-profile-which-process-is-causing-high-cpu-usage

#### **Interviewer:**

How do you find what is causing high CPU usage on a server?

#### **Himanshu:**

Top and sorted by CPU and is the quick first check.

It shows exactly which process is currently hot and right at the top of the list.

#### **Interviewer:**

What if you need to know what it is doing internally and not just that it is busy?

#### **Himanshu:**

Strace or a proper profiler for whatever language the process is written in.

Strace shows system calls. This is great for I O bound issues.

It is much less useful for pure computation heavy work happening entirely inside the application code.

#### **Interviewer:**

So how do you tell whether it is a system call issue or computation?

#### **Himanshu:**

If strace shows the process constantly stuck inside a system call and that is I O bound behavior.

If it barely makes any system calls at all. But CPU stays pegged the entire time and that is computation heavy and a language level profiler would be the right next step instead of strace.

#### **Interviewer:**

Would your approach differ between a compiled language and something like Python?

#### **Himanshu:**

Yes. The actual tools differ quite a bit by language.

Perf works well for compiled languages like Go or C and giving detailed CPU sampling.

Py-spy or cProfile work well for Python specifically and showing exactly which function is consuming the most time.

The underlying goal stays the same across all of them though and find the actual hot function and not just the hot process as a whole.

#### **Interviewer:**

Once you find the specific hot function and what would you do with that information?

#### **Himanshu:**

Look closely at what that function is doing and whether it is necessary work or something that could be optimized and cached or avoided entirely.

Sometimes the fix is a better algorithm.

Sometimes it is just adding a cache so the same expensive computation is not repeated unnecessarily on every single request.
