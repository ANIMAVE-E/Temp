# Event vs Command

*Spring Boot & Microservices › Messaging*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-20-messaging/spring-boot-microservices-a-to-z-event-vs-command

*Event versus command is the semantic distinction in how a message's intent is framed a statement of fact versus an instruction independent of the shared mechanics.*

![The same message mechanics underneath with intent differing between event or command shaping naming and coupling](../images/spring-boot-microservices-a-to-z-event-vs-command/1788113877865-836799534.png)

---

## 1. What is Event vs Command?

An event and a command both travel as ordinary messages through the exact same broker producer and consumer mechanics.

What differs is intent. An event is a past tense statement of fact that something already happened with the sender not knowing or caring who reacts exactly like the pub sub theme repeatedly throughout this module and the previous one on application events.

A command is an imperative instruction telling a specific receiver to do something with the sender expecting a specific action from a known recipient.

This closing topic gives a semantic naming lens to look back across everything in this entire module.

> 💡 **Definition**
> 
> An event is a past tense fact with no known receiver while a command is an imperative instruction to a specific known receiver both delivered through the same message mechanics.

---

## 2. Why Event vs Command Matters

Naming and framing a message as an event when it is a command or vice versa can mislead anyone reading that codebase about the sender's real intent.

Getting this distinction right clarifies exactly how much coupling a given interaction involves.

### What Understanding Event vs Command Provides

- A clear semantic vocabulary for describing a message's true intent
- Clarity on the coupling difference between a broadcast fact and a directed instruction
- A natural mapping to the queue and topic destination types
- A closing lens tying together everything and the previous one

---

## 3. Analogy: A Company Announcement Versus A Work Order

Continuing the internal mail system from the previous module's closing topic think of an event like a company wide announcement that Q3 results were published which any department can choose to read or ignore while a command is like a work order sent specifically to one named team to prepare the Q3 board presentation by Friday.

> 💡 **Analogy**
> 
> A company wide announcement as the general pattern from an earlier module makes no assumption about who reads it or reacts. A work order sent to one specific named team carries a genuine expectation that a specific action will happen. Event and command play those exact same two roles for a message.

![The same internal mail system carrying a company wide announcement about Q3 results and a specific work order sent to one named team](../images/spring-boot-microservices-a-to-z-event-vs-command/1788113878429-262378310.png)

---

## 4. Core Concepts

A few core ideas define exactly how event and command differ.

### 4.1 Event Is A Past Tense Fact With No Known Receiver

An event names something that already happened with the sender not knowing or caring who reacts to it.

### 4.2 Command Is An Imperative Instruction To A Specific Receiver

A command names an action to be performed with the sender expecting a specific known receiver to carry it out.

### 4.3 Natural Fit With Queue And Topic

A command naturally maps to a queue's point to point delivery while an event naturally maps to a topic's broadcast delivery though this mapping is a natural fit rather than a strict rule.

![Core event versus command ideas including event as a past tense fact with no known receiver command as an imperative instruction to a specific receiver and natural fit with queue and topic](../images/spring-boot-microservices-a-to-z-event-vs-command/1788113878995-724487325.png)

---

## 5. How It Works

A sender's intent determines exactly how a message ends up named and shaped.

1. A sender decides its intent first before naming a message
2. If stating a fact it is named as a past tense event and broadcast
3. If requesting a specific action it is named imperatively as a command instead
4. The underlying delivery mechanics stay identical either way

![A sender deciding its intent first choosing to state a fact named as a past tense event or requesting an action named as a command instead](../images/spring-boot-microservices-a-to-z-event-vs-command/1788113879578-537129933.png)

---

## 6. Architecture & Components

Event versus command is a naming and design lens layered on top of everything.

- Queue as the natural destination for a command's targeted delivery
- Topic as the natural destination for an event's broadcast delivery
- Application events as the in process counterpart to this same distinction
- Custom events's naming discipline directly applying to how events are named here too

| Concept | Naming Style |
|---|---|
| Event | Past tense fact like OrderPlaced |
| Command | Imperative instruction like ChargeCard |

---

## 7. Setup & Configuration

An event class follows the exact same past tense naming already established throughout this course.

**java**

```java
public class OrderPlacedEvent { private final Long orderId;
}
```

This class named as a past tense fact represents an event that already happened rather than an instruction telling anyone to do something.

---

## 8. Basic Implementation

A command class uses imperative naming reflecting an instruction rather than a completed fact.

**java**

```java
public class ChargeCardCommand { private final Long orderId; private final BigDecimal amount;
}
```

This class named imperatively represents an instruction expecting a specific payment service to perform the charge rather than merely announcing something already done.

---

## 9. Advanced Concepts

The coupling difference between event and command is real even though both are still delivered asynchronously through the same broker.

### 9.1 An Event's Loose Coupling

An event's sender knows nothing about its receivers producing loose coupling as a direct result.

### 9.2 A Command's Tighter Coupling

A command's sender expects a specific action from a known receiver which is tighter coupling than an event even though the delivery mechanism is still asynchronous.

![An event sender knowing nothing about its receivers producing loose coupling compared to a command sender expecting a specific action from a known receiver producing tighter coupling](../images/spring-boot-microservices-a-to-z-event-vs-command/1788113880195-1880788.png)

---

## 10. Practical / Real-World Usage

A checkout flow shows event and command used together deliberately for their own distinct genuine purposes.

- A checkout flow needs both a fact to broadcast and an action to request
- OrderPlacedEvent is broadcast so any number of independent listeners can react
- ChargeCardCommand is sent specifically to one known payment service expecting that exact action to happen
- Both travel through the exact same broker mechanics with only their intent differing

![A checkout flow with OrderPlacedEvent broadcast to independent listeners and ChargeCard command sent to one specific payment service](../images/spring-boot-microservices-a-to-z-event-vs-command/1788113880801-712222487.png)

---

## 11. Error Handling & Troubleshooting

Most event versus command related problems come from naming a message against its actual genuine intent.

| Problem | Likely Cause | Fix |
|---|---|---|
| A message named as an event expects a specific action | The sender wanted a command but used past tense naming | Rename it imperatively as a command as covered in the basic implementation |
| A message named as a command gets broadcast to many independent listeners | The sender wanted an event but used imperative naming | Rename it as a past tense event instead |
| A team is confused about how tightly coupled two services are | The event versus command distinction was not applied deliberately | Classify each interaction explicitly as an event or a command |
| A command is sent to more than one unintended handler | It was routed through a topic rather than a queue | Route a genuine command through a queue matching its point to point intent |

> **Note**
> 
> Name a message according to its genuine intent. A past tense event announces something that already happened while an imperative command requests a specific action from a specific receiver.

---

## 12. Testing Performance & Security

### Testing

Verify a command reaches its intended single handler while an event reaches every independent subscriber.

### Performance

Performance characteristics come from the underlying queue or topic destination chosen rather than from the event versus command distinction itself.

### Security

A command carrying an expected specific action such as charging a card deserves the same careful authorization elsewhere in this course as any consequential operation.

---

## 13. Best Practices

- Name a message as a past tense event when it states a completed fact
- Name a message imperatively as a command when it requests a specific action
- Route commands through a queue and events through a topic as a natural fit
- Keep this distinction consistent across an entire codebase for clarity
- Apply the same naming discipline for custom events to commands too

### Key Takeaway

1. Event and command share the same underlying message mechanics
2. An event states a past tense fact with no known receiver while a command instructs a specific one
3. This maps naturally to topic and queue though it is a convention rather than a strict rule
4. This closing topic ties together the naming and coupling lens across this entire module and the previous one

