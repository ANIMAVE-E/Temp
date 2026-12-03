# How would you use Python's asyncio to speed up a script that calls many independent APIs

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-use-pythons-asyncio-to-speed-up-a-script-that-calls-many-independent-apis

#### **Interviewer:**

How would you use Python's asyncio to speed up a script calling many independent APIs?

#### **Himanshu:**

Writing async functions for each API call and gathering them together so they run concurrently rather than sequentially.

Using an async HTTP client that supports asyncio rather than a synchronous one that would block the event loop.

#### **Interviewer:**

Why would using a synchronous HTTP client inside an asyncio script defeat the purpose of using asyncio at all?

#### **Himanshu:**

- A synchronous call blocks the entire event loop while it waits
- That blocking prevents any other async task from making progress during that wait
- The script would end up no faster than running everything sequentially in the first place

#### **Interviewer:**

Would you let every API call run fully concurrently with no limit or cap concurrency somehow?

#### **Himanshu:**

Capping it matters using something like a semaphore to limit how many calls run at the same time.

Unlimited concurrency risks overwhelming the target API or hitting rate limits the script was trying to avoid.

#### **Interviewer:**

How would you handle one call failing without letting it crash the entire batch of concurrent calls?

#### **Himanshu:**

Wrapping each call so its exception gets caught and returned as part of the result rather than propagating and canceling everything else.

That pattern lets the script collect both successes and failures cleanly rather than losing the whole batch to one bad call.

#### **Interviewer:**

Have you built a real asyncio script with a concurrency limit and did it behave well under load?

#### **Himanshu:**

Yes I built a health check script using asyncio with a semaphore capping concurrent requests to twenty at a time.

It completed checks against hundreds of services quickly while never overwhelming any single service with too many simultaneous requests.

That semaphore turned out to be essential since an early version without it triggered rate limiting on a few of the checked services.
