# What is the difference between buffers and cache in free output

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-buffers-and-cache-in-free-output

#### **Interviewer:**

In free -m output and what is the actual difference between buffers and cache?

#### **Himanshu:**

Buffers are for raw disk block data.

Cache is mostly file content that has been cached in memory.

Honestly. The line between the two has gotten blurry over the years and most people just think of both together as reclaimable memory.

#### **Interviewer:**

Why should people not panic when free memory alone looks low?

#### **Himanshu:**

If free RAM looks low. But buff or cache is high and that is not a problem.

The kernel will give that memory back instantly the moment an application needs it.

A system with almost no free memory but a huge amount of cache is often healthy and it just means Linux is using spare RAM efficiently instead of leaving it idle.

#### **Interviewer:**

So what number should someone watch instead. If not raw free memory?

#### **Himanshu:**

The available column. If the free version being used shows it.

That already accounts for reclaimable cache automatically and giving a much more realistic picture of what is truly usable than the raw free number alone.

#### **Interviewer:**

Have you seen someone misdiagnose a memory issue because of this confusion?

#### **Himanshu:**

Yes. More than once.

Someone sees free memory near zero and assumes the server is critically low on memory and starts restarting services unnecessarily.

Meanwhile the available column or a proper monitoring dashboard and would have shown the system was perfectly fine and just making good use of cache.

It is a really common false alarm for people newer to reading Linux memory output.
