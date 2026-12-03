# What is the difference between polling and using a webhook for waiting on an async operation

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-polling-and-using-a-webhook-for-waiting-on-an-async-operation

#### **Interviewer:**

What is the actual difference between polling and using a webhook for waiting on an async operation?

#### **Himanshu:**

Polling means repeatedly checking status until it changes while a webhook pushes a notification once it does.

Webhooks avoid wasted repeated checks while polling works even when the other system cannot call back to you.

#### **Interviewer:**

Why would you prefer a webhook over polling when both options are available?

#### **Himanshu:**

- A webhook eliminates wasted API calls checking a status that has not changed yet
- It delivers the result the moment it is ready rather than waiting for the next poll interval
- That efficiency matters more at scale with many concurrent operations being tracked

#### **Interviewer:**

When would you still choose polling even if a webhook option was available?

#### **Himanshu:**

When the script cannot easily expose a publicly reachable endpoint for the webhook to call back to.

Polling remains simpler in that case despite being less efficient than a properly configured webhook.

#### **Interviewer:**

Would you combine both approaches for a more robust waiting mechanism?

#### **Himanshu:**

Yes using a webhook as the primary signal with a periodic polling fallback covers the case a webhook delivery fails.

That combination gives the efficiency of webhooks with the reliability safety net that polling provides.

#### **Interviewer:**

Have you built a system using both polling and webhooks together and did the fallback prove useful?

#### **Himanshu:**

Yes a deployment tracking system primarily relied on webhooks but fell back to polling if no webhook arrived within a window.

That fallback once caught a missed webhook delivery due to a network blip that would have otherwise left the operation stuck.

It reinforced why relying purely on webhooks without any fallback carries a real risk of a silently missed notification.
