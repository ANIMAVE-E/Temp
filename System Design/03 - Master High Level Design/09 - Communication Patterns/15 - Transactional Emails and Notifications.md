# Transactional Emails and Notifications

*Master High Level Design › Communication Patterns*

Source: https://algorithmxlr8.io/hld/transactional-emails-and-notifications

A user resets their password and, within a couple of seconds, an email lands in their inbox with a reset link. A customer finishes checkout and immediately gets an order confirmation. A teammate is invited to a workspace and a welcome email follows a moment later.

Every one of these is a **transactional email**: a message triggered by something one specific user just did, sent to that one user, and expected to arrive quickly and reliably. It is one of the most common pieces of backend infrastructure, and also one of the easiest to build carelessly.

Get it right and users barely notice, the email just shows up when it should. Get it wrong and password resets stop working, orders look unconfirmed, and support tickets start piling up over something that should have been simple.

None of the pieces involved are exotic on their own. What makes this topic worth studying carefully is how those ordinary pieces, a queue, a worker, a third party API, combine into something that has to be reliable in ways that are easy to overlook until they fail in production.

This topic walks through the full pipeline: why sending has to happen off the request path, how a provider fits in, how templating and deliverability work, and how to keep the whole thing reliable and honest about what actually got delivered.

![An event triggers a job, a worker sends it through a provider, the recipient gets the email](../images/transactional-emails-and-notifications/1785396031002-223224239.png)

---

## 1. What a Transactional Email Is

A transactional email is triggered by an **event tied to a single user**, and its content is specific to that event: a link, an amount, a code, a status. Nobody schedules it in advance and nobody picks who receives it, the action itself decides both.

- Password reset and email verification links
- Order confirmations and payment receipts
- Shipping and delivery status updates
- Welcome emails right after signup
- One time codes for login or sensitive actions

Users expect these within seconds, and they expect them **every single time** the triggering action happens. A password reset email that arrives ten minutes late, or not at all, is not a minor inconvenience, it is a broken flow that generates a support ticket.

This is also why transactional email is treated as part of the product's core reliability, not as a side feature. If checkout works but the receipt never arrives, a meaningful slice of users will assume the order itself failed.

> **The one line version**
> 
> A transactional email is a message caused by one user's action, sent to that user alone, and expected to arrive fast and reliably every time.

---

## 2. Transactional vs Marketing Email

A **marketing email**, sometimes called bulk email, is the opposite shape. The same content goes to many recipients at once, the trigger is a business decision like a campaign calendar rather than a single user action, and arriving a few minutes or hours late changes nothing for the reader.

| Aspect | Transactional | Marketing |
|---|---|---|
| Trigger | A specific user action | A campaign or schedule |
| Recipient | One user | A list, often thousands |
| Timing expectation | Seconds | Minutes to hours is fine |
| Content | Unique to the event | Same for everyone |

The distinction matters beyond wording. Marketing mail carries opt-in and unsubscribe obligations that do not apply the same way to a password reset. It also behaves differently in bulk, which is exactly the kind of traffic that damages a sending reputation if it is not managed carefully.

Mixing the two on the same infrastructure is a common mistake. A single poorly targeted campaign that gets flagged as spam by enough recipients can drag down the reputation of the exact same domain that your password resets rely on.

> **Keep the sending identity separate**
> 
> Send transactional and marketing mail from different subdomains or IP pools where your provider allows it. A poorly targeted marketing blast that gets flagged as spam should never be able to drag down deliverability for password resets and receipts.

---

## 3. Why You Never Send Synchronously

The naive approach is to call the email provider's API directly inside the request handler, and wait for its response before replying to the user. It looks simple, and it works fine in a demo.

It breaks the moment the provider is slow, rate limited, or briefly down, because now your signup request, your checkout request, your password reset request is waiting on a third party network call that you do not control. A five second provider hiccup becomes a five second hang for your user.

![Sending inline blocks the request, enqueueing lets the request return immediately](../images/transactional-emails-and-notifications/1785279144798-30732180.png)

There is also an awkward decision hiding in the synchronous version: if the send fails, do you fail the whole request, refusing to create the account because the welcome email did not go out? Or do you swallow the error, and now have no reliable way to retry it later?

The platform already has a general answer to this shape of problem, covered in the **Asynchronous Communication** and **Message Queues** topics. Sending a transactional email is simply one very common instance of it: decouple the thing that must happen from the request that triggers it, using a queue and a worker in between.

> The request that triggers an email and the email actually being sent are two different concerns, and they should never share the same timeout.

---

## 4. The Typical Architecture

In practice almost every transactional email pipeline has the same three pieces. The application code, instead of calling the provider, enqueues a small job describing what needs to be sent. A queue holds that job durably. A separate **worker** process, decoupled from the web server, picks the job up and does the actual sending.

**javascript**

```javascript
await emailQueue.add('password-reset', {
  to: user.email,
  template: 'password-reset',
  variables: { resetLink },
  idempotencyKey: `pwreset:${user.id}:${resetTokenId}`,
});
// request handler returns immediately, the send happens in the worker
```

Notice what the job carries: a recipient, a template name, and the variables needed to render it, plus an id used later for idempotency. The job does not need to carry a fully rendered email, just enough information for the worker to build one.

The worker's loop is deliberately boring: pull a job, render the template, call the provider, record the result, and if the call failed for a retryable reason, let the queue's retry policy hand it back later with backoff. Keeping the worker boring is a feature, the fewer surprises here, the more reliable sending becomes.

This separation also gives you an operational lever you would not otherwise have: if the provider goes down for an hour, jobs simply accumulate in the queue instead of failing outright, and once it recovers the worker drains the backlog without anyone needing to intervene.

> **Watch queue depth, not just error rate**
> 
> A growing backlog of unsent email jobs is an early warning sign long before anyone notices a missing password reset. Alerting on queue depth catches a struggling provider or a stuck worker well before users start complaining.

---

## 5. Working With an Email Provider

Very few systems talk raw SMTP directly anymore. Instead the worker calls an HTTP API from a provider such as Amazon SES, SendGrid, or Postmark. These providers exist because deliverability, keeping a sending IP's reputation clean, warming up new domains, and handling feedback loops with mailbox providers, is genuinely hard and not something worth rebuilding in house.

Working with a provider well means respecting its constraints. Every provider enforces **rate limits**, and pushing past them just produces more failures for your worker to retry. Provider errors also split into two very different buckets: a 5xx or timeout is **retryable**, a rejected recipient or invalid request is not, and retrying it forever wastes effort for no benefit.

#### Hard bounces

A hard bounce means the address does not exist, or the domain rejects mail permanently. There is nothing to retry, and continuing to try anyway is exactly the behavior that damages sender reputation, so a hard bounce should immediately add the address to a suppression list.

#### Soft bounces

A soft bounce is temporary, a full mailbox, a momentary server problem, a greylisting delay. These are safe to retry, usually with the same backoff logic used for any other transient provider error.

- Hard bounce: the address does not exist, never retry, add it to a suppression list
- Soft bounce: a temporary problem like a full mailbox, safe to retry later
- Rate limit response: back off and retry, do not treat it as a permanent failure

Treating every failure the same, retrying a hard bounce as eagerly as a rate limit response, is one of the more common mistakes in a homegrown email pipeline, and it is usually what triggers a provider to flag or restrict an account.

---

## 6. Templating

Almost nobody builds the HTML for a transactional email inline in application code. Instead a **template**, identified by a name or id, is filled in with variables at send time. This keeps branding consistent, lets non engineers edit copy without a deploy, and makes the same email look right across every trigger point that sends it.

Templates can live in the provider itself, most support hosted templates you edit in a dashboard, or in your own codebase with the provider only receiving finished HTML. Either works, the choice is usually about who needs to edit copy and how often.

**json**

```json
{
  "template": "order-confirmation",
  "variables": { "orderId": "A1029", "total": "42.50", "eta": "Fri" }
}
```

Treat a template change like you would treat a deploy. A job that was enqueued against version one of a template should not suddenly render with version two's layout if someone edits it while the job is still sitting in the queue. Referencing a stable template id, and versioning meaningful changes, avoids that kind of surprise.

> **Keep transactional copy functional**
> 
> A password reset email is not a place for persuasive marketing copy. Keep it short, scannable on a phone, and focused on the one action the user needs to take.

Localization is another reason to keep templates separate from code. Once a product supports more than one language, a template id typically resolves to a language specific version chosen from the user's known preference, rather than the application deciding wording at send time.

---

## 7. Deliverability: SPF, DKIM, and DMARC

A pipeline can be built perfectly and still fail its actual job if the email lands in spam instead of the inbox. Deliverability is decided largely by three DNS backed mechanisms that receiving mail servers check before they trust a message.

![SPF, DKIM, and DMARC checks decide whether a message reaches the inbox or the spam folder](../images/transactional-emails-and-notifications/1785396031251-884526017.png)

**SPF** is a DNS record listing which mail servers are allowed to send on behalf of your domain, so a receiving server can reject mail claiming to be from you that did not actually come from an approved sender. **DKIM** adds a cryptographic signature to each message, proving it was not altered in transit and genuinely originated from your domain. **DMARC** is a policy record that tells receiving servers what to do when SPF or DKIM fail, reject, quarantine, or allow, and where to send reports about it.

Mailbox providers like Gmail and Outlook combine these checks with an ongoing sender reputation score built from bounce rate, spam complaint rate, and how recipients actually engage with your mail. Most of this setup happens once, at the domain and provider configuration level, not per email, but understanding it explains why an API call can succeed while the message never really lands.

It is worth knowing the shape of this even as an application engineer who will never touch the DNS records directly, because it reframes a support ticket that says the email never arrived into a question with a real diagnostic path: check acceptance, check authentication, check reputation.

> **A success response is not a delivered email**
> 
> When the provider's API returns success, it means the message was accepted for delivery, not that it reached the inbox. Real delivery status is a separate signal, covered in the tracking section ahead.

---

## 8. Idempotency: Avoiding Duplicate Sends

The platform's **Idempotency** topic covers the general principle, and email sending is one of the places it matters most in practice. Picture a worker that calls the provider successfully, but crashes before it can mark the job as done. The queue, having no record of success, hands the job to another worker, and the user receives the same password reset email twice.

![A retried job is checked against a stored key before it is allowed to send again](../images/transactional-emails-and-notifications/1785396031252-228449395.png)

The fix is a stable **idempotency key** attached to the job when it is first enqueued, built from something that uniquely identifies the event, a user id plus an action plus a token id, or a dedicated event id. Before sending, the worker checks whether that key has already been recorded as sent, and if so, it simply replies success without sending again.

**javascript**

```javascript
if (await alreadySent(job.idempotencyKey)) {
  return; // duplicate delivery of the same job, nothing to do
}
await provider.send(renderedEmail);
await markSent(job.idempotencyKey);
```

Many providers also accept an idempotency key directly on their send API and will deduplicate on their side too. Using both, your own check and the provider's, closes the gap for the rare case where your own record write itself fails right after a successful send.

A duplicate password reset is mostly a nuisance. A duplicate payment receipt or a duplicate one time code can be genuinely confusing to a user, which is why this is worth getting right from the start rather than patching in after the first incident.

---

## 9. Tracking Delivery Status via Webhooks

Once a message leaves your worker, you are blind to what happens to it unless the provider tells you. Providers report exactly this, delivered, bounced, opened, clicked, or marked as spam, through the same push mechanism covered in the platform's **Webhooks** topic.

![The provider posts delivery events back to your service, which updates status and suppression](../images/transactional-emails-and-notifications/1785279150411-41379671.png)

Your backend exposes an endpoint, registers it with the provider, and receives these events as they happen. Updating a status field on the original send record turns a fire and forget action into something you can actually query: did this particular password reset email get delivered, or did it bounce.

Operationally this feeds two important loops. A sudden spike in bounces or spam complaints is an early warning that something is wrong, a bad import of addresses, a compromised sending setup, before it damages your domain's reputation any further. And bounce and complaint events are exactly what should feed the suppression list automatically, rather than relying on anyone to update it by hand.

- Delivered: the receiving server accepted the message
- Bounced: hard or soft, feeds retry logic and suppression
- Opened or clicked: useful for engagement, rarely critical to correctness
- Complained: the recipient marked it as spam, always suppress immediately

These webhook events arrive with the same reliability characteristics as any other webhook, they can repeat, and a handler that is not idempotent by event id can double count a bounce or process a complaint twice. The same discipline from the Webhooks topic applies here without modification.

#### What is worth logging

The event id, the recipient, the template used, and the final status form a minimal audit trail. When a user reports a missing email weeks later, that log is the only way to answer whether it was ever sent, whether it bounced, or whether it is sitting unprocessed in a queue.

---

## 10. Beyond Email: A Shared Notification Abstraction

The enqueue, worker, provider shape is not unique to email. SMS through a provider like Twilio and push notifications through FCM or APNs follow the identical pattern: a triggering event, a durable queue, a worker, a third party delivery API, and the same concerns around retries, idempotency, and delivery tracking.

![One notification service receives an event and fans it out to whichever channels apply](../images/transactional-emails-and-notifications/1785279152145-829274776.png)

Rather than scattering separate **sendEmail**, **sendSms**, and **sendPush** calls across application code, many systems introduce a small internal **notification service** that accepts a generic event, something like a password reset was requested, and decides which channel or channels should carry it, based on what the user has enabled and how urgent the event is.

#### What stays the same across channels

Retries with backoff, idempotency keyed by event id, and a delivery status recorded from a provider webhook, all of it applies whether the underlying call is to an email provider, an SMS gateway, or a push service. The transport changes, the reliability pattern does not.

#### What differs per channel

Payload size limits, cost per message, and how failures are classified all vary by channel, an SMS provider's idea of a hard failure is not identical to an email provider's. The abstraction layer is where those differences get absorbed, so calling code does not need to know about them.

The payoff is that retry logic, idempotency keys, and delivery tracking are built once, in one place, instead of three times with three slightly different bugs. It also becomes far easier to add a new channel later, or to apply a rule like never sending the same alert across more than one channel within a short window, without touching every call site that triggers a notification.

> **Do not build the abstraction too early**
> 
> A shared notification layer earns its keep once a system has at least two channels and real duplication to remove. A product that only ever sends email does not need this indirection yet, plain enqueue and worker is enough.

---

## 11. Designing This in an Interview

**Separate the trigger from the send:** I explain that the request handler only enqueues a job, it never calls the provider inline, so a slow or failing provider never blocks the user's request.

**Name the failure modes:** I call out retryable provider errors versus hard failures like an invalid address, and describe a suppression list so hard bounces are never retried.

**Make sends idempotent:** I key each job by a stable id at enqueue time, because a worker crash or a queue retry can otherwise cause the same email to go out twice.

**Close the loop with webhooks:** I mention that provider webhooks report delivery, bounce, and complaint events back to the system, so delivery status is something you can actually query rather than assume.

**Generalize when asked:** if the interviewer pushes into SMS or push notifications, I describe the same shape behind a shared notification service rather than treating each channel as a one off.

---

## 12. Common Questions

**Why not just use SMTP directly?** You can, but you would be rebuilding IP warmup, reputation management, and bounce handling that a provider already solves. Almost every production system uses a provider's HTTP API instead.

**What if the queue itself goes down?** The job is only as durable as the queue backing it, which is exactly why transactional email queues use a durable, persisted queue rather than an in memory one, the same reasoning covered in the Message Queues topic.

**Should account creation fail if the welcome email fails to send?** No. The account creation and the notification are separate concerns, decoupled by the queue precisely so a notification failure never blocks the primary action.

**How is this different from a marketing email pipeline?** The shape is similar, enqueue and send through a provider, but marketing systems add list management, scheduling, and segmentation, and they are typically kept on separate sending infrastructure to protect transactional deliverability.

**Do I need my own retry logic if the provider retries internally?** Usually both matter. The provider retries delivery to the recipient's mail server, your worker retries the call to the provider itself if that call fails or times out. They solve different hops of the journey.

**What happens if a template renders incorrectly for one user?** A single bad render should fail that one job, not the whole batch. Isolating failures per job, rather than per batch, is exactly why each send runs as its own unit of work in the queue.

---

## 13. Key Takeaways

- A transactional email is triggered by one user's action and expected to arrive within seconds, every time.
- Never call the provider inline in a request, enqueue a job and let a worker send it asynchronously.
- Providers like SES, SendGrid, and Postmark handle deliverability infrastructure that is not worth rebuilding.
- SPF, DKIM, and DMARC decide whether an accepted message actually reaches the inbox.
- Make sends idempotent with a stable key, since retries and duplicate jobs will happen.
- Track real delivery status through provider webhooks, and feed bounces into a suppression list automatically.
- The same enqueue, worker, provider pattern generalizes cleanly to SMS and push behind a shared notification service.

A transactional email pipeline looks simple from the outside, one API call, one message delivered, but the reliability work is entirely in the pieces around that call: decoupling it from the request, making it safe to retry, and knowing what actually happened after you hit send.
