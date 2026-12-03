# Design Task Management System

*Low Level Design Interview Practice › More pages*

Source: https://algorithmxlr8.io/lld-problems/design-task-management-system

## Overview

Just amazing, right? Think about it …’

> *‘**Kya system hoga Yrr!**’*

*Handling such massive scale, real-time processing, and near-zero downtime is only possible with world class architecture, deep engineering, and relentless optimization.*

> *To truly understand how this works, you need to read this entire article first.”*

*A real-life story, with the full high-level design hidden inside it*

My name is Himanshu. I write code for a living, but like most people in India, I don’t *think* about code when I pay for chai. I think about warmth, taste, and whether I’m late.

That night, the chai was ₹15. I scanned the QR, entered my PIN, heard the familiar sound, and stepped aside. The chaiwala didn’t look at the phone. He didn’t ask me to wait. He trusted the system more than he trusted cash.

> ***Beep**: “Paytm par 15 rupaye prapt hue, Davy aur Sajno”*

That silence after the beep is not accidental.

It is the sound of a system that has already answered a thousand hard questions before I ever touched my phone.

## **What Really Started When I Tapped “Pay”**

When I pressed “Pay”, my phone did not try to move money. Phones are unreliable. Networks disappear. Batteries die. Humans make mistakes.

Instead, my phone created a *request*. A carefully structured message that says who I am, who I’m paying, how much, and under what rules.

That request went to my bank through the app I was using. The app is not the system. It is just a door.

My bank checked that this request was real, that it was signed correctly, that it came from me, and that it deserved to enter the national payment highway.

> *From there, the request reached the system operated by **National Payments Corporation of India**, a system designed not like a startup product, but like electricity or roads something that must always work and must never surprise people.*

## **The High Level Design ( NPCI x UPI )**

UPI’s design starts with one quiet decision: *no single party should own the whole flow*.

That is why the system is broken into clear components, each with a limited responsibility, each distrustful of the others, each designed to fail safely.

At the top are the **client apps**. These are replaceable by design. They are allowed to innovate, experiment, and even fail. The core system does not depend on them emotionally or technically.

Behind the apps are **PSP banks**. These banks act as the first gatekeepers. They validate requests, enforce basic limits, and ensure that only clean, authenticated traffic reaches the core.

This protects the rest of the system from chaos at the edges.

At the center is the **UPI Switch** operated by NPCI. This is the heart, but not the brain. It does not store money.

It does not remember users. It only routes, validates, times, and enforces rules.

On the other side are the **receiver banks**, where money actually moves. These banks own accounts, balances, and final truth.

Around all of this exist invisible but critical systems: fraud detection, monitoring, logging, reconciliation, and settlement.

Each part knows its job. Nothing tries to do everything.

## **Why the Payment System(NPCI) Doesn’t Store User Data**

One of the most important architectural choices in UPI is that the core switch is **stateless**.

This means when my ₹15 request arrived, the system did not care who I was yesterday. It did not check my previous transaction. It did not store context.

Everything it needed was already inside the request.

This single idea allows the system to scale horizontally. When traffic increases, more identical servers are added. Any server can process any request. No server is special. No server is irreplaceable.

*That is how the system survives **100,000 or more requests every second** without panic.*

State is the enemy of scale. UPI keeps state at the edges, not at the core.

## **How a UPI Payment Works Step by Step**

My request enters the UPI switch. The switch immediately validates its structure and identity. It reads the UPI ID and understands which bank should receive it. It starts a timer, because time matters more than completeness.

The request is forwarded to the receiver’s bank. That bank checks the account, applies fraud rules, ensures balance is sufficient, and performs an atomic operation where money is debited and credited as one indivisible step.

If anything goes wrong or takes too long, the bank responds clearly. No guessing. No waiting.

That response flows back through NPCI to my bank and finally to my phone.

The entire system agrees on one thing: **there must be exactly one outcome**.

## **Why You Rarely See “Processing”**

UPI does not like uncertainty. It is designed to avoid “maybe”.

Every component operates under strict timeouts. If a response does not come back fast enough, the transaction is treated as failed. This is not cruelty. This is safety.

If my app retries because my network drops, the system recognizes the transaction by its unique ID. It knows this is not a new request. It does not move money again. It simply repeats the answer.

This property, called idempotency, is not a feature. It is a moral requirement in payment systems.

## **What Continues Working After You Pay**

Once my phone shows success and I walk away with chai in hand, the system keeps working.

Audit logs are written so every step can be replayed. Metrics are updated so engineers can see health in real time. Fraud models observe behavior patterns quietly. Reconciliation records are prepared for the night.

All of this happens asynchronously, separated from the user path. My experience is protected from the weight of the system.

This separation is why UPI feels light even though it carries the financial weight of a nation.

## **Why Night Time Checks Matter**

At night, when the city sleeps, systems compare notes.

Banks and NPCI reconcile millions of transactions. Every rupee must be accounted for. Every mismatch must be investigated. There is no hiding, no rounding, no excuses.

This is slow, careful, human work supported by machines. This is where trust is renewed daily.

## **What I Learned from This System**

UPI changed how I understand good engineering.

Good systems are not loud. They are calm.  
They do not show off. They remove fear.  
They do not demand understanding. They earn trust.

The chaiwala doesn’t know about stateless services, distributed switches, or reconciliation engines.

He only knows the sound.

And that sound is enough.

## **Why NPCI Scales to 600 Million Daily Transactions**

So how does NPCI handle **600 million users **daily?  
How do **100K real requests come every second** without a break?

NPCI is able to handle around **600 million users daily** because it does **not remember users at all**. It does not store who paid earlier, who will pay later, or what someone paid a second ago.

For NPCI, there is no “Himanshu” or “chai payment history”. There is only a **payment request that exists right now**.

When a UPI payment comes, NPCI only checks a few things: is the request valid, which bank should get it, and did the bank respond in time.

Once the payment succeeds or fails, NPCI **forgets the user immediately**. Nothing personal is stored at the core system.

Because of this, every payment request is **independent**. One request does not depend on another.

That means any server can handle any request. If traffic increases, NPCI simply adds more servers.

This is why the system scales **horizontally** without slowing down.

That is how **100,000 real requests can come every second** without a break.

NPCI is not loading past data, not opening user sessions, and not holding memory. Requests just come in, get processed, and go out like a flowing river.

NPCI only remembers one thing carefully: the **transaction ID**. This is to avoid double payment. It forgets the user, but it never confuses the transaction.

**In one line:**  
NPCI scales because it processes the present and forgets the rest.

## **Final Thought**

That ₹15 chai was not small.

It passed through apps, banks, switches, networks, servers, logs, and humans and returned certainty in less than a second.

UPI did not just solve payments.

It solved confidence, at population scale.

And when engineering reaches that level, it disappears into life.

Just like the steam from that cup of chai.
