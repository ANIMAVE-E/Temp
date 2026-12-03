# How does the page cache affect application performance

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-does-the-page-cache-affect-application-performance

#### **Interviewer:**

How does the Linux page cache affect application performance?

#### **Himanshu:**

The kernel caches disk file contents in otherwise unused RAM.

Reading a file that is already in the page cache is dramatically faster than reading it from disk directly since it skips the disk entirely.

#### **Interviewer:**

If free RAM is used for caching does that mean a system showing low free memory is a problem?

#### **Himanshu:**

Not necessarily and this trips a lot of people up when they first look at memory numbers.

Free showing very little free memory is often completely normal since the kernel aggressively uses spare RAM for page cache rather than leaving it idle.

That cached memory gets reclaimed instantly if an application needs it. It is not memory that is unavailable.

#### **Interviewer:**

How would you check how much memory is available versus just cached?

#### **Himanshu:**

Free -h shows both. The available column specifically accounts for reclaimable cache unlike the plain free column.

Proc meminfo has the same numbers in more detail if you need to script against it. MemAvailable specifically is the number that reflects true available memory.

#### **Interviewer:**

How does this connect to real application performance beyond just explaining the memory numbers?

#### **Himanshu:**

A database or file heavy application often gets much faster after it has been running for a while and warmed the page cache.

The first few reads of a large dataset are slow hitting disk. Subsequent reads of the same data are fast served from the page cache instead.

This is part of why benchmarking right after a fresh restart can be misleading. The cache is cold and results will look worse than steady state production performance is.

#### **Interviewer:**

Have you dealt with a situation where cold cache caused a real production issue?

#### **Himanshu:**

Yes after a routine restart a service's response times spiked briefly before settling back down.

The restart had dropped the page cache built up from the previous run so the first wave of requests all hit disk directly instead of cache.

We added a warmup step after restarts replaying a small set of representative reads before putting the instance back into the load balancer which smoothed out that spike considerably.
