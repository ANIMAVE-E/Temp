# Communication Patterns

*Computer Networks › Modern Web Communication*

Source: https://algorithmxlr8.io/software-engineer/cs-core/computer-networking/communication-patterns

*This closing topic of the Modern Web Communication module steps back and looks at everything covered so far as one connected picture: polling, long polling, server sent events, websockets, and gRPC, each one a genuine, deliberate answer to a specific communication need, not a random assortment of unrelated techniques.*

The real goal of this topic is a practical decision framework, given an actual, specific situation, which of these techniques genuinely fits best, and why.

![communication-patterns](../images/communication-patterns/1785437873849-173785926.png)

---

## 1. The Full Spectrum, Laid Out Together

Looking at every technique in this module side by side reveals a genuine, deliberate spectrum. Polling is simplest but genuinely wasteful. Long polling reduces that waste. Server sent events is efficient, but strictly one directional. Websockets is fully two directional, genuinely real time in both directions at once.

![The Full Spectrum, Laid Out Together](../images/communication-patterns/1785437873849-724061705.png)

---

## 2. A Practical Decision Tree

Working through a real decision in order makes the choice concrete. Does the client genuinely need to send meaningful data back to the server frequently too? If yes, websockets is the natural fit. If the communication is genuinely server to client only, does it need near instant delivery? If yes, server sent events fits well. If some real delay is genuinely acceptable, plain polling or long polling is perfectly reasonable.

![A Practical Decision Tree](../images/communication-patterns/1785437873850-352740623.png)

| Question | If yes |
|---|---|
| Does the client need to send data back frequently too | Websockets |
| Server to client only, but needs near instant delivery | Server sent events |
| Server to client only, and some delay is genuinely fine | Polling or long polling |

---

## 3. Internal Versus External Communication

This decision also depends genuinely on who is actually on the other end. Talking to a browser or an external client generally means choosing among polling, long polling, server sent events, websockets, or a typical REST API. For genuinely internal, service to service communication specifically, gRPC becomes a real, strong option worth seriously considering, tying directly back to the rest-vs-grpc topic.

![Internal Versus External Communication](../images/communication-patterns/1785437873850-922528155.png)

---

## 4. A Realistic Application Using Several Techniques at Once

A real, single application very often genuinely uses several of these techniques together at once, each for the specific part of the system it actually fits. A live chat feature naturally uses websockets. A general notification feed naturally uses server sent events. A rarely changing settings panel is perfectly fine with simple polling. Internal backend services talking to each other naturally use gRPC.

![A Realistic Application Using Several Techniques at Once](../images/communication-patterns/1785437874085-502350952.png)

> **This is normal, not a sign of inconsistency**
> 
> Seeing several different communication techniques used across different parts of one real system is a sign of thoughtful, deliberate engineering, matching each specific need appropriately, not a lack of consistency to be corrected.

---

## 5. The Real Cost of Reaching for More Power Than Needed

A simpler technique genuinely means less code, fewer moving parts, and something easier to maintain over time. A more powerful, more complex technique carries real, honest added complexity, genuinely worth paying only when the actual situation truly needs it, not simply because it sounds more impressive or technically advanced.

![The Real Cost of Reaching for More Power Than Needed](../images/communication-patterns/1785437874086-528511634.png)

---

## 6. The Core Principle, Stated Plainly

The single idea worth carrying forward from this entire module: match the technique to the actual, specific need at hand, not whichever one happens to be the newest, the most familiar, or the most impressive sounding. Every technique covered here is genuinely the right choice in some real situation, and genuinely the wrong choice in others.

![The Core Principle, Stated Plainly](../images/communication-patterns/1785437874086-178295394.png)

---

## 7. This Module, Tied Together

Polling established the baseline and its real, honest cost. Long polling reduced that cost. Server sent events eliminated it entirely for one specific, common direction. Websockets closed the final gap for genuine two way, real time communication. gRPC introduced a genuinely different approach entirely, built for high performance internal service communication. Together, this module full toolkit covers essentially every real communication need modern web applications actually have.

![This Module, Tied Together](../images/communication-patterns/1785437874086-885059390.png)

> **One more forward pointer**
> 
> The next and final module of this course, Networking for System Design, builds directly on everything covered across this entire course so far, applying it to real, large scale system design decisions.

| Topic | Core contribution |
|---|---|
| Polling | The simple baseline, and its real cost |
| Long polling | Reduced wasted requests |
| Server sent events | Eliminated repeated connection setup, one direction |
| Websockets | Genuine two way, real time communication |
| gRPC | A different approach, built for high performance internal calls |

---

## 8. Common Mistakes and Key Takeaways

- Reaching for the most powerful, complex technique out of habit, when a genuinely simpler one would serve the actual need just as well, with far less real complexity.
- Using the exact same single technique for every single part of an application, when different parts genuinely have different needs, exactly as the realistic application example in this topic showed.
- Every technique in this module is a deliberate, genuine answer to a specific communication need, not an arbitrary, unrelated collection.
- A practical decision tree, direction needed, timing needed, internal versus external, quickly narrows down the genuinely right choice.
- The core principle across this entire module: match the technique to the actual need, not to familiarity or habit.

