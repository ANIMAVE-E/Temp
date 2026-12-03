# How would you debug high memory usage in a containerized application

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-debug-high-memory-usage-in-a-containerized-application

#### **Interviewer:**

How would you debug high memory usage in a containerized application?

#### **Himanshu:**

Docker stats first to confirm the memory usage is as high as suspected.

See whether it is climbing steadily or has plateaued at some elevated but stable level.

#### **Interviewer:**

Can you walk through what each of those two paths climbing versus plateaued would look like?

#### **Himanshu:**

Steadily climbing with no ceiling in sight is the classic signature of a memory leak.

Elevated but stable usage might just be a legitimately high but bounded workload.

#### **Interviewer:**

What tools would you reach for to profile memory usage inside a running container specifically?

#### **Himanshu:**

- A language specific profiler or heap snapshot tool run against the actual running process
- Proc pid smaps or proc pid status inside the container for a lower level language agnostic view
- Docker exec to attach a profiler tool directly into the running container

#### **Interviewer:**

Is high memory usage always necessarily a problem or is it sometimes expected and fine?

#### **Himanshu:**

Not always a problem. Some applications legitimately use a lot of memory for caching and that is intended.

The real distinguishing question is whether that memory usage is bounded.

#### **Interviewer:**

Have you debugged a real case of high memory usage that turned out to be an unbounded cache rather than a traditional leak?

#### **Himanshu:**

Yes. A service's memory usage kept climbing steadily over days and it initially looked exactly like a classic leak.

A heap snapshot comparison revealed it was an in memory cache with no eviction policy at all.

Adding a proper eviction policy with a maximum size fixed it completely.
