# Pub-Sub System

*Low Level Design Interview Practice › Infrastructure & Design Patterns*

Difficulty: **N/A** · Asked: **Medium** · Companies: Google, Amazon, Confluent · Full Access

Source: https://algorithmxlr8.io/lld-problems/pub-sub-system

## Content

## 1. Problem Statement

Design the core message routing engine behind a **publish-subscribe system** (the kind that powers Kafka topics or Google Cloud Pub/Sub). Two mechanics separate this from a plain direct-callback observer: **wildcard topic matching**, where a subscriber can subscribe to a pattern like "orders.*" and receive every message published under that family of topics, and **acknowledgment-based delivery**, where a message sits in a subscriber's own queue until explicitly acknowledged, gets redelivered if it times out, and is moved to a dead-letter list after too many failed attempts.- **Actors:** Publisher (publishes messages), Subscriber (subscribes to topic patterns and processes messages), PubSubService (the core orchestrator).
- **Scope:** exact and wildcard topic matching, per-subscriber message queues, acknowledgment, timeout-based redelivery, and dead-lettering.

The distinguishing mechanic is durable, acknowledged delivery: unlike a direct observer callback that fires once and forgets, a message here lives in a subscriber's queue until explicitly acknowledged, and an unacknowledged message is redelivered up to a fixed number of times before being set aside in a dead-letter list.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Subscribe to a topic pattern:** an exact topic name, or a wildcard pattern using a single-segment wildcard.
- **Publish a message:** route one copy to every subscriber with at least one matching subscription.
- **Receive a message:** a subscriber pulls the next pending message from its own queue, marking it in flight.
- **Acknowledge a message:** confirm successful processing, removing it from in-flight tracking.
- **Redeliver or dead-letter:** a message left unacknowledged past a timeout is redelivered up to a retry limit, then moved to a dead-letter list.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/pub-sub-system/1784926868357-894155684.png)

- **Scalability:** supporting many topics, subscribers, and in-flight messages must not require touching existing routing logic.
- **Extensibility:** a new matching rule (multi-level wildcards, regular expressions) should plug in without rewriting the service.
- **Maintainability:** matching, notification, and id creation are isolated in their own classes.
- **Performance:** routing a published message is proportional to the number of registered subscriptions.
- **Thread safety:** two concurrent receive calls on the same subscriber must never both dequeue the exact same message.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Should wildcards support multiple levels (matching a variable number of segments), or only a single segment at a time?
- Should message ordering be strictly preserved per subscriber, even across redeliveries?
- Is there a maximum queue size per subscriber, and what happens when it is exceeded?
- Should a subscriber be able to unsubscribe from a pattern, and how should in-flight messages for that pattern be handled?
- Is exactly-once delivery required, or is at-least-once, with the possibility of duplicate processing, acceptable?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- Wildcard patterns support a single-segment wildcard only, a pattern and a topic must have the same number of dot-separated segments to ever match.
- Delivery is at-least-once, a redelivered message may in principle be processed more than once by the same subscriber.
- Timeouts are modeled as an explicit tick counter advanced by the caller, rather than real wall-clock time, to keep behavior deterministic and testable.
- Subscriber queues are unbounded in this design, a maximum queue size and its overflow behavior are noted as a follow-up.
- A message is delivered to a subscriber at most once per publish call, even if more than one of that subscriber's patterns matches the topic.

---

## 6. Core Entities

The design centers on **three core entities**:

![](../images/pub-sub-system/1784926870673-445635599.png)

- **Message:** one published event, its topic, payload, and how many times it has been delivered.
- **Subscriber:** one consumer, with its own pending queue, in-flight tracking, and dead-letter list.
- **Subscription:** one topic pattern a subscriber has registered interest in.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/pub-sub-system/1784926872546-770877519.png)

- **Subscriber to Subscription** is one-to-many.
- **Message to Subscriber** is many-to-many at the routing level, but each subscriber tracks its own independent copy and lifecycle for a delivered message.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/pub-sub-system/1784926892633-101189639.png)

---

## 9. Design Patterns Used

Three patterns keep topic matching, notification, and id creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Topic Matching)

**Why needed:** an exact subscription and a wildcard subscription fundamentally disagree on how to compare a pattern against a topic, and that decision genuinely varies per subscription.

![](../images/pub-sub-system/1784926874415-194761816.png)

**Why it is the best fit:** a future multi-level wildcard or regular-expression matching rule is a new strategy implementation, with zero changes to the core routing logic in PubSubService. **What it solves:** it isolates pattern-matching rules from the shared, stable queueing and redelivery algorithm.

### 9.2 Observer Pattern (Notifications)

**Why needed:** a message being published, acknowledged, or dead-lettered are all events a real pub-sub deployment would want to react to (monitoring dashboards, alerting on dead letters).

![](../images/pub-sub-system/1784926876289-86169706.png)

**Why it is the best fit:** PubSubService does not need to know who is listening. **What it solves:** it decouples the core routing and redelivery workflow from side effects.

### 9.3 Factory Pattern (Id Creation)

**Why needed:** message id generation should not be scattered across calling code.

![](../images/pub-sub-system/1784926877993-404374629.png)

**Why it is the best fit:** every message is created through one consistent path. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **Message:** attributes messageId, topic, payload, deliveryCount; responsibility: represent one published event and its retry history.
- **Subscriber:** attributes subscriberId, topicPatterns, pendingQueue, inFlight, deadLetterList; responsibility: track one consumer's subscriptions and message lifecycle.
- **PubSubService:** the orchestrator; responsibility: route published messages, manage delivery and acknowledgment, and drive redelivery and dead-lettering.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/pub-sub-system/1784926880282-867002091.png)

- **TopicMatchingStrategy:** matches(pattern, topic): abstracts away exactly how a subscription pattern compares against a published topic.
- **DeliveryObserver:** onMessagePublished / onMessageAcknowledged / onMessageDeadLettered: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **wildcard match delivering a message**, a **message recovering via redelivery and a late acknowledgment**, and a **message exhausting its retries into the dead-letter list**.

### 12.1 Wildcard Match

![](../images/pub-sub-system/1784926894842-852763323.png)

### 12.2 Redelivery Then Success

![](../images/pub-sub-system/1784926896712-890561477.png)

### 12.3 Exhausted Retries Into Dead Letter

![](../images/pub-sub-system/1784926898454-495217833.png)

---

## 13. Important Workflows

The **publish-then-acknowledge-or-redeliver workflow**, alongside its dead-lettering branch, looks like this:

![](../images/pub-sub-system/1784926882056-480301470.png)

- **Happy path:** publish → matching subscribers are enqueued → each receives it → each acknowledges it before any timeout → done.
- **Recovery path:** publish → received but not acknowledged in time → redelivered, delivery count incremented → received again → acknowledged successfully this time.
- **Failure path:** publish → received but never acknowledged, even after redelivery → delivery count exceeds the retry limit → moved to the dead-letter list, no further redelivery attempted.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **subscribe(subscriberId, topicPattern):** registers interest in an exact topic or a wildcard pattern.
- **publish(topic, payload):** routes one message copy to every matching subscriber, returning how many subscribers matched.
- **receive(subscriberId):** dequeues the next pending message for a subscriber, marking it in flight.
- **acknowledge(subscriberId, messageId):** confirms successful processing of an in-flight message.
- **advanceTick() / checkForRedelivery():** advances the deterministic clock and sweeps for timed-out, unacknowledged messages.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/pub-sub-system/1784926885125-837816768.png)

- **InvalidTopicPatternException:** subscribe is called with a blank pattern.
- **EmptyQueueException:** receive is called on a subscriber with nothing currently pending.
- **InvalidAcknowledgmentException:** acknowledge references a message that is not currently in flight for that subscriber.

---

## 16. Concurrency Considerations

The **critical race** is two threads calling receive on the same subscriber at nearly the same moment.

![](../images/pub-sub-system/1784926886847-972197095.png)

Synchronizing the dequeue-and-mark-in-flight step per subscriber ensures two concurrent receive calls can never both walk away with the same message, which would otherwise let it be processed, and separately acknowledged, twice.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A multi-level wildcard or regular-expression matching rule is a new TopicMatchingStrategy implementation.
- A new notification channel (a monitoring dashboard, a dead-letter alert) is a new DeliveryObserver implementation.
- A bounded queue with an overflow policy can be added by checking size in publish before enqueueing.
- Unsubscribing can be added as a new method that simply removes a pattern from a subscriber's list, without touching the matching or redelivery logic.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** Subscriber tracks its own queue and lifecycle, TopicMatchingStrategy decides matching rules, DeliveryObserver reacts to events, each for one reason to change.
- **Open/Closed:** new matching rules or notification behavior extends via new classes, not edits to PubSubService.
- **Liskov Substitution:** any TopicMatchingStrategy or DeliveryObserver implementation can replace another without breaking the service.
- **Interface Segregation:** DeliveryObserver exposes only the three lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** PubSubService depends on the TopicMatchingStrategy and DeliveryObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- A topic with a different number of segments than a wildcard pattern never matches, even if every corresponding segment up to the shorter length would otherwise agree.
- A publish call that matches zero subscribers is not an error, it simply results in no messages being enqueued anywhere.
- A subscriber with two different patterns that both match the same published topic still receives exactly one copy of that message, not two.
- A message successfully acknowledged is removed from in-flight tracking immediately, so a later, stray redelivery sweep can never act on it.

---

## 20. Complexity Analysis

- **publish:** O(s) where s is the total number of registered subscriptions across every subscriber.
- **receive / acknowledge:** O(1) for the queue and in-flight map operations involved.
- **checkForRedelivery:** O(m) where m is the total number of currently in-flight messages across every subscriber.
- **Space:** O(subscribers + subscriptions + messages in flight and pending) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/pub-sub-system/1784926900228-172629677.png)

- MESSAGE_DELIVERY tracks the per-subscriber status of one message (pending, in flight, acknowledged, dead lettered) separately from the message itself.
- An index on MESSAGE_DELIVERY(subscriberId, status) speeds up finding a subscriber's next pending message.

---

## 22. Improvements & Follow-Up Questions

- Add multi-level wildcard support, matching a variable number of trailing segments.
- Add a bounded queue per subscriber with a configurable overflow policy.
- Support unsubscribing, with a defined policy for already in-flight messages under a removed pattern.
- In a distributed deployment, partition topics across multiple broker nodes rather than routing through a single in-process service.

---

## Complete Code Implementation

Message, Subscriber, and MessageIdFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        MessageIdFactory factory = new MessageIdFactory();
        Subscriber subscriber = new Subscriber("SubB");
        subscriber.addPattern("orders.*");
        Message first = new Message(factory.nextMessageId(), "orders.created", "Order123");
        Message second = new Message(factory.nextMessageId(), "orders.cancelled", "Order124");
        subscriber.enqueue(first);
        subscriber.enqueue(second);
        System.out.println(subscriber.getSubscriberId() + " listens to " + subscriber.getTopicPatterns().get(0));

        Message received = subscriber.dequeueFront();
        subscriber.markInFlight(received, 0);
        System.out.println("Received " + received.getMessageId() + " on " + received.getTopic() + " with payload " + received.getPayload());
        System.out.println("In flight " + received.getMessageId() + ": " + yesNo(subscriber.isInFlight(received.getMessageId())));

        subscriber.clearInFlight(received.getMessageId());
        received.incrementDeliveryCount();
        subscriber.requeueFront(received);
        System.out.println("Requeued " + received.getMessageId() + " after " + received.getDeliveryCount() + " failed delivery");
        System.out.println("In flight " + received.getMessageId() + ": " + yesNo(subscriber.isInFlight(received.getMessageId())));

        Message again = subscriber.dequeueFront();
        System.out.println("Next to receive: " + again.getMessageId());
        subscriber.addToDeadLetter(again);
        System.out.println("Dead letter size: " + subscriber.getDeadLetterList().size());
        System.out.println("Still pending: " + yesNo(subscriber.hasPending()));
    }

    private static String yesNo(boolean value) {
        return value ? "yes" : "no";
    }
}

// One published event, its topic, payload, and how many times it has been delivered.
class Message {
    private final String messageId;   // unique id, e.g. M1
    private final String topic;         // the topic it was published to
    private final String payload;         // the message body
    private int deliveryCount;              // how many times this has been delivered so far

    public Message(String messageId, String topic, String payload) {
        this.messageId = messageId; // store id
        this.topic = topic;           // store topic
        this.payload = payload;        // store payload
        this.deliveryCount = 0;          // never delivered yet
    }

    public String getMessageId() { return messageId; } // id getter
    public String getTopic() { return topic; }             // topic getter
    public String getPayload() { return payload; }            // payload getter
    public int getDeliveryCount() { return deliveryCount; }       // delivery count getter
    public void incrementDeliveryCount() { deliveryCount++; }        // bump delivery count on each redelivery
}

// One consumer, with its own pending queue, in-flight tracking, and dead-letter list.
class Subscriber {
    private final String subscriberId;                                                  // unique id
    private final java.util.List<String> topicPatterns = new java.util.ArrayList<>();       // registered patterns
    private final java.util.List<Message> pendingQueue = new java.util.LinkedList<>();         // messages waiting to be received
    private final java.util.Map<String, Integer> inFlightDeliveredAtTick = new java.util.LinkedHashMap<>(); // messageId -> tick it was delivered at
    private final java.util.Map<String, Message> inFlightMessages = new java.util.LinkedHashMap<>();           // messageId -> the message itself
    private final java.util.List<Message> deadLetterList = new java.util.ArrayList<>();                    // messages that exhausted their retries

    public Subscriber(String subscriberId) {
        this.subscriberId = subscriberId; // store id
    }

    public String getSubscriberId() { return subscriberId; }              // id getter
    public java.util.List<String> getTopicPatterns() { return topicPatterns; } // registered patterns getter
    public void addPattern(String pattern) { topicPatterns.add(pattern); }        // register a new pattern
    public void enqueue(Message message) { pendingQueue.add(message); }             // add a message to the back of the pending queue
    public boolean hasPending() { return !pendingQueue.isEmpty(); }                    // true if anything is waiting to be received
    public Message dequeueFront() { return ((java.util.LinkedList<Message>) pendingQueue).removeFirst(); } // remove and return the front message
    public void requeueFront(Message message) { ((java.util.LinkedList<Message>) pendingQueue).addFirst(message); } // put a message back at the front for priority redelivery
    public void markInFlight(Message message, int tick) {                                // record that a message is now awaiting acknowledgment
        inFlightMessages.put(message.getMessageId(), message);
        inFlightDeliveredAtTick.put(message.getMessageId(), tick);
    }
    public boolean isInFlight(String messageId) { return inFlightMessages.containsKey(messageId); } // check if a message is currently awaiting acknowledgment
    public void clearInFlight(String messageId) {                                          // remove a message from in-flight tracking
        inFlightMessages.remove(messageId);
        inFlightDeliveredAtTick.remove(messageId);
    }
    public java.util.Map<String, Message> getInFlightMessages() { return inFlightMessages; }     // full in-flight map getter
    public java.util.Map<String, Integer> getInFlightDeliveredAtTick() { return inFlightDeliveredAtTick; } // full delivered-at-tick map getter
    public void addToDeadLetter(Message message) { deadLetterList.add(message); }                  // move a message into the dead letter list
    public java.util.List<Message> getDeadLetterList() { return deadLetterList; }                     // dead letter list getter
}

// Creates sequential, correctly-prefixed ids for messages.
class MessageIdFactory {
    private int messageCounter = 0; // running id counter

    public String nextMessageId() {
        messageCounter++;               // bump id counter
        return "M" + messageCounter;      // e.g. M1
    }
}
```

**python**

```python
# One published event, its topic, payload, and how many times it has been delivered.
class Message:
    def __init__(self, message_id, topic, payload):
        self.message_id = message_id  # unique id, e.g. M1
        self.topic = topic              # the topic it was published to
        self.payload = payload            # the message body
        self.delivery_count = 0             # never delivered yet

    def increment_delivery_count(self):
        self.delivery_count += 1  # bump delivery count on each redelivery

# One consumer, with its own pending queue, in-flight tracking, and dead-letter list.
class Subscriber:
    def __init__(self, subscriber_id):
        self.subscriber_id = subscriber_id            # unique id
        self.topic_patterns = []                          # registered patterns
        self.pending_queue = []                              # messages waiting to be received
        self.in_flight_delivered_at_tick = {}                   # messageId -> tick it was delivered at
        self.in_flight_messages = {}                              # messageId -> the message itself
        self.dead_letter_list = []                                  # messages that exhausted their retries

    def add_pattern(self, pattern):
        self.topic_patterns.append(pattern)  # register a new pattern

    def enqueue(self, message):
        self.pending_queue.append(message)  # add a message to the back of the pending queue

    def has_pending(self):
        return len(self.pending_queue) > 0  # true if anything is waiting to be received

    def dequeue_front(self):
        return self.pending_queue.pop(0)  # remove and return the front message

    def requeue_front(self, message):
        self.pending_queue.insert(0, message)  # put a message back at the front for priority redelivery

    def mark_in_flight(self, message, tick):
        self.in_flight_messages[message.message_id] = message  # record that a message is now awaiting acknowledgment
        self.in_flight_delivered_at_tick[message.message_id] = tick

    def is_in_flight(self, message_id):
        return message_id in self.in_flight_messages  # check if a message is currently awaiting acknowledgment

    def clear_in_flight(self, message_id):
        del self.in_flight_messages[message_id]  # remove a message from in-flight tracking
        del self.in_flight_delivered_at_tick[message_id]

    def add_to_dead_letter(self, message):
        self.dead_letter_list.append(message)  # move a message into the dead letter list

# Creates sequential, correctly-prefixed ids for messages.
class MessageIdFactory:
    def __init__(self):
        self.message_counter = 0  # running id counter

    def next_message_id(self):
        self.message_counter += 1  # bump id counter
        return f"M{self.message_counter}"  # e.g. M1


def yes_no(value):
    return "yes" if value else "no"


def main():
    factory = MessageIdFactory()
    subscriber = Subscriber("SubB")
    subscriber.add_pattern("orders.*")
    first = Message(factory.next_message_id(), "orders.created", "Order123")
    second = Message(factory.next_message_id(), "orders.cancelled", "Order124")
    subscriber.enqueue(first)
    subscriber.enqueue(second)
    print(f"{subscriber.subscriber_id} listens to {subscriber.topic_patterns[0]}")

    received = subscriber.dequeue_front()
    subscriber.mark_in_flight(received, 0)
    print(f"Received {received.message_id} on {received.topic} with payload {received.payload}")
    print(f"In flight {received.message_id}: {yes_no(subscriber.is_in_flight(received.message_id))}")

    subscriber.clear_in_flight(received.message_id)
    received.increment_delivery_count()
    subscriber.requeue_front(received)
    print(f"Requeued {received.message_id} after {received.delivery_count} failed delivery")
    print(f"In flight {received.message_id}: {yes_no(subscriber.is_in_flight(received.message_id))}")

    again = subscriber.dequeue_front()
    print(f"Next to receive: {again.message_id}")
    subscriber.add_to_dead_letter(again)
    print(f"Dead letter size: {len(subscriber.dead_letter_list)}")
    print(f"Still pending: {yes_no(subscriber.has_pending())}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <deque>
#include <algorithm>
using namespace std;

// One published event, its topic, payload, and how many times it has been delivered.
class Message {
public:
    string messageId;    // unique id, e.g. M1
    string topic;           // the topic it was published to
    string payload;            // the message body
    int deliveryCount;             // how many times this has been delivered so far

    Message() : deliveryCount(0) {}
    Message(string id, string t, string p) : messageId(id), topic(t), payload(p), deliveryCount(0) {}
    // constructor stores id, topic, and payload, starting at zero deliveries

    void incrementDeliveryCount() { deliveryCount++; } // bump delivery count on each redelivery
};

// One consumer, with its own pending queue, in-flight tracking, and dead-letter list.
class Subscriber {
public:
    string subscriberId;                       // unique id
    vector<string> topicPatterns;                  // registered patterns
    deque<Message> pendingQueue;                       // messages waiting to be received
    map<string, int> inFlightDeliveredAtTick;             // messageId -> tick it was delivered at
    map<string, Message> inFlightMessages;                   // messageId -> the message itself
    vector<string> inFlightOrder;
    vector<Message> deadLetterList;                             // messages that exhausted their retries

    Subscriber() {}
    Subscriber(string id) : subscriberId(id) {} // constructor stores id

    void addPattern(string pattern) { topicPatterns.push_back(pattern); } // register a new pattern
    void enqueue(Message message) { pendingQueue.push_back(message); }      // add a message to the back of the pending queue
    bool hasPending() { return !pendingQueue.empty(); }                        // true if anything is waiting to be received

    Message dequeueFront() {                          // remove and return the front message
        Message front = pendingQueue.front();
        pendingQueue.pop_front();
        return front;
    }

    void requeueFront(Message message) { pendingQueue.push_front(message); } // put a message back at the front for priority redelivery

    void markInFlight(Message message, int tick) {          // record that a message is now awaiting acknowledgment
        if (inFlightMessages.find(message.messageId) == inFlightMessages.end()) inFlightOrder.push_back(message.messageId);
        inFlightMessages[message.messageId] = message;
        inFlightDeliveredAtTick[message.messageId] = tick;
    }

    bool isInFlight(string messageId) { return inFlightMessages.find(messageId) != inFlightMessages.end(); } // check if a message is currently awaiting acknowledgment

    void clearInFlight(string messageId) {          // remove a message from in-flight tracking
        inFlightMessages.erase(messageId);
        inFlightDeliveredAtTick.erase(messageId);
        inFlightOrder.erase(remove(inFlightOrder.begin(), inFlightOrder.end(), messageId), inFlightOrder.end());
    }

    void addToDeadLetter(Message message) { deadLetterList.push_back(message); } // move a message into the dead letter list
};

// Creates sequential, correctly-prefixed ids for messages.
class MessageIdFactory {
    int messageCounter = 0; // running id counter

public:
    string nextMessageId() {
        messageCounter++;                    // bump id counter
        return "M" + to_string(messageCounter); // e.g. M1
    }
};

string yesNo(bool value) {
    return value ? "yes" : "no";
}

int main() {
    MessageIdFactory factory;
    Subscriber subscriber("SubB");
    subscriber.addPattern("orders.*");
    Message first(factory.nextMessageId(), "orders.created", "Order123");
    Message second(factory.nextMessageId(), "orders.cancelled", "Order124");
    subscriber.enqueue(first);
    subscriber.enqueue(second);
    cout << subscriber.subscriberId << " listens to " << subscriber.topicPatterns[0] << endl;

    Message received = subscriber.dequeueFront();
    subscriber.markInFlight(received, 0);
    cout << "Received " << received.messageId << " on " << received.topic << " with payload " << received.payload << endl;
    cout << "In flight " << received.messageId << ": " << yesNo(subscriber.isInFlight(received.messageId)) << endl;

    subscriber.clearInFlight(received.messageId);
    received.incrementDeliveryCount();
    subscriber.requeueFront(received);
    cout << "Requeued " << received.messageId << " after " << received.deliveryCount << " failed delivery" << endl;
    cout << "In flight " << received.messageId << ": " << yesNo(subscriber.isInFlight(received.messageId)) << endl;

    Message again = subscriber.dequeueFront();
    cout << "Next to receive: " << again.messageId << endl;
    subscriber.addToDeadLetter(again);
    cout << "Dead letter size: " << subscriber.deadLetterList.size() << endl;
    cout << "Still pending: " << yesNo(subscriber.hasPending()) << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        MessageIdFactory factory = new MessageIdFactory();
        Subscriber subscriber = new Subscriber("SubB");
        subscriber.AddPattern("orders.*");
        Message first = new Message(factory.NextMessageId(), "orders.created", "Order123");
        Message second = new Message(factory.NextMessageId(), "orders.cancelled", "Order124");
        subscriber.Enqueue(first);
        subscriber.Enqueue(second);
        Console.WriteLine(subscriber.SubscriberId + " listens to " + subscriber.TopicPatterns[0]);

        Message received = subscriber.DequeueFront();
        subscriber.MarkInFlight(received, 0);
        Console.WriteLine("Received " + received.MessageId + " on " + received.Topic + " with payload " + received.Payload);
        Console.WriteLine("In flight " + received.MessageId + ": " + YesNo(subscriber.IsInFlight(received.MessageId)));

        subscriber.ClearInFlight(received.MessageId);
        received.IncrementDeliveryCount();
        subscriber.RequeueFront(received);
        Console.WriteLine("Requeued " + received.MessageId + " after " + received.DeliveryCount + " failed delivery");
        Console.WriteLine("In flight " + received.MessageId + ": " + YesNo(subscriber.IsInFlight(received.MessageId)));

        Message again = subscriber.DequeueFront();
        Console.WriteLine("Next to receive: " + again.MessageId);
        subscriber.AddToDeadLetter(again);
        Console.WriteLine("Dead letter size: " + subscriber.DeadLetterList.Count);
        Console.WriteLine("Still pending: " + YesNo(subscriber.HasPending()));
    }

    private static string YesNo(bool value)
    {
        return value ? "yes" : "no";
    }
}

class Message
{
    private readonly string messageId;
    private readonly string topic;
    private readonly string payload;
    private int deliveryCount;

    public Message(string messageId, string topic, string payload)
    {
        this.messageId = messageId;
        this.topic = topic;
        this.payload = payload;
        this.deliveryCount = 0;
    }

    public string MessageId { get { return messageId; } }
    public string Topic { get { return topic; } }
    public string Payload { get { return payload; } }
    public int DeliveryCount { get { return deliveryCount; } }
    public void IncrementDeliveryCount() { deliveryCount++; }
}

class Subscriber
{
    private readonly string subscriberId;
    private readonly List<string> topicPatterns = new List<string>();
    private readonly LinkedList<Message> pendingQueue = new LinkedList<Message>();
    private readonly Dictionary<string, int> inFlightDeliveredAtTick = new Dictionary<string, int>();
    private readonly Dictionary<string, Message> inFlightMessages = new Dictionary<string, Message>();
    private readonly List<string> inFlightOrder = new List<string>();
    private readonly List<Message> deadLetterList = new List<Message>();

    public Subscriber(string subscriberId)
    {
        this.subscriberId = subscriberId;
    }

    public string SubscriberId { get { return subscriberId; } }
    public List<string> TopicPatterns { get { return topicPatterns; } }
    public void AddPattern(string pattern) { topicPatterns.Add(pattern); }
    public void Enqueue(Message message) { pendingQueue.AddLast(message); }
    public bool HasPending() { return pendingQueue.Count > 0; }

    public Message DequeueFront()
    {
        Message front = pendingQueue.First.Value;
        pendingQueue.RemoveFirst();
        return front;
    }

    public void RequeueFront(Message message) { pendingQueue.AddFirst(message); }

    public void MarkInFlight(Message message, int tick)
    {
        if (!inFlightMessages.ContainsKey(message.MessageId))
        {
            inFlightOrder.Add(message.MessageId);
        }
        inFlightMessages[message.MessageId] = message;
        inFlightDeliveredAtTick[message.MessageId] = tick;
    }

    public bool IsInFlight(string messageId) { return inFlightMessages.ContainsKey(messageId); }

    public void ClearInFlight(string messageId)
    {
        inFlightMessages.Remove(messageId);
        inFlightDeliveredAtTick.Remove(messageId);
        inFlightOrder.Remove(messageId);
    }

    public List<string> InFlightOrder { get { return inFlightOrder; } }
    public Dictionary<string, Message> InFlightMessages { get { return inFlightMessages; } }
    public Dictionary<string, int> InFlightDeliveredAtTick { get { return inFlightDeliveredAtTick; } }
    public void AddToDeadLetter(Message message) { deadLetterList.Add(message); }
    public List<Message> DeadLetterList { get { return deadLetterList; } }
}

class MessageIdFactory
{
    private int messageCounter = 0;

    public string NextMessageId()
    {
        messageCounter++;
        return "M" + messageCounter;
    }
}

```

**go**

```go
package main

import "fmt"

type Message struct {
	messageID     string
	topic         string
	payload       string
	deliveryCount int
}

func NewMessage(messageID, topic, payload string) *Message {
	return &Message{messageID: messageID, topic: topic, payload: payload, deliveryCount: 0}
}

func (m *Message) MessageID() string { return m.messageID }

func (m *Message) Topic() string { return m.topic }

func (m *Message) Payload() string { return m.payload }

func (m *Message) DeliveryCount() int { return m.deliveryCount }

func (m *Message) IncrementDeliveryCount() { m.deliveryCount++ }

type Subscriber struct {
	subscriberID            string
	topicPatterns           []string
	pendingQueue            []*Message
	inFlightDeliveredAtTick map[string]int
	inFlightMessages        map[string]*Message
	inFlightOrder           []string
	deadLetterList          []*Message
}

func NewSubscriber(subscriberID string) *Subscriber {
	return &Subscriber{
		subscriberID:            subscriberID,
		inFlightDeliveredAtTick: make(map[string]int),
		inFlightMessages:        make(map[string]*Message),
	}
}

func (s *Subscriber) SubscriberID() string { return s.subscriberID }

func (s *Subscriber) TopicPatterns() []string { return s.topicPatterns }

func (s *Subscriber) AddPattern(pattern string) { s.topicPatterns = append(s.topicPatterns, pattern) }

func (s *Subscriber) Enqueue(message *Message) { s.pendingQueue = append(s.pendingQueue, message) }

func (s *Subscriber) HasPending() bool { return len(s.pendingQueue) > 0 }

func (s *Subscriber) DequeueFront() *Message {
	front := s.pendingQueue[0]
	s.pendingQueue = s.pendingQueue[1:]
	return front
}

func (s *Subscriber) RequeueFront(message *Message) {
	s.pendingQueue = append([]*Message{message}, s.pendingQueue...)
}

func (s *Subscriber) MarkInFlight(message *Message, tick int) {
	if _, ok := s.inFlightMessages[message.MessageID()]; !ok {
		s.inFlightOrder = append(s.inFlightOrder, message.MessageID())
	}
	s.inFlightMessages[message.MessageID()] = message
	s.inFlightDeliveredAtTick[message.MessageID()] = tick
}

func (s *Subscriber) IsInFlight(messageID string) bool {
	_, ok := s.inFlightMessages[messageID]
	return ok
}

func (s *Subscriber) ClearInFlight(messageID string) {
	delete(s.inFlightMessages, messageID)
	delete(s.inFlightDeliveredAtTick, messageID)
	for i, id := range s.inFlightOrder {
		if id == messageID {
			s.inFlightOrder = append(s.inFlightOrder[:i], s.inFlightOrder[i+1:]...)
			break
		}
	}
}

func (s *Subscriber) InFlightOrder() []string { return s.inFlightOrder }

func (s *Subscriber) InFlightMessages() map[string]*Message { return s.inFlightMessages }

func (s *Subscriber) InFlightDeliveredAtTick() map[string]int { return s.inFlightDeliveredAtTick }

func (s *Subscriber) AddToDeadLetter(message *Message) {
	s.deadLetterList = append(s.deadLetterList, message)
}

func (s *Subscriber) DeadLetterList() []*Message { return s.deadLetterList }

type MessageIdFactory struct {
	messageCounter int
}

func (f *MessageIdFactory) NextMessageID() string {
	f.messageCounter++
	return fmt.Sprintf("M%d", f.messageCounter)
}

func main() {
	factory := &MessageIdFactory{}
	subscriber := NewSubscriber("SubB")
	subscriber.AddPattern("orders.*")
	first := NewMessage(factory.NextMessageID(), "orders.created", "Order123")
	second := NewMessage(factory.NextMessageID(), "orders.cancelled", "Order124")
	subscriber.Enqueue(first)
	subscriber.Enqueue(second)
	fmt.Println(subscriber.SubscriberID() + " listens to " + subscriber.TopicPatterns()[0])

	received := subscriber.DequeueFront()
	subscriber.MarkInFlight(received, 0)
	fmt.Println("Received " + received.MessageID() + " on " + received.Topic() + " with payload " + received.Payload())
	fmt.Println("In flight " + received.MessageID() + ": " + yesNo(subscriber.IsInFlight(received.MessageID())))

	subscriber.ClearInFlight(received.MessageID())
	received.IncrementDeliveryCount()
	subscriber.RequeueFront(received)
	fmt.Printf("Requeued %s after %d failed delivery\n", received.MessageID(), received.DeliveryCount())
	fmt.Println("In flight " + received.MessageID() + ": " + yesNo(subscriber.IsInFlight(received.MessageID())))

	again := subscriber.DequeueFront()
	fmt.Println("Next to receive: " + again.MessageID())
	subscriber.AddToDeadLetter(again)
	fmt.Printf("Dead letter size: %d\n", len(subscriber.DeadLetterList()))
	fmt.Println("Still pending: " + yesNo(subscriber.HasPending()))
}

func yesNo(value bool) string {
	if value {
		return "yes"
	}
	return "no"
}

```

TopicMatchingStrategy, ExactTopicMatchingStrategy, WildcardTopicMatchingStrategy, DeliveryObserver and ConsoleDeliveryObserver:

**java**

```java
public class Main {
    public static void main(String[] args) {
        TopicMatchingStrategy exact = new ExactTopicMatchingStrategy();
        TopicMatchingStrategy wildcard = new WildcardTopicMatchingStrategy();
        check("exact", exact, "orders.created", "orders.created");
        check("exact", exact, "orders.*", "orders.created");
        check("wildcard", wildcard, "orders.*", "orders.created");
        check("wildcard", wildcard, "orders.*", "orders.created.urgent");
        check("wildcard", wildcard, "*.created", "payments.created");
        check("wildcard", wildcard, "payments.*", "orders.created");

        DeliveryObserver observer = new ConsoleDeliveryObserver();
        observer.onMessagePublished("orders.created", 2);
        observer.onMessageAcknowledged("SubA", "M1");
        observer.onMessageDeadLettered("SubB", new Message("M3", "orders.cancelled", "Order124"));
    }

    private static void check(String name, TopicMatchingStrategy strategy, String pattern, String topic) {
        String result = strategy.matches(pattern, topic) ? "match" : "no match";
        System.out.println(name + " " + pattern + " vs " + topic + ": " + result);
    }
}

// Strategy interface: how a subscription pattern compares against a published topic.
interface TopicMatchingStrategy {
    boolean matches(String pattern, String topic); // true if this pattern should receive this topic's messages
}

// The topic string must equal the pattern exactly.
class ExactTopicMatchingStrategy implements TopicMatchingStrategy {
    @Override
    public boolean matches(String pattern, String topic) {
        return pattern.equals(topic); // exact string equality, nothing more
    }
}

// Same segment count required, a star segment matches any single segment.
class WildcardTopicMatchingStrategy implements TopicMatchingStrategy {
    @Override
    public boolean matches(String pattern, String topic) {
        String[] patternParts = pattern.split("\\.");    // split the pattern into dot separated segments
        String[] topicParts = topic.split("\\.");           // split the topic the same way
        if (patternParts.length != topicParts.length) return false; // different segment counts never match
        for (int i = 0; i < patternParts.length; i++) {                // compare segment by segment
            if (!patternParts[i].equals("*") && !patternParts[i].equals(topicParts[i])) return false; // a non wildcard segment must match exactly
        }
        return true; // every segment agreed, or was a wildcard
    }
}

// Observer interface: reacts to pub-sub lifecycle events.
interface DeliveryObserver {
    void onMessagePublished(String topic, int matchedCount);            // a message was routed to some number of subscribers
    void onMessageAcknowledged(String subscriberId, String messageId);     // a subscriber confirmed successful processing
    void onMessageDeadLettered(String subscriberId, Message message);        // a message exhausted its retries
}

// Simple observer that prints events to the console.
class ConsoleDeliveryObserver implements DeliveryObserver {
    @Override
    public void onMessagePublished(String topic, int matchedCount) {
        System.out.println("Published to " + topic + ", matched " + matchedCount + " subscriber(s)");
    }

    @Override
    public void onMessageAcknowledged(String subscriberId, String messageId) {
        System.out.println("Acknowledged " + messageId + " for " + subscriberId);
    }

    @Override
    public void onMessageDeadLettered(String subscriberId, Message message) {
        System.out.println("Dead lettered " + message.getMessageId() + " for " + subscriberId);
    }
}

class Message {
    private final String messageId;
    private final String topic;
    private final String payload;

    public Message(String messageId, String topic, String payload) {
        this.messageId = messageId;
        this.topic = topic;
        this.payload = payload;
    }

    public String getMessageId() { return messageId; }
}

```

**python**

```python
class Message:
    def __init__(self, message_id, topic, payload):
        self.message_id = message_id
        self.topic = topic
        self.payload = payload


# Strategy interface: how a subscription pattern compares against a published topic.
class TopicMatchingStrategy:
    def matches(self, pattern, topic): raise NotImplementedError

# The topic string must equal the pattern exactly.
class ExactTopicMatchingStrategy(TopicMatchingStrategy):
    def matches(self, pattern, topic):
        return pattern == topic  # exact string equality, nothing more

# Same segment count required, a star segment matches any single segment.
class WildcardTopicMatchingStrategy(TopicMatchingStrategy):
    def matches(self, pattern, topic):
        pattern_parts = pattern.split(".")   # split the pattern into dot separated segments
        topic_parts = topic.split(".")          # split the topic the same way
        if len(pattern_parts) != len(topic_parts):
            return False  # different segment counts never match
        for i in range(len(pattern_parts)):  # compare segment by segment
            if pattern_parts[i] != "*" and pattern_parts[i] != topic_parts[i]:
                return False  # a non wildcard segment must match exactly
        return True  # every segment agreed, or was a wildcard

# Observer interface: reacts to pub-sub lifecycle events.
class DeliveryObserver:
    def on_message_published(self, topic, matched_count): raise NotImplementedError
    def on_message_acknowledged(self, subscriber_id, message_id): raise NotImplementedError
    def on_message_dead_lettered(self, subscriber_id, message): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleDeliveryObserver(DeliveryObserver):
    def on_message_published(self, topic, matched_count):
        print(f"Published to {topic}, matched {matched_count} subscriber(s)")

    def on_message_acknowledged(self, subscriber_id, message_id):
        print(f"Acknowledged {message_id} for {subscriber_id}")

    def on_message_dead_lettered(self, subscriber_id, message):
        print(f"Dead lettered {message.message_id} for {subscriber_id}")


def check(name, strategy, pattern, topic):
    result = "match" if strategy.matches(pattern, topic) else "no match"
    print(f"{name} {pattern} vs {topic}: {result}")


def main():
    exact = ExactTopicMatchingStrategy()
    wildcard = WildcardTopicMatchingStrategy()
    check("exact", exact, "orders.created", "orders.created")
    check("exact", exact, "orders.*", "orders.created")
    check("wildcard", wildcard, "orders.*", "orders.created")
    check("wildcard", wildcard, "orders.*", "orders.created.urgent")
    check("wildcard", wildcard, "*.created", "payments.created")
    check("wildcard", wildcard, "payments.*", "orders.created")

    observer = ConsoleDeliveryObserver()
    observer.on_message_published("orders.created", 2)
    observer.on_message_acknowledged("SubA", "M1")
    observer.on_message_dead_lettered("SubB", Message("M3", "orders.cancelled", "Order124"))


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <vector>
#include <sstream>
#include <iostream>
using namespace std;

class Message {
public:
    string messageId;
    string topic;
    string payload;

    Message(string id, string t, string p) : messageId(id), topic(t), payload(p) {}
};

// Splits a dot separated string into its segments.
vector<string> splitBySegment(const string& value) {
    vector<string> parts;              // accumulated segments
    stringstream stream(value);           // stream over the input
    string segment;                          // one segment at a time
    while (getline(stream, segment, '.')) parts.push_back(segment); // split on every dot
    return parts; // the full list of segments
}

// Strategy interface: how a subscription pattern compares against a published topic.
class TopicMatchingStrategy {
public:
    virtual bool matches(const string& pattern, const string& topic) = 0;
    virtual ~TopicMatchingStrategy() {}
};

// The topic string must equal the pattern exactly.
class ExactTopicMatchingStrategy : public TopicMatchingStrategy {
public:
    bool matches(const string& pattern, const string& topic) override {
        return pattern == topic; // exact string equality, nothing more
    }
};

// Same segment count required, a star segment matches any single segment.
class WildcardTopicMatchingStrategy : public TopicMatchingStrategy {
public:
    bool matches(const string& pattern, const string& topic) override {
        vector<string> patternParts = splitBySegment(pattern);    // split the pattern into dot separated segments
        vector<string> topicParts = splitBySegment(topic);           // split the topic the same way
        if (patternParts.size() != topicParts.size()) return false;     // different segment counts never match
        for (size_t i = 0; i < patternParts.size(); i++) {                  // compare segment by segment
            if (patternParts[i] != "*" && patternParts[i] != topicParts[i]) return false; // a non wildcard segment must match exactly
        }
        return true; // every segment agreed, or was a wildcard
    }
};

// Observer interface: reacts to pub-sub lifecycle events.
class DeliveryObserver {
public:
    virtual void onMessagePublished(const string& topic, int matchedCount) = 0;
    virtual void onMessageAcknowledged(const string& subscriberId, const string& messageId) = 0;
    virtual void onMessageDeadLettered(const string& subscriberId, const Message& message) = 0;
    virtual ~DeliveryObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleDeliveryObserver : public DeliveryObserver {
public:
    void onMessagePublished(const string& topic, int matchedCount) override {
        cout << "Published to " << topic << ", matched " << matchedCount << " subscriber(s)" << endl;
    }
    void onMessageAcknowledged(const string& subscriberId, const string& messageId) override {
        cout << "Acknowledged " << messageId << " for " << subscriberId << endl;
    }
    void onMessageDeadLettered(const string& subscriberId, const Message& message) override {
        cout << "Dead lettered " << message.messageId << " for " << subscriberId << endl;
    }
};

void check(const string& name, TopicMatchingStrategy& strategy, const string& pattern, const string& topic) {
    string result = strategy.matches(pattern, topic) ? "match" : "no match";
    cout << name << " " << pattern << " vs " << topic << ": " << result << endl;
}

int main() {
    ExactTopicMatchingStrategy exact;
    WildcardTopicMatchingStrategy wildcard;
    check("exact", exact, "orders.created", "orders.created");
    check("exact", exact, "orders.*", "orders.created");
    check("wildcard", wildcard, "orders.*", "orders.created");
    check("wildcard", wildcard, "orders.*", "orders.created.urgent");
    check("wildcard", wildcard, "*.created", "payments.created");
    check("wildcard", wildcard, "payments.*", "orders.created");

    ConsoleDeliveryObserver console;
    DeliveryObserver& observer = console;
    observer.onMessagePublished("orders.created", 2);
    observer.onMessageAcknowledged("SubA", "M1");
    observer.onMessageDeadLettered("SubB", Message("M3", "orders.cancelled", "Order124"));
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        TopicMatchingStrategy exact = new ExactTopicMatchingStrategy();
        TopicMatchingStrategy wildcard = new WildcardTopicMatchingStrategy();
        Check("exact", exact, "orders.created", "orders.created");
        Check("exact", exact, "orders.*", "orders.created");
        Check("wildcard", wildcard, "orders.*", "orders.created");
        Check("wildcard", wildcard, "orders.*", "orders.created.urgent");
        Check("wildcard", wildcard, "*.created", "payments.created");
        Check("wildcard", wildcard, "payments.*", "orders.created");

        DeliveryObserver observer = new ConsoleDeliveryObserver();
        observer.OnMessagePublished("orders.created", 2);
        observer.OnMessageAcknowledged("SubA", "M1");
        observer.OnMessageDeadLettered("SubB", new Message("M3", "orders.cancelled", "Order124"));
    }

    private static void Check(string name, TopicMatchingStrategy strategy, string pattern, string topic)
    {
        string result = strategy.Matches(pattern, topic) ? "match" : "no match";
        Console.WriteLine(name + " " + pattern + " vs " + topic + ": " + result);
    }
}

interface TopicMatchingStrategy
{
    bool Matches(string pattern, string topic);
}

class ExactTopicMatchingStrategy : TopicMatchingStrategy
{
    public bool Matches(string pattern, string topic)
    {
        return pattern == topic;
    }
}

class WildcardTopicMatchingStrategy : TopicMatchingStrategy
{
    public bool Matches(string pattern, string topic)
    {
        string[] patternParts = pattern.Split('.');
        string[] topicParts = topic.Split('.');
        if (patternParts.Length != topicParts.Length) return false;
        for (int i = 0; i < patternParts.Length; i++)
        {
            if (patternParts[i] != "*" && patternParts[i] != topicParts[i]) return false;
        }
        return true;
    }
}

interface DeliveryObserver
{
    void OnMessagePublished(string topic, int matchedCount);
    void OnMessageAcknowledged(string subscriberId, string messageId);
    void OnMessageDeadLettered(string subscriberId, Message message);
}

class ConsoleDeliveryObserver : DeliveryObserver
{
    public void OnMessagePublished(string topic, int matchedCount)
    {
        Console.WriteLine("Published to " + topic + ", matched " + matchedCount + " subscriber(s)");
    }

    public void OnMessageAcknowledged(string subscriberId, string messageId)
    {
        Console.WriteLine("Acknowledged " + messageId + " for " + subscriberId);
    }

    public void OnMessageDeadLettered(string subscriberId, Message message)
    {
        Console.WriteLine("Dead lettered " + message.MessageId + " for " + subscriberId);
    }
}

class Message
{
    private readonly string messageId;
    private readonly string topic;
    private readonly string payload;

    public Message(string messageId, string topic, string payload)
    {
        this.messageId = messageId;
        this.topic = topic;
        this.payload = payload;
    }

    public string MessageId { get { return messageId; } }
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type Message struct {
	messageID string
	topic     string
	payload   string
}

func NewMessage(messageID, topic, payload string) *Message {
	return &Message{messageID: messageID, topic: topic, payload: payload}
}

func (m *Message) MessageID() string { return m.messageID }

type TopicMatchingStrategy interface {
	Matches(pattern, topic string) bool
}

type ExactTopicMatchingStrategy struct{}

func (s *ExactTopicMatchingStrategy) Matches(pattern, topic string) bool {
	return pattern == topic
}

type WildcardTopicMatchingStrategy struct{}

func (s *WildcardTopicMatchingStrategy) Matches(pattern, topic string) bool {
	patternParts := strings.Split(pattern, ".")
	topicParts := strings.Split(topic, ".")
	if len(patternParts) != len(topicParts) {
		return false
	}
	for i := 0; i < len(patternParts); i++ {
		if patternParts[i] != "*" && patternParts[i] != topicParts[i] {
			return false
		}
	}
	return true
}

type DeliveryObserver interface {
	OnMessagePublished(topic string, matchedCount int)
	OnMessageAcknowledged(subscriberID, messageID string)
	OnMessageDeadLettered(subscriberID string, message *Message)
}

type ConsoleDeliveryObserver struct{}

func (o *ConsoleDeliveryObserver) OnMessagePublished(topic string, matchedCount int) {
	fmt.Printf("Published to %s, matched %d subscriber(s)\n", topic, matchedCount)
}

func (o *ConsoleDeliveryObserver) OnMessageAcknowledged(subscriberID, messageID string) {
	fmt.Printf("Acknowledged %s for %s\n", messageID, subscriberID)
}

func (o *ConsoleDeliveryObserver) OnMessageDeadLettered(subscriberID string, message *Message) {
	fmt.Printf("Dead lettered %s for %s\n", message.MessageID(), subscriberID)
}

func main() {
	var exact TopicMatchingStrategy = &ExactTopicMatchingStrategy{}
	var wildcard TopicMatchingStrategy = &WildcardTopicMatchingStrategy{}
	check("exact", exact, "orders.created", "orders.created")
	check("exact", exact, "orders.*", "orders.created")
	check("wildcard", wildcard, "orders.*", "orders.created")
	check("wildcard", wildcard, "orders.*", "orders.created.urgent")
	check("wildcard", wildcard, "*.created", "payments.created")
	check("wildcard", wildcard, "payments.*", "orders.created")

	var observer DeliveryObserver = &ConsoleDeliveryObserver{}
	observer.OnMessagePublished("orders.created", 2)
	observer.OnMessageAcknowledged("SubA", "M1")
	observer.OnMessageDeadLettered("SubB", NewMessage("M3", "orders.cancelled", "Order124"))
}

func check(name string, strategy TopicMatchingStrategy, pattern, topic string) {
	result := "no match"
	if strategy.Matches(pattern, topic) {
		result = "match"
	}
	fmt.Println(name + " " + pattern + " vs " + topic + ": " + result)
}

```

PubSubService, including publish, receive, acknowledge, and the redelivery sweep:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        PubSubService service = new PubSubService(1, 2);
        service.addObserver(new ConsoleDeliveryObserver());
        MessageIdFactory factory = new MessageIdFactory();

        service.subscribe("SubA", "orders.created");
        service.subscribe("SubB", "orders.*");

        service.publish("orders.created", "Order123", factory);
        service.publish("payments.settled", "Pay9", factory);

        Message forA = service.receive("SubA");
        service.acknowledge("SubA", forA.getMessageId());

        service.receive("SubB");
        service.advanceTick();
        service.advanceTick();
        service.checkForRedelivery();

        Message again = service.receive("SubB");
        System.out.println("Redelivered " + again.getMessageId() + " to SubB, delivery count " + again.getDeliveryCount());

        service.advanceTick();
        service.advanceTick();
        service.checkForRedelivery();

        System.out.println("Dead letter count for SubB: " + service.subscriberFor("SubB").getDeadLetterList().size());
    }
}

// Custom exceptions for the realistic failure modes.
class InvalidTopicPatternException extends RuntimeException {
    public InvalidTopicPatternException(String msg) { super(msg); }
}
class EmptyQueueException extends RuntimeException {
    public EmptyQueueException(String msg) { super(msg); }
}
class InvalidAcknowledgmentException extends RuntimeException {
    public InvalidAcknowledgmentException(String msg) { super(msg); }
}

// The core message routing engine tying every piece together.
class PubSubService {
    private final java.util.Map<String, Subscriber> subscribers = new java.util.LinkedHashMap<>(); // subscriberId -> Subscriber
    private final java.util.List<DeliveryObserver> observers = new java.util.ArrayList<>();      // listeners
    private final ExactTopicMatchingStrategy exactStrategy = new ExactTopicMatchingStrategy();       // reused exact matcher
    private final WildcardTopicMatchingStrategy wildcardStrategy = new WildcardTopicMatchingStrategy(); // reused wildcard matcher
    private int currentTick = 0;                                                                          // deterministic logical clock
    private final int maxRetries;                                                                            // redelivery attempts allowed before dead lettering
    private final int timeoutTicks;                                                                             // ticks an in-flight message may wait before timing out

    public PubSubService(int maxRetries, int timeoutTicks) {
        this.maxRetries = maxRetries;       // store retry limit
        this.timeoutTicks = timeoutTicks;     // store timeout window
    }

    public void addObserver(DeliveryObserver observer) { observers.add(observer); } // register a listener

    public Subscriber subscriberFor(String subscriberId) {
        return subscribers.computeIfAbsent(subscriberId, Subscriber::new); // create the subscriber on first use
    }

    private TopicMatchingStrategy strategyFor(String pattern) {
        return pattern.contains("*") ? wildcardStrategy : exactStrategy; // a wildcard character selects the wildcard strategy
    }

    // Registers interest in an exact topic or a wildcard pattern.
    public void subscribe(String subscriberId, String pattern) {
        if (pattern == null || pattern.trim().isEmpty()) { // blank patterns are not allowed
            throw new InvalidTopicPatternException("Topic pattern must not be blank");
        }
        subscriberFor(subscriberId).addPattern(pattern); // register the pattern
    }

    // Routes one message copy to every subscriber with at least one matching subscription.
    public int publish(String topic, String payload, MessageIdFactory factory) {
        int matchedCount = 0;                                                          // how many subscribers matched
        for (Subscriber subscriber : subscribers.values()) {                              // scan every registered subscriber
            boolean matched = false;                                                         // has this subscriber already matched this publish
            for (String pattern : subscriber.getTopicPatterns()) {                              // scan every one of their patterns
                if (strategyFor(pattern).matches(pattern, topic)) { matched = true; break; }        // one match is enough
            }
            if (matched) {                                                                        // enqueue exactly one copy for this subscriber
                Message message = new Message(factory.nextMessageId(), topic, payload);
                subscriber.enqueue(message);
                matchedCount++;
            }
        }
        for (DeliveryObserver obs : observers) obs.onMessagePublished(topic, matchedCount); // notify
        return matchedCount; // how many subscribers received a copy
    }

    // Dequeues the next pending message for a subscriber, marking it in flight.
    public synchronized Message receive(String subscriberId) {
        Subscriber subscriber = subscriberFor(subscriberId);          // the subscriber pulling a message
        if (!subscriber.hasPending()) {                                  // nothing waiting
            throw new EmptyQueueException("No pending messages for " + subscriberId);
        }
        Message message = subscriber.dequeueFront();                        // take the front of the queue
        subscriber.markInFlight(message, currentTick);                         // start tracking it as awaiting acknowledgment
        return message; // hand back the message now in flight
    }

    // Confirms successful processing of an in-flight message.
    public void acknowledge(String subscriberId, String messageId) {
        Subscriber subscriber = subscriberFor(subscriberId);          // the subscriber acknowledging
        if (!subscriber.isInFlight(messageId)) {                         // this message is not currently awaiting acknowledgment
            throw new InvalidAcknowledgmentException(messageId + " is not in flight for " + subscriberId);
        }
        subscriber.clearInFlight(messageId);                                 // done, stop tracking it
        for (DeliveryObserver obs : observers) obs.onMessageAcknowledged(subscriberId, messageId); // notify
    }

    public void advanceTick() { currentTick++; } // advances the deterministic logical clock by one step

    // Sweeps every subscriber's in-flight messages, redelivering or dead-lettering anything that has timed out.
    public void checkForRedelivery() {
        for (Subscriber subscriber : subscribers.values()) {                                                       // scan every subscriber
            java.util.List<String> timedOut = new java.util.ArrayList<>();                                             // ids that have timed out this sweep
            for (java.util.Map.Entry<String, Integer> entry : subscriber.getInFlightDeliveredAtTick().entrySet()) {        // scan every in-flight message
                if (currentTick-entry.getValue() >= timeoutTicks) timedOut.add(entry.getKey()); // this one has waited too long
            }
            for (String messageId : timedOut) {                                                                          // handle each timed out message
                Message message = subscriber.getInFlightMessages().get(messageId);                                          // the message itself
                subscriber.clearInFlight(messageId);                                                                           // no longer in flight
                message.incrementDeliveryCount();                                                                                // this counts as a failed attempt
                if (message.getDeliveryCount() > maxRetries) {                                                                     // retries exhausted
                    subscriber.addToDeadLetter(message);                                                                              // set it aside permanently
                    for (DeliveryObserver obs : observers) obs.onMessageDeadLettered(subscriber.getSubscriberId(), message);
                } else {                                                                                                              // still has attempts left
                    subscriber.requeueFront(message);                                                                                    // redeliver it next
                }
            }
        }
    }
}

class Message {
    private final String messageId;
    private final String topic;
    private final String payload;
    private int deliveryCount;

    public Message(String messageId, String topic, String payload) {
        this.messageId = messageId;
        this.topic = topic;
        this.payload = payload;
        this.deliveryCount = 0;
    }

    public String getMessageId() { return messageId; }
    public String getTopic() { return topic; }
    public String getPayload() { return payload; }
    public int getDeliveryCount() { return deliveryCount; }
    public void incrementDeliveryCount() { deliveryCount++; }
}

class Subscriber {
    private final String subscriberId;
    private final List<String> topicPatterns = new ArrayList<>();
    private final LinkedList<Message> pendingQueue = new LinkedList<>();
    private final Map<String, Integer> inFlightDeliveredAtTick = new LinkedHashMap<>();
    private final Map<String, Message> inFlightMessages = new LinkedHashMap<>();
    private final List<Message> deadLetterList = new ArrayList<>();

    public Subscriber(String subscriberId) {
        this.subscriberId = subscriberId;
    }

    public String getSubscriberId() { return subscriberId; }
    public List<String> getTopicPatterns() { return topicPatterns; }
    public void addPattern(String pattern) { topicPatterns.add(pattern); }
    public void enqueue(Message message) { pendingQueue.add(message); }
    public boolean hasPending() { return !pendingQueue.isEmpty(); }
    public Message dequeueFront() { return pendingQueue.removeFirst(); }
    public void requeueFront(Message message) { pendingQueue.addFirst(message); }
    public void markInFlight(Message message, int tick) {
        inFlightMessages.put(message.getMessageId(), message);
        inFlightDeliveredAtTick.put(message.getMessageId(), tick);
    }
    public boolean isInFlight(String messageId) { return inFlightMessages.containsKey(messageId); }
    public void clearInFlight(String messageId) {
        inFlightMessages.remove(messageId);
        inFlightDeliveredAtTick.remove(messageId);
    }
    public Map<String, Message> getInFlightMessages() { return inFlightMessages; }
    public Map<String, Integer> getInFlightDeliveredAtTick() { return inFlightDeliveredAtTick; }
    public void addToDeadLetter(Message message) { deadLetterList.add(message); }
    public List<Message> getDeadLetterList() { return deadLetterList; }
}

class MessageIdFactory {
    private int messageCounter = 0;

    public String nextMessageId() {
        messageCounter++;
        return "M" + messageCounter;
    }
}

interface TopicMatchingStrategy {
    boolean matches(String pattern, String topic);
}

class ExactTopicMatchingStrategy implements TopicMatchingStrategy {
    @Override
    public boolean matches(String pattern, String topic) {
        return pattern.equals(topic);
    }
}

class WildcardTopicMatchingStrategy implements TopicMatchingStrategy {
    @Override
    public boolean matches(String pattern, String topic) {
        String[] patternParts = pattern.split("\\.");
        String[] topicParts = topic.split("\\.");
        if (patternParts.length != topicParts.length) return false;
        for (int i = 0; i < patternParts.length; i++) {
            if (!patternParts[i].equals("*") && !patternParts[i].equals(topicParts[i])) return false;
        }
        return true;
    }
}

interface DeliveryObserver {
    void onMessagePublished(String topic, int matchedCount);
    void onMessageAcknowledged(String subscriberId, String messageId);
    void onMessageDeadLettered(String subscriberId, Message message);
}

class ConsoleDeliveryObserver implements DeliveryObserver {
    @Override
    public void onMessagePublished(String topic, int matchedCount) {
        System.out.println("Published to " + topic + ", matched " + matchedCount + " subscriber(s)");
    }

    @Override
    public void onMessageAcknowledged(String subscriberId, String messageId) {
        System.out.println("Acknowledged " + messageId + " for " + subscriberId);
    }

    @Override
    public void onMessageDeadLettered(String subscriberId, Message message) {
        System.out.println("Dead lettered " + message.getMessageId() + " for " + subscriberId);
    }
}

```

**python**

```python
class Message:
    def __init__(self, message_id, topic, payload):
        self.message_id = message_id
        self.topic = topic
        self.payload = payload
        self.delivery_count = 0

    def increment_delivery_count(self):
        self.delivery_count += 1

class Subscriber:
    def __init__(self, subscriber_id):
        self.subscriber_id = subscriber_id
        self.topic_patterns = []
        self.pending_queue = []
        self.in_flight_delivered_at_tick = {}
        self.in_flight_messages = {}
        self.dead_letter_list = []

    def add_pattern(self, pattern):
        self.topic_patterns.append(pattern)

    def enqueue(self, message):
        self.pending_queue.append(message)

    def has_pending(self):
        return len(self.pending_queue) > 0

    def dequeue_front(self):
        return self.pending_queue.pop(0)

    def requeue_front(self, message):
        self.pending_queue.insert(0, message)

    def mark_in_flight(self, message, tick):
        self.in_flight_messages[message.message_id] = message
        self.in_flight_delivered_at_tick[message.message_id] = tick

    def is_in_flight(self, message_id):
        return message_id in self.in_flight_messages

    def clear_in_flight(self, message_id):
        del self.in_flight_messages[message_id]
        del self.in_flight_delivered_at_tick[message_id]

    def add_to_dead_letter(self, message):
        self.dead_letter_list.append(message)

class MessageIdFactory:
    def __init__(self):
        self.message_counter = 0

    def next_message_id(self):
        self.message_counter += 1
        return f"M{self.message_counter}"

class TopicMatchingStrategy:
    def matches(self, pattern, topic): raise NotImplementedError

class ExactTopicMatchingStrategy(TopicMatchingStrategy):
    def matches(self, pattern, topic):
        return pattern == topic

class WildcardTopicMatchingStrategy(TopicMatchingStrategy):
    def matches(self, pattern, topic):
        pattern_parts = pattern.split(".")
        topic_parts = topic.split(".")
        if len(pattern_parts) != len(topic_parts):
            return False
        for i in range(len(pattern_parts)):
            if pattern_parts[i] != "*" and pattern_parts[i] != topic_parts[i]:
                return False
        return True

class DeliveryObserver:
    def on_message_published(self, topic, matched_count): raise NotImplementedError
    def on_message_acknowledged(self, subscriber_id, message_id): raise NotImplementedError
    def on_message_dead_lettered(self, subscriber_id, message): raise NotImplementedError

class ConsoleDeliveryObserver(DeliveryObserver):
    def on_message_published(self, topic, matched_count):
        print(f"Published to {topic}, matched {matched_count} subscriber(s)")

    def on_message_acknowledged(self, subscriber_id, message_id):
        print(f"Acknowledged {message_id} for {subscriber_id}")

    def on_message_dead_lettered(self, subscriber_id, message):
        print(f"Dead lettered {message.message_id} for {subscriber_id}")


# Custom exceptions for the realistic failure modes.
class InvalidTopicPatternException(Exception): pass
class EmptyQueueException(Exception): pass
class InvalidAcknowledgmentException(Exception): pass

# The core message routing engine tying every piece together.
class PubSubService:
    def __init__(self, max_retries, timeout_ticks):
        self.subscribers = {}      # subscriberId -> Subscriber
        self.observers = []           # listeners
        self.exact_strategy = ExactTopicMatchingStrategy()      # reused exact matcher
        self.wildcard_strategy = WildcardTopicMatchingStrategy()  # reused wildcard matcher
        self.current_tick = 0                                       # deterministic logical clock
        self.max_retries = max_retries                                 # redelivery attempts allowed before dead lettering
        self.timeout_ticks = timeout_ticks                                # ticks an in-flight message may wait before timing out

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def subscriber_for(self, subscriber_id):
        if subscriber_id not in self.subscribers:
            self.subscribers[subscriber_id] = Subscriber(subscriber_id)  # create the subscriber on first use
        return self.subscribers[subscriber_id]

    def _strategy_for(self, pattern):
        return self.wildcard_strategy if "*" in pattern else self.exact_strategy  # a wildcard character selects the wildcard strategy

    def subscribe(self, subscriber_id, pattern):
        if pattern is None or pattern.strip() == "":  # blank patterns are not allowed
            raise InvalidTopicPatternException("Topic pattern must not be blank")
        self.subscriber_for(subscriber_id).add_pattern(pattern)  # register the pattern

    def publish(self, topic, payload, factory):
        matched_count = 0  # how many subscribers matched
        for subscriber in self.subscribers.values():  # scan every registered subscriber
            matched = False  # has this subscriber already matched this publish
            for pattern in subscriber.topic_patterns:  # scan every one of their patterns
                if self._strategy_for(pattern).matches(pattern, topic):
                    matched = True
                    break  # one match is enough
            if matched:  # enqueue exactly one copy for this subscriber
                message = Message(factory.next_message_id(), topic, payload)
                subscriber.enqueue(message)
                matched_count += 1
        for obs in self.observers:
            obs.on_message_published(topic, matched_count)  # notify
        return matched_count  # how many subscribers received a copy

    def receive(self, subscriber_id):
        subscriber = self.subscriber_for(subscriber_id)  # the subscriber pulling a message
        if not subscriber.has_pending():  # nothing waiting
            raise EmptyQueueException(f"No pending messages for {subscriber_id}")
        message = subscriber.dequeue_front()  # take the front of the queue
        subscriber.mark_in_flight(message, self.current_tick)  # start tracking it as awaiting acknowledgment
        return message  # hand back the message now in flight

    def acknowledge(self, subscriber_id, message_id):
        subscriber = self.subscriber_for(subscriber_id)  # the subscriber acknowledging
        if not subscriber.is_in_flight(message_id):  # this message is not currently awaiting acknowledgment
            raise InvalidAcknowledgmentException(f"{message_id} is not in flight for {subscriber_id}")
        subscriber.clear_in_flight(message_id)  # done, stop tracking it
        for obs in self.observers:
            obs.on_message_acknowledged(subscriber_id, message_id)  # notify

    def advance_tick(self):
        self.current_tick += 1  # advances the deterministic logical clock by one step

    def check_for_redelivery(self):
        for subscriber in self.subscribers.values():  # scan every subscriber
            timed_out = []  # ids that have timed out this sweep
            for message_id, delivered_at in subscriber.in_flight_delivered_at_tick.items():  # scan every in-flight message
                if self.current_tick-delivered_at >= self.timeout_ticks:
                    timed_out.append(message_id)  # this one has waited too long
            for message_id in timed_out:  # handle each timed out message
                message = subscriber.in_flight_messages[message_id]  # the message itself
                subscriber.clear_in_flight(message_id)  # no longer in flight
                message.increment_delivery_count()  # this counts as a failed attempt
                if message.delivery_count > self.max_retries:  # retries exhausted
                    subscriber.add_to_dead_letter(message)  # set it aside permanently
                    for obs in self.observers:
                        obs.on_message_dead_lettered(subscriber.subscriber_id, message)
                else:  # still has attempts left
                    subscriber.requeue_front(message)  # redeliver it next


def main():
    service = PubSubService(1, 2)
    service.add_observer(ConsoleDeliveryObserver())
    factory = MessageIdFactory()

    service.subscribe("SubA", "orders.created")
    service.subscribe("SubB", "orders.*")

    service.publish("orders.created", "Order123", factory)
    service.publish("payments.settled", "Pay9", factory)

    for_a = service.receive("SubA")
    service.acknowledge("SubA", for_a.message_id)

    service.receive("SubB")
    service.advance_tick()
    service.advance_tick()
    service.check_for_redelivery()

    again = service.receive("SubB")
    print(f"Redelivered {again.message_id} to SubB, delivery count {again.delivery_count}")

    service.advance_tick()
    service.advance_tick()
    service.check_for_redelivery()

    print(f"Dead letter count for SubB: {len(service.subscriber_for('SubB').dead_letter_list)}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <deque>
#include <memory>
#include <sstream>
#include <stdexcept>
#include <algorithm>
using namespace std;

class Message {
public:
    string messageId;
    string topic;
    string payload;
    int deliveryCount;

    Message() : deliveryCount(0) {}
    Message(string id, string t, string p) : messageId(id), topic(t), payload(p), deliveryCount(0) {}

    void incrementDeliveryCount() { deliveryCount++; }
};

class Subscriber {
public:
    string subscriberId;
    vector<string> topicPatterns;
    deque<Message> pendingQueue;
    map<string, int> inFlightDeliveredAtTick;
    map<string, Message> inFlightMessages;
    vector<string> inFlightOrder;
    vector<Message> deadLetterList;

    Subscriber() {}
    Subscriber(string id) : subscriberId(id) {}

    void addPattern(string pattern) { topicPatterns.push_back(pattern); }
    void enqueue(Message message) { pendingQueue.push_back(message); }
    bool hasPending() { return !pendingQueue.empty(); }

    Message dequeueFront() {
        Message front = pendingQueue.front();
        pendingQueue.pop_front();
        return front;
    }

    void requeueFront(Message message) { pendingQueue.push_front(message); }

    void markInFlight(Message message, int tick) {
        if (inFlightMessages.find(message.messageId) == inFlightMessages.end()) inFlightOrder.push_back(message.messageId);
        inFlightMessages[message.messageId] = message;
        inFlightDeliveredAtTick[message.messageId] = tick;
    }

    bool isInFlight(string messageId) { return inFlightMessages.find(messageId) != inFlightMessages.end(); }

    void clearInFlight(string messageId) {
        inFlightMessages.erase(messageId);
        inFlightDeliveredAtTick.erase(messageId);
        inFlightOrder.erase(remove(inFlightOrder.begin(), inFlightOrder.end(), messageId), inFlightOrder.end());
    }

    void addToDeadLetter(Message message) { deadLetterList.push_back(message); }
};

class MessageIdFactory {
    int messageCounter = 0;

public:
    string nextMessageId() {
        messageCounter++;
        return "M" + to_string(messageCounter);
    }
};

vector<string> splitBySegment(const string& value) {
    vector<string> parts;
    stringstream stream(value);
    string segment;
    while (getline(stream, segment, '.')) parts.push_back(segment);
    return parts;
}

class TopicMatchingStrategy {
public:
    virtual bool matches(const string& pattern, const string& topic) = 0;
    virtual ~TopicMatchingStrategy() {}
};

class ExactTopicMatchingStrategy : public TopicMatchingStrategy {
public:
    bool matches(const string& pattern, const string& topic) override {
        return pattern == topic;
    }
};

class WildcardTopicMatchingStrategy : public TopicMatchingStrategy {
public:
    bool matches(const string& pattern, const string& topic) override {
        vector<string> patternParts = splitBySegment(pattern);
        vector<string> topicParts = splitBySegment(topic);
        if (patternParts.size() != topicParts.size()) return false;
        for (size_t i = 0; i < patternParts.size(); i++) {
            if (patternParts[i] != "*" && patternParts[i] != topicParts[i]) return false;
        }
        return true;
    }
};

class DeliveryObserver {
public:
    virtual void onMessagePublished(const string& topic, int matchedCount) = 0;
    virtual void onMessageAcknowledged(const string& subscriberId, const string& messageId) = 0;
    virtual void onMessageDeadLettered(const string& subscriberId, const Message& message) = 0;
    virtual ~DeliveryObserver() {}
};

class ConsoleDeliveryObserver : public DeliveryObserver {
public:
    void onMessagePublished(const string& topic, int matchedCount) override {
        cout << "Published to " << topic << ", matched " << matchedCount << " subscriber(s)" << endl;
    }
    void onMessageAcknowledged(const string& subscriberId, const string& messageId) override {
        cout << "Acknowledged " << messageId << " for " << subscriberId << endl;
    }
    void onMessageDeadLettered(const string& subscriberId, const Message& message) override {
        cout << "Dead lettered " << message.messageId << " for " << subscriberId << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class InvalidTopicPatternException : public runtime_error {
public: InvalidTopicPatternException(const string& msg) : runtime_error(msg) {}
};
class EmptyQueueException : public runtime_error {
public: EmptyQueueException(const string& msg) : runtime_error(msg) {}
};
class InvalidAcknowledgmentException : public runtime_error {
public: InvalidAcknowledgmentException(const string& msg) : runtime_error(msg) {}
};

// The core message routing engine tying every piece together.
class PubSubService {
    map<string, Subscriber> subscribers;                 // subscriberId -> Subscriber
    vector<string> subscriberOrder;
    vector<shared_ptr<DeliveryObserver>> observers;          // listeners
    ExactTopicMatchingStrategy exactStrategy;                   // reused exact matcher
    WildcardTopicMatchingStrategy wildcardStrategy;                // reused wildcard matcher
    int currentTick = 0;                                              // deterministic logical clock
    int maxRetries;                                                      // redelivery attempts allowed before dead lettering
    int timeoutTicks;                                                       // ticks an in-flight message may wait before timing out

    TopicMatchingStrategy& strategyFor(string pattern) {
        if (pattern.find('*') != string::npos) return wildcardStrategy; // a wildcard character selects the wildcard strategy
        return exactStrategy;
    }

public:
    PubSubService(int retries, int timeout) : maxRetries(retries), timeoutTicks(timeout) {} // store retry limit and timeout window

    Subscriber& subscriberFor(string subscriberId) {
        if (subscribers.find(subscriberId) == subscribers.end()) { subscribers[subscriberId] = Subscriber(subscriberId); subscriberOrder.push_back(subscriberId); } // create on first use
        return subscribers.at(subscriberId);
    }

    void addObserver(shared_ptr<DeliveryObserver> observer) { observers.push_back(observer); } // register a listener

    void subscribe(string subscriberId, string pattern) {
        if (pattern.find_first_not_of(" \t\r\n") == string::npos) throw InvalidTopicPatternException("Topic pattern must not be blank"); // blank patterns are not allowed
        subscriberFor(subscriberId).addPattern(pattern); // register the pattern
    }

    int publish(string topic, string payload, MessageIdFactory& factory) {
        int matchedCount = 0;                                                          // how many subscribers matched
        for (auto& id : subscriberOrder) {                                                  // scan every registered subscriber
            Subscriber& subscriber = subscribers.at(id);
            bool matched = false;                                                            // has this subscriber already matched this publish
            for (auto& pattern : subscriber.topicPatterns) {                                     // scan every one of their patterns
                if (strategyFor(pattern).matches(pattern, topic)) { matched = true; break; }         // one match is enough
            }
            if (matched) {                                                                        // enqueue exactly one copy for this subscriber
                Message message(factory.nextMessageId(), topic, payload);
                subscriber.enqueue(message);
                matchedCount++;
            }
        }
        for (auto& obs : observers) obs->onMessagePublished(topic, matchedCount); // notify
        return matchedCount; // how many subscribers received a copy
    }

    Message receive(string subscriberId) {
        Subscriber& subscriber = subscriberFor(subscriberId);          // the subscriber pulling a message
        if (!subscriber.hasPending()) throw EmptyQueueException("No pending messages for " + subscriberId); // nothing waiting
        Message message = subscriber.dequeueFront();                       // take the front of the queue
        subscriber.markInFlight(message, currentTick);                        // start tracking it as awaiting acknowledgment
        return message; // hand back the message now in flight
    }

    void acknowledge(string subscriberId, string messageId) {
        Subscriber& subscriber = subscriberFor(subscriberId);          // the subscriber acknowledging
        if (!subscriber.isInFlight(messageId)) throw InvalidAcknowledgmentException(messageId + " is not in flight for " + subscriberId); // not currently awaiting acknowledgment
        subscriber.clearInFlight(messageId);                                 // done, stop tracking it
        for (auto& obs : observers) obs->onMessageAcknowledged(subscriberId, messageId); // notify
    }

    void advanceTick() { currentTick++; } // advances the deterministic logical clock by one step

    void checkForRedelivery() {
        for (auto& id : subscriberOrder) {                                                                            // scan every subscriber
            Subscriber& subscriber = subscribers.at(id);
            vector<string> timedOut;                                                                                    // ids that have timed out this sweep
            for (auto& messageId : subscriber.inFlightOrder) {                                                       // scan every in-flight message
                if (currentTick-subscriber.inFlightDeliveredAtTick.at(messageId) >= timeoutTicks) timedOut.push_back(messageId); // this one has waited too long
            }
            for (auto& messageId : timedOut) {                                                                            // handle each timed out message
                Message message = subscriber.inFlightMessages.at(messageId);                                                 // the message itself
                subscriber.clearInFlight(messageId);                                                                            // no longer in flight
                message.incrementDeliveryCount();                                                                                 // this counts as a failed attempt
                if (message.deliveryCount > maxRetries) {                                                                          // retries exhausted
                    subscriber.addToDeadLetter(message);                                                                               // set it aside permanently
                    for (auto& obs : observers) obs->onMessageDeadLettered(subscriber.subscriberId, message);
                } else {                                                                                                               // still has attempts left
                    subscriber.requeueFront(message);                                                                                     // redeliver it next
                }
            }
        }
    }
};

int main() {
    PubSubService service(1, 2);
    service.addObserver(make_shared<ConsoleDeliveryObserver>());
    MessageIdFactory factory;

    service.subscribe("SubA", "orders.created");
    service.subscribe("SubB", "orders.*");

    service.publish("orders.created", "Order123", factory);
    service.publish("payments.settled", "Pay9", factory);

    Message forA = service.receive("SubA");
    service.acknowledge("SubA", forA.messageId);

    service.receive("SubB");
    service.advanceTick();
    service.advanceTick();
    service.checkForRedelivery();

    Message again = service.receive("SubB");
    cout << "Redelivered " << again.messageId << " to SubB, delivery count " << again.deliveryCount << endl;

    service.advanceTick();
    service.advanceTick();
    service.checkForRedelivery();

    cout << "Dead letter count for SubB: " << service.subscriberFor("SubB").deadLetterList.size() << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        PubSubService service = new PubSubService(1, 2);
        service.AddObserver(new ConsoleDeliveryObserver());
        MessageIdFactory factory = new MessageIdFactory();

        service.Subscribe("SubA", "orders.created");
        service.Subscribe("SubB", "orders.*");

        service.Publish("orders.created", "Order123", factory);
        service.Publish("payments.settled", "Pay9", factory);

        Message forA = service.Receive("SubA");
        service.Acknowledge("SubA", forA.MessageId);

        service.Receive("SubB");
        service.AdvanceTick();
        service.AdvanceTick();
        service.CheckForRedelivery();

        Message again = service.Receive("SubB");
        Console.WriteLine("Redelivered " + again.MessageId + " to SubB, delivery count " + again.DeliveryCount);

        service.AdvanceTick();
        service.AdvanceTick();
        service.CheckForRedelivery();

        Console.WriteLine("Dead letter count for SubB: " + service.SubscriberFor("SubB").DeadLetterList.Count);
    }
}

class Message
{
    private readonly string messageId;
    private readonly string topic;
    private readonly string payload;
    private int deliveryCount;

    public Message(string messageId, string topic, string payload)
    {
        this.messageId = messageId;
        this.topic = topic;
        this.payload = payload;
        this.deliveryCount = 0;
    }

    public string MessageId { get { return messageId; } }
    public string Topic { get { return topic; } }
    public string Payload { get { return payload; } }
    public int DeliveryCount { get { return deliveryCount; } }
    public void IncrementDeliveryCount() { deliveryCount++; }
}

class Subscriber
{
    private readonly string subscriberId;
    private readonly List<string> topicPatterns = new List<string>();
    private readonly LinkedList<Message> pendingQueue = new LinkedList<Message>();
    private readonly Dictionary<string, int> inFlightDeliveredAtTick = new Dictionary<string, int>();
    private readonly Dictionary<string, Message> inFlightMessages = new Dictionary<string, Message>();
    private readonly List<string> inFlightOrder = new List<string>();
    private readonly List<Message> deadLetterList = new List<Message>();

    public Subscriber(string subscriberId)
    {
        this.subscriberId = subscriberId;
    }

    public string SubscriberId { get { return subscriberId; } }
    public List<string> TopicPatterns { get { return topicPatterns; } }
    public void AddPattern(string pattern) { topicPatterns.Add(pattern); }
    public void Enqueue(Message message) { pendingQueue.AddLast(message); }
    public bool HasPending() { return pendingQueue.Count > 0; }

    public Message DequeueFront()
    {
        Message front = pendingQueue.First.Value;
        pendingQueue.RemoveFirst();
        return front;
    }

    public void RequeueFront(Message message) { pendingQueue.AddFirst(message); }

    public void MarkInFlight(Message message, int tick)
    {
        if (!inFlightMessages.ContainsKey(message.MessageId))
        {
            inFlightOrder.Add(message.MessageId);
        }
        inFlightMessages[message.MessageId] = message;
        inFlightDeliveredAtTick[message.MessageId] = tick;
    }

    public bool IsInFlight(string messageId) { return inFlightMessages.ContainsKey(messageId); }

    public void ClearInFlight(string messageId)
    {
        inFlightMessages.Remove(messageId);
        inFlightDeliveredAtTick.Remove(messageId);
        inFlightOrder.Remove(messageId);
    }

    public List<string> InFlightOrder { get { return inFlightOrder; } }
    public Dictionary<string, Message> InFlightMessages { get { return inFlightMessages; } }
    public Dictionary<string, int> InFlightDeliveredAtTick { get { return inFlightDeliveredAtTick; } }
    public void AddToDeadLetter(Message message) { deadLetterList.Add(message); }
    public List<Message> DeadLetterList { get { return deadLetterList; } }
}

class MessageIdFactory
{
    private int messageCounter = 0;

    public string NextMessageId()
    {
        messageCounter++;
        return "M" + messageCounter;
    }
}

interface TopicMatchingStrategy
{
    bool Matches(string pattern, string topic);
}

class ExactTopicMatchingStrategy : TopicMatchingStrategy
{
    public bool Matches(string pattern, string topic)
    {
        return pattern == topic;
    }
}

class WildcardTopicMatchingStrategy : TopicMatchingStrategy
{
    public bool Matches(string pattern, string topic)
    {
        string[] patternParts = pattern.Split('.');
        string[] topicParts = topic.Split('.');
        if (patternParts.Length != topicParts.Length) return false;
        for (int i = 0; i < patternParts.Length; i++)
        {
            if (patternParts[i] != "*" && patternParts[i] != topicParts[i]) return false;
        }
        return true;
    }
}

interface DeliveryObserver
{
    void OnMessagePublished(string topic, int matchedCount);
    void OnMessageAcknowledged(string subscriberId, string messageId);
    void OnMessageDeadLettered(string subscriberId, Message message);
}

class ConsoleDeliveryObserver : DeliveryObserver
{
    public void OnMessagePublished(string topic, int matchedCount)
    {
        Console.WriteLine("Published to " + topic + ", matched " + matchedCount + " subscriber(s)");
    }

    public void OnMessageAcknowledged(string subscriberId, string messageId)
    {
        Console.WriteLine("Acknowledged " + messageId + " for " + subscriberId);
    }

    public void OnMessageDeadLettered(string subscriberId, Message message)
    {
        Console.WriteLine("Dead lettered " + message.MessageId + " for " + subscriberId);
    }
}

class InvalidTopicPatternException : Exception
{
    public InvalidTopicPatternException(string msg) : base(msg) { }
}

class EmptyQueueException : Exception
{
    public EmptyQueueException(string msg) : base(msg) { }
}

class InvalidAcknowledgmentException : Exception
{
    public InvalidAcknowledgmentException(string msg) : base(msg) { }
}

class PubSubService
{
    private readonly Dictionary<string, Subscriber> subscribers = new Dictionary<string, Subscriber>();
    private readonly List<string> subscriberOrder = new List<string>();
    private readonly List<DeliveryObserver> observers = new List<DeliveryObserver>();
    private readonly ExactTopicMatchingStrategy exactStrategy = new ExactTopicMatchingStrategy();
    private readonly WildcardTopicMatchingStrategy wildcardStrategy = new WildcardTopicMatchingStrategy();
    private readonly object sync = new object();
    private int currentTick = 0;
    private readonly int maxRetries;
    private readonly int timeoutTicks;

    public PubSubService(int maxRetries, int timeoutTicks)
    {
        this.maxRetries = maxRetries;
        this.timeoutTicks = timeoutTicks;
    }

    public void AddObserver(DeliveryObserver observer) { observers.Add(observer); }

    public Subscriber SubscriberFor(string subscriberId)
    {
        Subscriber subscriber;
        if (!subscribers.TryGetValue(subscriberId, out subscriber))
        {
            subscriber = new Subscriber(subscriberId);
            subscribers[subscriberId] = subscriber;
            subscriberOrder.Add(subscriberId);
        }
        return subscriber;
    }

    private TopicMatchingStrategy StrategyFor(string pattern)
    {
        if (pattern.Contains("*")) return wildcardStrategy;
        return exactStrategy;
    }

    public void Subscribe(string subscriberId, string pattern)
    {
        if (pattern == null || pattern.Trim().Length == 0)
        {
            throw new InvalidTopicPatternException("Topic pattern must not be blank");
        }
        SubscriberFor(subscriberId).AddPattern(pattern);
    }

    public int Publish(string topic, string payload, MessageIdFactory factory)
    {
        int matchedCount = 0;
        foreach (string id in subscriberOrder)
        {
            Subscriber subscriber = subscribers[id];
            bool matched = false;
            foreach (string pattern in subscriber.TopicPatterns)
            {
                if (StrategyFor(pattern).Matches(pattern, topic)) { matched = true; break; }
            }
            if (matched)
            {
                Message message = new Message(factory.NextMessageId(), topic, payload);
                subscriber.Enqueue(message);
                matchedCount++;
            }
        }
        foreach (DeliveryObserver obs in observers) obs.OnMessagePublished(topic, matchedCount);
        return matchedCount;
    }

    public Message Receive(string subscriberId)
    {
        lock (sync)
        {
            Subscriber subscriber = SubscriberFor(subscriberId);
            if (!subscriber.HasPending())
            {
                throw new EmptyQueueException("No pending messages for " + subscriberId);
            }
            Message message = subscriber.DequeueFront();
            subscriber.MarkInFlight(message, currentTick);
            return message;
        }
    }

    public void Acknowledge(string subscriberId, string messageId)
    {
        Subscriber subscriber = SubscriberFor(subscriberId);
        if (!subscriber.IsInFlight(messageId))
        {
            throw new InvalidAcknowledgmentException(messageId + " is" + " not in flight for " + subscriberId);
        }
        subscriber.ClearInFlight(messageId);
        foreach (DeliveryObserver obs in observers) obs.OnMessageAcknowledged(subscriberId, messageId);
    }

    public void AdvanceTick() { currentTick++; }

    public void CheckForRedelivery()
    {
        foreach (string id in subscriberOrder)
        {
            Subscriber subscriber = subscribers[id];
            List<string> timedOut = new List<string>();
            foreach (string messageId in subscriber.InFlightOrder)
            {
                if (currentTick - subscriber.InFlightDeliveredAtTick[messageId] >= timeoutTicks) timedOut.Add(messageId);
            }
            foreach (string messageId in timedOut)
            {
                Message message = subscriber.InFlightMessages[messageId];
                subscriber.ClearInFlight(messageId);
                message.IncrementDeliveryCount();
                if (message.DeliveryCount > maxRetries)
                {
                    subscriber.AddToDeadLetter(message);
                    foreach (DeliveryObserver obs in observers) obs.OnMessageDeadLettered(subscriber.SubscriberId, message);
                }
                else
                {
                    subscriber.RequeueFront(message);
                }
            }
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type Message struct {
	messageID     string
	topic         string
	payload       string
	deliveryCount int
}

func NewMessage(messageID, topic, payload string) *Message {
	return &Message{messageID: messageID, topic: topic, payload: payload, deliveryCount: 0}
}

func (m *Message) MessageID() string { return m.messageID }

func (m *Message) Topic() string { return m.topic }

func (m *Message) Payload() string { return m.payload }

func (m *Message) DeliveryCount() int { return m.deliveryCount }

func (m *Message) IncrementDeliveryCount() { m.deliveryCount++ }

type Subscriber struct {
	subscriberID            string
	topicPatterns           []string
	pendingQueue            []*Message
	inFlightDeliveredAtTick map[string]int
	inFlightMessages        map[string]*Message
	inFlightOrder           []string
	deadLetterList          []*Message
}

func NewSubscriber(subscriberID string) *Subscriber {
	return &Subscriber{
		subscriberID:            subscriberID,
		inFlightDeliveredAtTick: make(map[string]int),
		inFlightMessages:        make(map[string]*Message),
	}
}

func (s *Subscriber) SubscriberID() string { return s.subscriberID }

func (s *Subscriber) TopicPatterns() []string { return s.topicPatterns }

func (s *Subscriber) AddPattern(pattern string) { s.topicPatterns = append(s.topicPatterns, pattern) }

func (s *Subscriber) Enqueue(message *Message) { s.pendingQueue = append(s.pendingQueue, message) }

func (s *Subscriber) HasPending() bool { return len(s.pendingQueue) > 0 }

func (s *Subscriber) DequeueFront() *Message {
	front := s.pendingQueue[0]
	s.pendingQueue = s.pendingQueue[1:]
	return front
}

func (s *Subscriber) RequeueFront(message *Message) {
	s.pendingQueue = append([]*Message{message}, s.pendingQueue...)
}

func (s *Subscriber) MarkInFlight(message *Message, tick int) {
	if _, ok := s.inFlightMessages[message.MessageID()]; !ok {
		s.inFlightOrder = append(s.inFlightOrder, message.MessageID())
	}
	s.inFlightMessages[message.MessageID()] = message
	s.inFlightDeliveredAtTick[message.MessageID()] = tick
}

func (s *Subscriber) IsInFlight(messageID string) bool {
	_, ok := s.inFlightMessages[messageID]
	return ok
}

func (s *Subscriber) ClearInFlight(messageID string) {
	delete(s.inFlightMessages, messageID)
	delete(s.inFlightDeliveredAtTick, messageID)
	for i, id := range s.inFlightOrder {
		if id == messageID {
			s.inFlightOrder = append(s.inFlightOrder[:i], s.inFlightOrder[i+1:]...)
			break
		}
	}
}

func (s *Subscriber) InFlightOrder() []string { return s.inFlightOrder }

func (s *Subscriber) InFlightMessages() map[string]*Message { return s.inFlightMessages }

func (s *Subscriber) InFlightDeliveredAtTick() map[string]int { return s.inFlightDeliveredAtTick }

func (s *Subscriber) AddToDeadLetter(message *Message) {
	s.deadLetterList = append(s.deadLetterList, message)
}

func (s *Subscriber) DeadLetterList() []*Message { return s.deadLetterList }

type MessageIdFactory struct {
	messageCounter int
}

func (f *MessageIdFactory) NextMessageID() string {
	f.messageCounter++
	return fmt.Sprintf("M%d", f.messageCounter)
}

type TopicMatchingStrategy interface {
	Matches(pattern, topic string) bool
}

type ExactTopicMatchingStrategy struct{}

func (s *ExactTopicMatchingStrategy) Matches(pattern, topic string) bool {
	return pattern == topic
}

type WildcardTopicMatchingStrategy struct{}

func (s *WildcardTopicMatchingStrategy) Matches(pattern, topic string) bool {
	patternParts := strings.Split(pattern, ".")
	topicParts := strings.Split(topic, ".")
	if len(patternParts) != len(topicParts) {
		return false
	}
	for i := 0; i < len(patternParts); i++ {
		if patternParts[i] != "*" && patternParts[i] != topicParts[i] {
			return false
		}
	}
	return true
}

type DeliveryObserver interface {
	OnMessagePublished(topic string, matchedCount int)
	OnMessageAcknowledged(subscriberID, messageID string)
	OnMessageDeadLettered(subscriberID string, message *Message)
}

type ConsoleDeliveryObserver struct{}

func (o *ConsoleDeliveryObserver) OnMessagePublished(topic string, matchedCount int) {
	fmt.Printf("Published to %s, matched %d subscriber(s)\n", topic, matchedCount)
}

func (o *ConsoleDeliveryObserver) OnMessageAcknowledged(subscriberID, messageID string) {
	fmt.Printf("Acknowledged %s for %s\n", messageID, subscriberID)
}

func (o *ConsoleDeliveryObserver) OnMessageDeadLettered(subscriberID string, message *Message) {
	fmt.Printf("Dead lettered %s for %s\n", message.MessageID(), subscriberID)
}

type InvalidTopicPatternException struct{ message string }

func (e *InvalidTopicPatternException) Error() string { return e.message }

type EmptyQueueException struct{ message string }

func (e *EmptyQueueException) Error() string { return e.message }

type InvalidAcknowledgmentException struct{ message string }

func (e *InvalidAcknowledgmentException) Error() string { return e.message }

type PubSubService struct {
	subscribers      map[string]*Subscriber
	subscriberOrder  []string
	observers        []DeliveryObserver
	exactStrategy    *ExactTopicMatchingStrategy
	wildcardStrategy *WildcardTopicMatchingStrategy
	currentTick      int
	maxRetries       int
	timeoutTicks     int
}

func NewPubSubService(maxRetries, timeoutTicks int) *PubSubService {
	return &PubSubService{
		subscribers:      make(map[string]*Subscriber),
		exactStrategy:    &ExactTopicMatchingStrategy{},
		wildcardStrategy: &WildcardTopicMatchingStrategy{},
		maxRetries:       maxRetries,
		timeoutTicks:     timeoutTicks,
	}
}

func (p *PubSubService) AddObserver(observer DeliveryObserver) {
	p.observers = append(p.observers, observer)
}

func (p *PubSubService) SubscriberFor(subscriberID string) *Subscriber {
	subscriber, ok := p.subscribers[subscriberID]
	if !ok {
		subscriber = NewSubscriber(subscriberID)
		p.subscribers[subscriberID] = subscriber
		p.subscriberOrder = append(p.subscriberOrder, subscriberID)
	}
	return subscriber
}

func (p *PubSubService) strategyFor(pattern string) TopicMatchingStrategy {
	if strings.Contains(pattern, "*") {
		return p.wildcardStrategy
	}
	return p.exactStrategy
}

func (p *PubSubService) Subscribe(subscriberID, pattern string) error {
	if strings.TrimSpace(pattern) == "" {
		return &InvalidTopicPatternException{"Topic pattern must not be blank"}
	}
	p.SubscriberFor(subscriberID).AddPattern(pattern)
	return nil
}

func (p *PubSubService) Publish(topic, payload string, factory *MessageIdFactory) int {
	matchedCount := 0
	for _, id := range p.subscriberOrder {
		subscriber := p.subscribers[id]
		matched := false
		for _, pattern := range subscriber.TopicPatterns() {
			if p.strategyFor(pattern).Matches(pattern, topic) {
				matched = true
				break
			}
		}
		if matched {
			message := NewMessage(factory.NextMessageID(), topic, payload)
			subscriber.Enqueue(message)
			matchedCount++
		}
	}
	for _, obs := range p.observers {
		obs.OnMessagePublished(topic, matchedCount)
	}
	return matchedCount
}

func (p *PubSubService) Receive(subscriberID string) (*Message, error) {
	subscriber := p.SubscriberFor(subscriberID)
	if !subscriber.HasPending() {
		return nil, &EmptyQueueException{"No pending messages for " + subscriberID}
	}
	message := subscriber.DequeueFront()
	subscriber.MarkInFlight(message, p.currentTick)
	return message, nil
}

func (p *PubSubService) Acknowledge(subscriberID, messageID string) error {
	subscriber := p.SubscriberFor(subscriberID)
	if !subscriber.IsInFlight(messageID) {
		return &InvalidAcknowledgmentException{messageID + " is not in flight for " + subscriberID}
	}
	subscriber.ClearInFlight(messageID)
	for _, obs := range p.observers {
		obs.OnMessageAcknowledged(subscriberID, messageID)
	}
	return nil
}

func (p *PubSubService) AdvanceTick() { p.currentTick++ }

func (p *PubSubService) CheckForRedelivery() {
	for _, id := range p.subscriberOrder {
		subscriber := p.subscribers[id]
		var timedOut []string
		for _, messageID := range subscriber.InFlightOrder() {
			if p.currentTick-subscriber.InFlightDeliveredAtTick()[messageID] >= p.timeoutTicks {
				timedOut = append(timedOut, messageID)
			}
		}
		for _, messageID := range timedOut {
			message := subscriber.InFlightMessages()[messageID]
			subscriber.ClearInFlight(messageID)
			message.IncrementDeliveryCount()
			if message.DeliveryCount() > p.maxRetries {
				subscriber.AddToDeadLetter(message)
				for _, obs := range p.observers {
					obs.OnMessageDeadLettered(subscriber.SubscriberID(), message)
				}
			} else {
				subscriber.RequeueFront(message)
			}
		}
	}
}

func main() {
	service := NewPubSubService(1, 2)
	service.AddObserver(&ConsoleDeliveryObserver{})
	factory := &MessageIdFactory{}

	service.Subscribe("SubA", "orders.created")
	service.Subscribe("SubB", "orders.*")

	service.Publish("orders.created", "Order123", factory)
	service.Publish("payments.settled", "Pay9", factory)

	forA, _ := service.Receive("SubA")
	service.Acknowledge("SubA", forA.MessageID())

	service.Receive("SubB")
	service.AdvanceTick()
	service.AdvanceTick()
	service.CheckForRedelivery()

	again, _ := service.Receive("SubB")
	fmt.Printf("Redelivered %s to SubB, delivery count %d\n", again.MessageID(), again.DeliveryCount())

	service.AdvanceTick()
	service.AdvanceTick()
	service.CheckForRedelivery()

	fmt.Printf("Dead letter count for SubB: %d\n", len(service.SubscriberFor("SubB").DeadLetterList()))
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating exact and wildcard routing, a topic that matches nobody, a message that recovers via redelivery and a late acknowledgment, and a message that exhausts its retries into the dead letter list:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        PubSubService service = new PubSubService(1, 3);
        service.addObserver(new ConsoleDeliveryObserver());
        MessageIdFactory factory = new MessageIdFactory();

        service.subscribe("SubA", "orders.created");
        service.subscribe("SubB", "orders.*");
        service.subscribe("SubC", "payments.*");

        service.publish("orders.created", "Order123", factory);
        service.publish("orders.cancelled", "Order124", factory);
        service.publish("orders.created.urgent", "Order125", factory);

        Message subAMessage = service.receive("SubA");
        service.acknowledge("SubA", subAMessage.getMessageId());

        Message firstForB = service.receive("SubB");
        Message secondForB = service.receive("SubB");

        service.advanceTick();
        service.advanceTick();
        service.advanceTick();
        service.checkForRedelivery();

        Message redeliveredFirst = service.receive("SubB");
        service.acknowledge("SubB", redeliveredFirst.getMessageId());

        Message redeliveredSecond = service.receive("SubB");

        service.advanceTick();
        service.advanceTick();
        service.advanceTick();
        service.checkForRedelivery();

        try {
            service.receive("SubB");
        } catch (EmptyQueueException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        try {
            service.acknowledge("SubB", "nonexistent-id");
        } catch (InvalidAcknowledgmentException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        try {
            service.subscribe("SubD", "");
        } catch (InvalidTopicPatternException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        Subscriber subscriberB = service.subscriberFor("SubB");
        System.out.println("Dead letter count for SubB: " + subscriberB.getDeadLetterList().size());
        for (Message m : subscriberB.getDeadLetterList()) {
            System.out.println("Dead lettered payload: " + m.getPayload());
        }
    }
}

class Message {
    private final String messageId;
    private final String topic;
    private final String payload;
    private int deliveryCount;

    public Message(String messageId, String topic, String payload) {
        this.messageId = messageId;
        this.topic = topic;
        this.payload = payload;
        this.deliveryCount = 0;
    }

    public String getMessageId() { return messageId; }
    public String getTopic() { return topic; }
    public String getPayload() { return payload; }
    public int getDeliveryCount() { return deliveryCount; }
    public void incrementDeliveryCount() { deliveryCount++; }
}

class Subscriber {
    private final String subscriberId;
    private final List<String> topicPatterns = new ArrayList<>();
    private final LinkedList<Message> pendingQueue = new LinkedList<>();
    private final Map<String, Integer> inFlightDeliveredAtTick = new LinkedHashMap<>();
    private final Map<String, Message> inFlightMessages = new LinkedHashMap<>();
    private final List<Message> deadLetterList = new ArrayList<>();

    public Subscriber(String subscriberId) {
        this.subscriberId = subscriberId;
    }

    public String getSubscriberId() { return subscriberId; }
    public List<String> getTopicPatterns() { return topicPatterns; }
    public void addPattern(String pattern) { topicPatterns.add(pattern); }
    public void enqueue(Message message) { pendingQueue.add(message); }
    public boolean hasPending() { return !pendingQueue.isEmpty(); }
    public Message dequeueFront() { return pendingQueue.removeFirst(); }
    public void requeueFront(Message message) { pendingQueue.addFirst(message); }
    public void markInFlight(Message message, int tick) {
        inFlightMessages.put(message.getMessageId(), message);
        inFlightDeliveredAtTick.put(message.getMessageId(), tick);
    }
    public boolean isInFlight(String messageId) { return inFlightMessages.containsKey(messageId); }
    public void clearInFlight(String messageId) {
        inFlightMessages.remove(messageId);
        inFlightDeliveredAtTick.remove(messageId);
    }
    public Map<String, Message> getInFlightMessages() { return inFlightMessages; }
    public Map<String, Integer> getInFlightDeliveredAtTick() { return inFlightDeliveredAtTick; }
    public void addToDeadLetter(Message message) { deadLetterList.add(message); }
    public List<Message> getDeadLetterList() { return deadLetterList; }
}

class MessageIdFactory {
    private int messageCounter = 0;

    public String nextMessageId() {
        messageCounter++;
        return "M" + messageCounter;
    }
}

interface TopicMatchingStrategy {
    boolean matches(String pattern, String topic);
}

class ExactTopicMatchingStrategy implements TopicMatchingStrategy {
    @Override
    public boolean matches(String pattern, String topic) {
        return pattern.equals(topic);
    }
}

class WildcardTopicMatchingStrategy implements TopicMatchingStrategy {
    @Override
    public boolean matches(String pattern, String topic) {
        String[] patternParts = pattern.split("\\.");
        String[] topicParts = topic.split("\\.");
        if (patternParts.length != topicParts.length) return false;
        for (int i = 0; i < patternParts.length; i++) {
            if (!patternParts[i].equals("*") && !patternParts[i].equals(topicParts[i])) return false;
        }
        return true;
    }
}

interface DeliveryObserver {
    void onMessagePublished(String topic, int matchedCount);
    void onMessageAcknowledged(String subscriberId, String messageId);
    void onMessageDeadLettered(String subscriberId, Message message);
}

class ConsoleDeliveryObserver implements DeliveryObserver {
    @Override
    public void onMessagePublished(String topic, int matchedCount) {
        System.out.println("Published to " + topic + ", matched " + matchedCount + " subscriber(s)");
    }

    @Override
    public void onMessageAcknowledged(String subscriberId, String messageId) {
        System.out.println("Acknowledged " + messageId + " for " + subscriberId);
    }

    @Override
    public void onMessageDeadLettered(String subscriberId, Message message) {
        System.out.println("Dead lettered " + message.getMessageId() + " for " + subscriberId);
    }
}

class InvalidTopicPatternException extends RuntimeException {
    public InvalidTopicPatternException(String msg) { super(msg); }
}
class EmptyQueueException extends RuntimeException {
    public EmptyQueueException(String msg) { super(msg); }
}
class InvalidAcknowledgmentException extends RuntimeException {
    public InvalidAcknowledgmentException(String msg) { super(msg); }
}

class PubSubService {
    private final Map<String, Subscriber> subscribers = new LinkedHashMap<>();
    private final List<DeliveryObserver> observers = new ArrayList<>();
    private final ExactTopicMatchingStrategy exactStrategy = new ExactTopicMatchingStrategy();
    private final WildcardTopicMatchingStrategy wildcardStrategy = new WildcardTopicMatchingStrategy();
    private int currentTick = 0;
    private final int maxRetries;
    private final int timeoutTicks;

    public PubSubService(int maxRetries, int timeoutTicks) {
        this.maxRetries = maxRetries;
        this.timeoutTicks = timeoutTicks;
    }

    public void addObserver(DeliveryObserver observer) { observers.add(observer); }

    public Subscriber subscriberFor(String subscriberId) {
        return subscribers.computeIfAbsent(subscriberId, Subscriber::new);
    }

    private TopicMatchingStrategy strategyFor(String pattern) {
        return pattern.contains("*") ? wildcardStrategy : exactStrategy;
    }

    public void subscribe(String subscriberId, String pattern) {
        if (pattern == null || pattern.trim().isEmpty()) {
            throw new InvalidTopicPatternException("Topic pattern must not be blank");
        }
        subscriberFor(subscriberId).addPattern(pattern);
    }

    public int publish(String topic, String payload, MessageIdFactory factory) {
        int matchedCount = 0;
        for (Subscriber subscriber : subscribers.values()) {
            boolean matched = false;
            for (String pattern : subscriber.getTopicPatterns()) {
                if (strategyFor(pattern).matches(pattern, topic)) { matched = true; break; }
            }
            if (matched) {
                Message message = new Message(factory.nextMessageId(), topic, payload);
                subscriber.enqueue(message);
                matchedCount++;
            }
        }
        for (DeliveryObserver obs : observers) obs.onMessagePublished(topic, matchedCount);
        return matchedCount;
    }

    public synchronized Message receive(String subscriberId) {
        Subscriber subscriber = subscriberFor(subscriberId);
        if (!subscriber.hasPending()) {
            throw new EmptyQueueException("No pending messages for " + subscriberId);
        }
        Message message = subscriber.dequeueFront();
        subscriber.markInFlight(message, currentTick);
        return message;
    }

    public void acknowledge(String subscriberId, String messageId) {
        Subscriber subscriber = subscriberFor(subscriberId);
        if (!subscriber.isInFlight(messageId)) {
            throw new InvalidAcknowledgmentException(messageId + " is not in flight for " + subscriberId);
        }
        subscriber.clearInFlight(messageId);
        for (DeliveryObserver obs : observers) obs.onMessageAcknowledged(subscriberId, messageId);
    }

    public void advanceTick() { currentTick++; }

    public void checkForRedelivery() {
        for (Subscriber subscriber : subscribers.values()) {
            List<String> timedOut = new ArrayList<>();
            for (Map.Entry<String, Integer> entry : subscriber.getInFlightDeliveredAtTick().entrySet()) {
                if (currentTick-entry.getValue() >= timeoutTicks) timedOut.add(entry.getKey());
            }
            for (String messageId : timedOut) {
                Message message = subscriber.getInFlightMessages().get(messageId);
                subscriber.clearInFlight(messageId);
                message.incrementDeliveryCount();
                if (message.getDeliveryCount() > maxRetries) {
                    subscriber.addToDeadLetter(message);
                    for (DeliveryObserver obs : observers) obs.onMessageDeadLettered(subscriber.getSubscriberId(), message);
                } else {
                    subscriber.requeueFront(message);
                }
            }
        }
    }
}
```

**python**

```python
class Message:
    def __init__(self, message_id, topic, payload):
        self.message_id = message_id
        self.topic = topic
        self.payload = payload
        self.delivery_count = 0

    def increment_delivery_count(self):
        self.delivery_count += 1

class Subscriber:
    def __init__(self, subscriber_id):
        self.subscriber_id = subscriber_id
        self.topic_patterns = []
        self.pending_queue = []
        self.in_flight_delivered_at_tick = {}
        self.in_flight_messages = {}
        self.dead_letter_list = []

    def add_pattern(self, pattern):
        self.topic_patterns.append(pattern)

    def enqueue(self, message):
        self.pending_queue.append(message)

    def has_pending(self):
        return len(self.pending_queue) > 0

    def dequeue_front(self):
        return self.pending_queue.pop(0)

    def requeue_front(self, message):
        self.pending_queue.insert(0, message)

    def mark_in_flight(self, message, tick):
        self.in_flight_messages[message.message_id] = message
        self.in_flight_delivered_at_tick[message.message_id] = tick

    def is_in_flight(self, message_id):
        return message_id in self.in_flight_messages

    def clear_in_flight(self, message_id):
        del self.in_flight_messages[message_id]
        del self.in_flight_delivered_at_tick[message_id]

    def add_to_dead_letter(self, message):
        self.dead_letter_list.append(message)

class MessageIdFactory:
    def __init__(self):
        self.message_counter = 0

    def next_message_id(self):
        self.message_counter += 1
        return f"M{self.message_counter}"

class TopicMatchingStrategy:
    def matches(self, pattern, topic): raise NotImplementedError

class ExactTopicMatchingStrategy(TopicMatchingStrategy):
    def matches(self, pattern, topic):
        return pattern == topic

class WildcardTopicMatchingStrategy(TopicMatchingStrategy):
    def matches(self, pattern, topic):
        pattern_parts = pattern.split(".")
        topic_parts = topic.split(".")
        if len(pattern_parts) != len(topic_parts):
            return False
        for i in range(len(pattern_parts)):
            if pattern_parts[i] != "*" and pattern_parts[i] != topic_parts[i]:
                return False
        return True

class DeliveryObserver:
    def on_message_published(self, topic, matched_count): raise NotImplementedError
    def on_message_acknowledged(self, subscriber_id, message_id): raise NotImplementedError
    def on_message_dead_lettered(self, subscriber_id, message): raise NotImplementedError

class ConsoleDeliveryObserver(DeliveryObserver):
    def on_message_published(self, topic, matched_count):
        print(f"Published to {topic}, matched {matched_count} subscriber(s)")

    def on_message_acknowledged(self, subscriber_id, message_id):
        print(f"Acknowledged {message_id} for {subscriber_id}")

    def on_message_dead_lettered(self, subscriber_id, message):
        print(f"Dead lettered {message.message_id} for {subscriber_id}")

class InvalidTopicPatternException(Exception): pass
class EmptyQueueException(Exception): pass
class InvalidAcknowledgmentException(Exception): pass

class PubSubService:
    def __init__(self, max_retries, timeout_ticks):
        self.subscribers = {}
        self.observers = []
        self.exact_strategy = ExactTopicMatchingStrategy()
        self.wildcard_strategy = WildcardTopicMatchingStrategy()
        self.current_tick = 0
        self.max_retries = max_retries
        self.timeout_ticks = timeout_ticks

    def add_observer(self, observer):
        self.observers.append(observer)

    def subscriber_for(self, subscriber_id):
        if subscriber_id not in self.subscribers:
            self.subscribers[subscriber_id] = Subscriber(subscriber_id)
        return self.subscribers[subscriber_id]

    def _strategy_for(self, pattern):
        return self.wildcard_strategy if "*" in pattern else self.exact_strategy

    def subscribe(self, subscriber_id, pattern):
        if pattern is None or pattern.strip() == "":
            raise InvalidTopicPatternException("Topic pattern must not be blank")
        self.subscriber_for(subscriber_id).add_pattern(pattern)

    def publish(self, topic, payload, factory):
        matched_count = 0
        for subscriber in self.subscribers.values():
            matched = False
            for pattern in subscriber.topic_patterns:
                if self._strategy_for(pattern).matches(pattern, topic):
                    matched = True
                    break
            if matched:
                message = Message(factory.next_message_id(), topic, payload)
                subscriber.enqueue(message)
                matched_count += 1
        for obs in self.observers:
            obs.on_message_published(topic, matched_count)
        return matched_count

    def receive(self, subscriber_id):
        subscriber = self.subscriber_for(subscriber_id)
        if not subscriber.has_pending():
            raise EmptyQueueException(f"No pending messages for {subscriber_id}")
        message = subscriber.dequeue_front()
        subscriber.mark_in_flight(message, self.current_tick)
        return message

    def acknowledge(self, subscriber_id, message_id):
        subscriber = self.subscriber_for(subscriber_id)
        if not subscriber.is_in_flight(message_id):
            raise InvalidAcknowledgmentException(f"{message_id} is not in flight for {subscriber_id}")
        subscriber.clear_in_flight(message_id)
        for obs in self.observers:
            obs.on_message_acknowledged(subscriber_id, message_id)

    def advance_tick(self):
        self.current_tick += 1

    def check_for_redelivery(self):
        for subscriber in self.subscribers.values():
            timed_out = []
            for message_id, delivered_at in subscriber.in_flight_delivered_at_tick.items():
                if self.current_tick-delivered_at >= self.timeout_ticks:
                    timed_out.append(message_id)
            for message_id in timed_out:
                message = subscriber.in_flight_messages[message_id]
                subscriber.clear_in_flight(message_id)
                message.increment_delivery_count()
                if message.delivery_count > self.max_retries:
                    subscriber.add_to_dead_letter(message)
                    for obs in self.observers:
                        obs.on_message_dead_lettered(subscriber.subscriber_id, message)
                else:
                    subscriber.requeue_front(message)

def main():
    service = PubSubService(1, 3)
    service.add_observer(ConsoleDeliveryObserver())
    factory = MessageIdFactory()

    service.subscribe("SubA", "orders.created")
    service.subscribe("SubB", "orders.*")
    service.subscribe("SubC", "payments.*")

    service.publish("orders.created", "Order123", factory)
    service.publish("orders.cancelled", "Order124", factory)
    service.publish("orders.created.urgent", "Order125", factory)

    sub_a_message = service.receive("SubA")
    service.acknowledge("SubA", sub_a_message.message_id)

    first_for_b = service.receive("SubB")
    second_for_b = service.receive("SubB")

    service.advance_tick()
    service.advance_tick()
    service.advance_tick()
    service.check_for_redelivery()

    redelivered_first = service.receive("SubB")
    service.acknowledge("SubB", redelivered_first.message_id)

    redelivered_second = service.receive("SubB")

    service.advance_tick()
    service.advance_tick()
    service.advance_tick()
    service.check_for_redelivery()

    try:
        service.receive("SubB")
    except EmptyQueueException as e:
        print(f"Caught expected: {e}")

    try:
        service.acknowledge("SubB", "nonexistent-id")
    except InvalidAcknowledgmentException as e:
        print(f"Caught expected: {e}")

    try:
        service.subscribe("SubD", "")
    except InvalidTopicPatternException as e:
        print(f"Caught expected: {e}")

    subscriber_b = service.subscriber_for("SubB")
    print(f"Dead letter count for SubB: {len(subscriber_b.dead_letter_list)}")
    for m in subscriber_b.dead_letter_list:
        print(f"Dead lettered payload: {m.payload}")

if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <deque>
#include <memory>
#include <sstream>
#include <stdexcept>
#include <algorithm>
using namespace std;

class Message {
public:
    string messageId;
    string topic;
    string payload;
    int deliveryCount;

    Message() : deliveryCount(0) {}
    Message(string id, string t, string p) : messageId(id), topic(t), payload(p), deliveryCount(0) {}

    void incrementDeliveryCount() { deliveryCount++; }
};

class Subscriber {
public:
    string subscriberId;
    vector<string> topicPatterns;
    deque<Message> pendingQueue;
    map<string, int> inFlightDeliveredAtTick;
    map<string, Message> inFlightMessages;
    vector<string> inFlightOrder;
    vector<Message> deadLetterList;

    Subscriber() {}
    Subscriber(string id) : subscriberId(id) {}

    void addPattern(string pattern) { topicPatterns.push_back(pattern); }
    void enqueue(Message message) { pendingQueue.push_back(message); }
    bool hasPending() { return !pendingQueue.empty(); }

    Message dequeueFront() {
        Message front = pendingQueue.front();
        pendingQueue.pop_front();
        return front;
    }

    void requeueFront(Message message) { pendingQueue.push_front(message); }

    void markInFlight(Message message, int tick) {
        if (inFlightMessages.find(message.messageId) == inFlightMessages.end()) inFlightOrder.push_back(message.messageId);
        inFlightMessages[message.messageId] = message;
        inFlightDeliveredAtTick[message.messageId] = tick;
    }

    bool isInFlight(string messageId) { return inFlightMessages.find(messageId) != inFlightMessages.end(); }

    void clearInFlight(string messageId) {
        inFlightMessages.erase(messageId);
        inFlightDeliveredAtTick.erase(messageId);
        inFlightOrder.erase(remove(inFlightOrder.begin(), inFlightOrder.end(), messageId), inFlightOrder.end());
    }

    void addToDeadLetter(Message message) { deadLetterList.push_back(message); }
};

class MessageIdFactory {
    int messageCounter = 0;

public:
    string nextMessageId() {
        messageCounter++;
        return "M" + to_string(messageCounter);
    }
};

vector<string> splitBySegment(const string& value) {
    vector<string> parts;
    stringstream stream(value);
    string segment;
    while (getline(stream, segment, '.')) parts.push_back(segment);
    return parts;
}

class TopicMatchingStrategy {
public:
    virtual bool matches(const string& pattern, const string& topic) = 0;
    virtual ~TopicMatchingStrategy() {}
};

class ExactTopicMatchingStrategy : public TopicMatchingStrategy {
public:
    bool matches(const string& pattern, const string& topic) override {
        return pattern == topic;
    }
};

class WildcardTopicMatchingStrategy : public TopicMatchingStrategy {
public:
    bool matches(const string& pattern, const string& topic) override {
        vector<string> patternParts = splitBySegment(pattern);
        vector<string> topicParts = splitBySegment(topic);
        if (patternParts.size() != topicParts.size()) return false;
        for (size_t i = 0; i < patternParts.size(); i++) {
            if (patternParts[i] != "*" && patternParts[i] != topicParts[i]) return false;
        }
        return true;
    }
};

class DeliveryObserver {
public:
    virtual void onMessagePublished(const string& topic, int matchedCount) = 0;
    virtual void onMessageAcknowledged(const string& subscriberId, const string& messageId) = 0;
    virtual void onMessageDeadLettered(const string& subscriberId, const Message& message) = 0;
    virtual ~DeliveryObserver() {}
};

class ConsoleDeliveryObserver : public DeliveryObserver {
public:
    void onMessagePublished(const string& topic, int matchedCount) override {
        cout << "Published to " << topic << ", matched " << matchedCount << " subscriber(s)" << endl;
    }
    void onMessageAcknowledged(const string& subscriberId, const string& messageId) override {
        cout << "Acknowledged " << messageId << " for " << subscriberId << endl;
    }
    void onMessageDeadLettered(const string& subscriberId, const Message& message) override {
        cout << "Dead lettered " << message.messageId << " for " << subscriberId << endl;
    }
};

class InvalidTopicPatternException : public runtime_error {
public: InvalidTopicPatternException(const string& msg) : runtime_error(msg) {}
};
class EmptyQueueException : public runtime_error {
public: EmptyQueueException(const string& msg) : runtime_error(msg) {}
};
class InvalidAcknowledgmentException : public runtime_error {
public: InvalidAcknowledgmentException(const string& msg) : runtime_error(msg) {}
};

class PubSubService {
    map<string, Subscriber> subscribers;
    vector<string> subscriberOrder;
    vector<shared_ptr<DeliveryObserver>> observers;
    ExactTopicMatchingStrategy exactStrategy;
    WildcardTopicMatchingStrategy wildcardStrategy;
    int currentTick = 0;
    int maxRetries;
    int timeoutTicks;

public:
    PubSubService(int retries, int timeout) : maxRetries(retries), timeoutTicks(timeout) {}

    void addObserver(shared_ptr<DeliveryObserver> observer) { observers.push_back(observer); }

    Subscriber& subscriberFor(string subscriberId) {
        if (subscribers.find(subscriberId) == subscribers.end()) { subscribers[subscriberId] = Subscriber(subscriberId); subscriberOrder.push_back(subscriberId); }
        return subscribers.at(subscriberId);
    }

    TopicMatchingStrategy& strategyFor(string pattern) {
        if (pattern.find('*') != string::npos) return wildcardStrategy;
        return exactStrategy;
    }

    void subscribe(string subscriberId, string pattern) {
        if (pattern.find_first_not_of(" \t\r\n") == string::npos) throw InvalidTopicPatternException("Topic pattern must not be blank");
        subscriberFor(subscriberId).addPattern(pattern);
    }

    int publish(string topic, string payload, MessageIdFactory& factory) {
        int matchedCount = 0;
        for (auto& id : subscriberOrder) {
            Subscriber& subscriber = subscribers.at(id);
            bool matched = false;
            for (auto& pattern : subscriber.topicPatterns) {
                if (strategyFor(pattern).matches(pattern, topic)) { matched = true; break; }
            }
            if (matched) {
                Message message(factory.nextMessageId(), topic, payload);
                subscriber.enqueue(message);
                matchedCount++;
            }
        }
        for (auto& obs : observers) obs->onMessagePublished(topic, matchedCount);
        return matchedCount;
    }

    Message receive(string subscriberId) {
        Subscriber& subscriber = subscriberFor(subscriberId);
        if (!subscriber.hasPending()) throw EmptyQueueException("No pending messages for " + subscriberId);
        Message message = subscriber.dequeueFront();
        subscriber.markInFlight(message, currentTick);
        return message;
    }

    void acknowledge(string subscriberId, string messageId) {
        Subscriber& subscriber = subscriberFor(subscriberId);
        if (!subscriber.isInFlight(messageId)) throw InvalidAcknowledgmentException(messageId + " is not in flight for " + subscriberId);
        subscriber.clearInFlight(messageId);
        for (auto& obs : observers) obs->onMessageAcknowledged(subscriberId, messageId);
    }

    void advanceTick() { currentTick++; }

    void checkForRedelivery() {
        for (auto& id : subscriberOrder) {
            Subscriber& subscriber = subscribers.at(id);
            vector<string> timedOut;
            for (auto& messageId : subscriber.inFlightOrder) {
                if (currentTick-subscriber.inFlightDeliveredAtTick.at(messageId) >= timeoutTicks) timedOut.push_back(messageId);
            }
            for (auto& messageId : timedOut) {
                Message message = subscriber.inFlightMessages.at(messageId);
                subscriber.clearInFlight(messageId);
                message.incrementDeliveryCount();
                if (message.deliveryCount > maxRetries) {
                    subscriber.addToDeadLetter(message);
                    for (auto& obs : observers) obs->onMessageDeadLettered(subscriber.subscriberId, message);
                } else {
                    subscriber.requeueFront(message);
                }
            }
        }
    }
};

int main() {
    PubSubService service(1, 3);
    service.addObserver(make_shared<ConsoleDeliveryObserver>());
    MessageIdFactory factory;

    service.subscribe("SubA", "orders.created");
    service.subscribe("SubB", "orders.*");
    service.subscribe("SubC", "payments.*");

    service.publish("orders.created", "Order123", factory);
    service.publish("orders.cancelled", "Order124", factory);
    service.publish("orders.created.urgent", "Order125", factory);

    Message subAMessage = service.receive("SubA");
    service.acknowledge("SubA", subAMessage.messageId);

    Message firstForB = service.receive("SubB");
    Message secondForB = service.receive("SubB");

    service.advanceTick();
    service.advanceTick();
    service.advanceTick();
    service.checkForRedelivery();

    Message redeliveredFirst = service.receive("SubB");
    service.acknowledge("SubB", redeliveredFirst.messageId);

    Message redeliveredSecond = service.receive("SubB");

    service.advanceTick();
    service.advanceTick();
    service.advanceTick();
    service.checkForRedelivery();

    try {
        service.receive("SubB");
    } catch (EmptyQueueException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    try {
        service.acknowledge("SubB", "nonexistent-id");
    } catch (InvalidAcknowledgmentException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    try {
        service.subscribe("SubD", "");
    } catch (InvalidTopicPatternException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    Subscriber& subscriberB = service.subscriberFor("SubB");
    cout << "Dead letter count for SubB: " << subscriberB.deadLetterList.size() << endl;
    for (auto& m : subscriberB.deadLetterList) {
        cout << "Dead lettered payload: " << m.payload << endl;
    }

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        PubSubService service = new PubSubService(1, 3);
        service.AddObserver(new ConsoleDeliveryObserver());
        MessageIdFactory factory = new MessageIdFactory();

        service.Subscribe("SubA", "orders.created");
        service.Subscribe("SubB", "orders.*");
        service.Subscribe("SubC", "payments.*");

        service.Publish("orders.created", "Order123", factory);
        service.Publish("orders.cancelled", "Order124", factory);
        service.Publish("orders.created.urgent", "Order125", factory);

        Message subAMessage = service.Receive("SubA");
        service.Acknowledge("SubA", subAMessage.MessageId);

        Message firstForB = service.Receive("SubB");
        Message secondForB = service.Receive("SubB");

        service.AdvanceTick();
        service.AdvanceTick();
        service.AdvanceTick();
        service.CheckForRedelivery();

        Message redeliveredFirst = service.Receive("SubB");
        service.Acknowledge("SubB", redeliveredFirst.MessageId);

        Message redeliveredSecond = service.Receive("SubB");

        service.AdvanceTick();
        service.AdvanceTick();
        service.AdvanceTick();
        service.CheckForRedelivery();

        try
        {
            service.Receive("SubB");
        }
        catch (EmptyQueueException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        try
        {
            service.Acknowledge("SubB", "nonexistent-id");
        }
        catch (InvalidAcknowledgmentException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        try
        {
            service.Subscribe("SubD", "");
        }
        catch (InvalidTopicPatternException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        Subscriber subscriberB = service.SubscriberFor("SubB");
        Console.WriteLine("Dead letter count for SubB: " + subscriberB.DeadLetterList.Count);
        foreach (Message m in subscriberB.DeadLetterList)
        {
            Console.WriteLine("Dead lettered payload: " + m.Payload);
        }
    }
}

class Message
{
    private readonly string messageId;
    private readonly string topic;
    private readonly string payload;
    private int deliveryCount;

    public Message(string messageId, string topic, string payload)
    {
        this.messageId = messageId;
        this.topic = topic;
        this.payload = payload;
        this.deliveryCount = 0;
    }

    public string MessageId { get { return messageId; } }
    public string Topic { get { return topic; } }
    public string Payload { get { return payload; } }
    public int DeliveryCount { get { return deliveryCount; } }
    public void IncrementDeliveryCount() { deliveryCount++; }
}

class Subscriber
{
    private readonly string subscriberId;
    private readonly List<string> topicPatterns = new List<string>();
    private readonly LinkedList<Message> pendingQueue = new LinkedList<Message>();
    private readonly Dictionary<string, int> inFlightDeliveredAtTick = new Dictionary<string, int>();
    private readonly Dictionary<string, Message> inFlightMessages = new Dictionary<string, Message>();
    private readonly List<string> inFlightOrder = new List<string>();
    private readonly List<Message> deadLetterList = new List<Message>();

    public Subscriber(string subscriberId)
    {
        this.subscriberId = subscriberId;
    }

    public string SubscriberId { get { return subscriberId; } }
    public List<string> TopicPatterns { get { return topicPatterns; } }
    public void AddPattern(string pattern) { topicPatterns.Add(pattern); }
    public void Enqueue(Message message) { pendingQueue.AddLast(message); }
    public bool HasPending() { return pendingQueue.Count > 0; }

    public Message DequeueFront()
    {
        Message front = pendingQueue.First.Value;
        pendingQueue.RemoveFirst();
        return front;
    }

    public void RequeueFront(Message message) { pendingQueue.AddFirst(message); }

    public void MarkInFlight(Message message, int tick)
    {
        if (!inFlightMessages.ContainsKey(message.MessageId))
        {
            inFlightOrder.Add(message.MessageId);
        }
        inFlightMessages[message.MessageId] = message;
        inFlightDeliveredAtTick[message.MessageId] = tick;
    }

    public bool IsInFlight(string messageId) { return inFlightMessages.ContainsKey(messageId); }

    public void ClearInFlight(string messageId)
    {
        inFlightMessages.Remove(messageId);
        inFlightDeliveredAtTick.Remove(messageId);
        inFlightOrder.Remove(messageId);
    }

    public List<string> InFlightOrder { get { return inFlightOrder; } }
    public Dictionary<string, Message> InFlightMessages { get { return inFlightMessages; } }
    public Dictionary<string, int> InFlightDeliveredAtTick { get { return inFlightDeliveredAtTick; } }
    public void AddToDeadLetter(Message message) { deadLetterList.Add(message); }
    public List<Message> DeadLetterList { get { return deadLetterList; } }
}

class MessageIdFactory
{
    private int messageCounter = 0;

    public string NextMessageId()
    {
        messageCounter++;
        return "M" + messageCounter;
    }
}

interface TopicMatchingStrategy
{
    bool Matches(string pattern, string topic);
}

class ExactTopicMatchingStrategy : TopicMatchingStrategy
{
    public bool Matches(string pattern, string topic)
    {
        return pattern == topic;
    }
}

class WildcardTopicMatchingStrategy : TopicMatchingStrategy
{
    public bool Matches(string pattern, string topic)
    {
        string[] patternParts = pattern.Split('.');
        string[] topicParts = topic.Split('.');
        if (patternParts.Length != topicParts.Length) return false;
        for (int i = 0; i < patternParts.Length; i++)
        {
            if (patternParts[i] != "*" && patternParts[i] != topicParts[i]) return false;
        }
        return true;
    }
}

interface DeliveryObserver
{
    void OnMessagePublished(string topic, int matchedCount);
    void OnMessageAcknowledged(string subscriberId, string messageId);
    void OnMessageDeadLettered(string subscriberId, Message message);
}

class ConsoleDeliveryObserver : DeliveryObserver
{
    public void OnMessagePublished(string topic, int matchedCount)
    {
        Console.WriteLine("Published to " + topic + ", matched " + matchedCount + " subscriber(s)");
    }

    public void OnMessageAcknowledged(string subscriberId, string messageId)
    {
        Console.WriteLine("Acknowledged " + messageId + " for " + subscriberId);
    }

    public void OnMessageDeadLettered(string subscriberId, Message message)
    {
        Console.WriteLine("Dead lettered " + message.MessageId + " for " + subscriberId);
    }
}

class InvalidTopicPatternException : Exception
{
    public InvalidTopicPatternException(string msg) : base(msg) { }
}

class EmptyQueueException : Exception
{
    public EmptyQueueException(string msg) : base(msg) { }
}

class InvalidAcknowledgmentException : Exception
{
    public InvalidAcknowledgmentException(string msg) : base(msg) { }
}

class PubSubService
{
    private readonly Dictionary<string, Subscriber> subscribers = new Dictionary<string, Subscriber>();
    private readonly List<string> subscriberOrder = new List<string>();
    private readonly List<DeliveryObserver> observers = new List<DeliveryObserver>();
    private readonly ExactTopicMatchingStrategy exactStrategy = new ExactTopicMatchingStrategy();
    private readonly WildcardTopicMatchingStrategy wildcardStrategy = new WildcardTopicMatchingStrategy();
    private readonly object sync = new object();
    private int currentTick = 0;
    private readonly int maxRetries;
    private readonly int timeoutTicks;

    public PubSubService(int maxRetries, int timeoutTicks)
    {
        this.maxRetries = maxRetries;
        this.timeoutTicks = timeoutTicks;
    }

    public void AddObserver(DeliveryObserver observer) { observers.Add(observer); }

    public Subscriber SubscriberFor(string subscriberId)
    {
        Subscriber subscriber;
        if (!subscribers.TryGetValue(subscriberId, out subscriber))
        {
            subscriber = new Subscriber(subscriberId);
            subscribers[subscriberId] = subscriber;
            subscriberOrder.Add(subscriberId);
        }
        return subscriber;
    }

    private TopicMatchingStrategy StrategyFor(string pattern)
    {
        if (pattern.Contains("*")) return wildcardStrategy;
        return exactStrategy;
    }

    public void Subscribe(string subscriberId, string pattern)
    {
        if (pattern == null || pattern.Trim().Length == 0)
        {
            throw new InvalidTopicPatternException("Topic pattern must not be blank");
        }
        SubscriberFor(subscriberId).AddPattern(pattern);
    }

    public int Publish(string topic, string payload, MessageIdFactory factory)
    {
        int matchedCount = 0;
        foreach (string id in subscriberOrder)
        {
            Subscriber subscriber = subscribers[id];
            bool matched = false;
            foreach (string pattern in subscriber.TopicPatterns)
            {
                if (StrategyFor(pattern).Matches(pattern, topic)) { matched = true; break; }
            }
            if (matched)
            {
                Message message = new Message(factory.NextMessageId(), topic, payload);
                subscriber.Enqueue(message);
                matchedCount++;
            }
        }
        foreach (DeliveryObserver obs in observers) obs.OnMessagePublished(topic, matchedCount);
        return matchedCount;
    }

    public Message Receive(string subscriberId)
    {
        lock (sync)
        {
            Subscriber subscriber = SubscriberFor(subscriberId);
            if (!subscriber.HasPending())
            {
                throw new EmptyQueueException("No pending messages for " + subscriberId);
            }
            Message message = subscriber.DequeueFront();
            subscriber.MarkInFlight(message, currentTick);
            return message;
        }
    }

    public void Acknowledge(string subscriberId, string messageId)
    {
        Subscriber subscriber = SubscriberFor(subscriberId);
        if (!subscriber.IsInFlight(messageId))
        {
            throw new InvalidAcknowledgmentException(messageId + " is" + " not in flight for " + subscriberId);
        }
        subscriber.ClearInFlight(messageId);
        foreach (DeliveryObserver obs in observers) obs.OnMessageAcknowledged(subscriberId, messageId);
    }

    public void AdvanceTick() { currentTick++; }

    public void CheckForRedelivery()
    {
        foreach (string id in subscriberOrder)
        {
            Subscriber subscriber = subscribers[id];
            List<string> timedOut = new List<string>();
            foreach (string messageId in subscriber.InFlightOrder)
            {
                if (currentTick - subscriber.InFlightDeliveredAtTick[messageId] >= timeoutTicks) timedOut.Add(messageId);
            }
            foreach (string messageId in timedOut)
            {
                Message message = subscriber.InFlightMessages[messageId];
                subscriber.ClearInFlight(messageId);
                message.IncrementDeliveryCount();
                if (message.DeliveryCount > maxRetries)
                {
                    subscriber.AddToDeadLetter(message);
                    foreach (DeliveryObserver obs in observers) obs.OnMessageDeadLettered(subscriber.SubscriberId, message);
                }
                else
                {
                    subscriber.RequeueFront(message);
                }
            }
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type Message struct {
	messageID     string
	topic         string
	payload       string
	deliveryCount int
}

func NewMessage(messageID, topic, payload string) *Message {
	return &Message{messageID: messageID, topic: topic, payload: payload, deliveryCount: 0}
}

func (m *Message) MessageID() string { return m.messageID }

func (m *Message) Topic() string { return m.topic }

func (m *Message) Payload() string { return m.payload }

func (m *Message) DeliveryCount() int { return m.deliveryCount }

func (m *Message) IncrementDeliveryCount() { m.deliveryCount++ }

type Subscriber struct {
	subscriberID            string
	topicPatterns           []string
	pendingQueue            []*Message
	inFlightDeliveredAtTick map[string]int
	inFlightMessages        map[string]*Message
	inFlightOrder           []string
	deadLetterList          []*Message
}

func NewSubscriber(subscriberID string) *Subscriber {
	return &Subscriber{
		subscriberID:            subscriberID,
		inFlightDeliveredAtTick: make(map[string]int),
		inFlightMessages:        make(map[string]*Message),
	}
}

func (s *Subscriber) SubscriberID() string { return s.subscriberID }

func (s *Subscriber) TopicPatterns() []string { return s.topicPatterns }

func (s *Subscriber) AddPattern(pattern string) { s.topicPatterns = append(s.topicPatterns, pattern) }

func (s *Subscriber) Enqueue(message *Message) { s.pendingQueue = append(s.pendingQueue, message) }

func (s *Subscriber) HasPending() bool { return len(s.pendingQueue) > 0 }

func (s *Subscriber) DequeueFront() *Message {
	front := s.pendingQueue[0]
	s.pendingQueue = s.pendingQueue[1:]
	return front
}

func (s *Subscriber) RequeueFront(message *Message) {
	s.pendingQueue = append([]*Message{message}, s.pendingQueue...)
}

func (s *Subscriber) MarkInFlight(message *Message, tick int) {
	if _, ok := s.inFlightMessages[message.MessageID()]; !ok {
		s.inFlightOrder = append(s.inFlightOrder, message.MessageID())
	}
	s.inFlightMessages[message.MessageID()] = message
	s.inFlightDeliveredAtTick[message.MessageID()] = tick
}

func (s *Subscriber) IsInFlight(messageID string) bool {
	_, ok := s.inFlightMessages[messageID]
	return ok
}

func (s *Subscriber) ClearInFlight(messageID string) {
	delete(s.inFlightMessages, messageID)
	delete(s.inFlightDeliveredAtTick, messageID)
	for i, id := range s.inFlightOrder {
		if id == messageID {
			s.inFlightOrder = append(s.inFlightOrder[:i], s.inFlightOrder[i+1:]...)
			break
		}
	}
}

func (s *Subscriber) InFlightOrder() []string { return s.inFlightOrder }

func (s *Subscriber) InFlightMessages() map[string]*Message { return s.inFlightMessages }

func (s *Subscriber) InFlightDeliveredAtTick() map[string]int { return s.inFlightDeliveredAtTick }

func (s *Subscriber) AddToDeadLetter(message *Message) {
	s.deadLetterList = append(s.deadLetterList, message)
}

func (s *Subscriber) DeadLetterList() []*Message { return s.deadLetterList }

type MessageIdFactory struct {
	messageCounter int
}

func (f *MessageIdFactory) NextMessageID() string {
	f.messageCounter++
	return fmt.Sprintf("M%d", f.messageCounter)
}

type TopicMatchingStrategy interface {
	Matches(pattern, topic string) bool
}

type ExactTopicMatchingStrategy struct{}

func (s *ExactTopicMatchingStrategy) Matches(pattern, topic string) bool {
	return pattern == topic
}

type WildcardTopicMatchingStrategy struct{}

func (s *WildcardTopicMatchingStrategy) Matches(pattern, topic string) bool {
	patternParts := strings.Split(pattern, ".")
	topicParts := strings.Split(topic, ".")
	if len(patternParts) != len(topicParts) {
		return false
	}
	for i := 0; i < len(patternParts); i++ {
		if patternParts[i] != "*" && patternParts[i] != topicParts[i] {
			return false
		}
	}
	return true
}

type DeliveryObserver interface {
	OnMessagePublished(topic string, matchedCount int)
	OnMessageAcknowledged(subscriberID, messageID string)
	OnMessageDeadLettered(subscriberID string, message *Message)
}

type ConsoleDeliveryObserver struct{}

func (o *ConsoleDeliveryObserver) OnMessagePublished(topic string, matchedCount int) {
	fmt.Printf("Published to %s, matched %d subscriber(s)\n", topic, matchedCount)
}

func (o *ConsoleDeliveryObserver) OnMessageAcknowledged(subscriberID, messageID string) {
	fmt.Printf("Acknowledged %s for %s\n", messageID, subscriberID)
}

func (o *ConsoleDeliveryObserver) OnMessageDeadLettered(subscriberID string, message *Message) {
	fmt.Printf("Dead lettered %s for %s\n", message.MessageID(), subscriberID)
}

type InvalidTopicPatternException struct{ message string }

func (e *InvalidTopicPatternException) Error() string { return e.message }

type EmptyQueueException struct{ message string }

func (e *EmptyQueueException) Error() string { return e.message }

type InvalidAcknowledgmentException struct{ message string }

func (e *InvalidAcknowledgmentException) Error() string { return e.message }

type PubSubService struct {
	subscribers      map[string]*Subscriber
	subscriberOrder  []string
	observers        []DeliveryObserver
	exactStrategy    *ExactTopicMatchingStrategy
	wildcardStrategy *WildcardTopicMatchingStrategy
	currentTick      int
	maxRetries       int
	timeoutTicks     int
}

func NewPubSubService(maxRetries, timeoutTicks int) *PubSubService {
	return &PubSubService{
		subscribers:      make(map[string]*Subscriber),
		exactStrategy:    &ExactTopicMatchingStrategy{},
		wildcardStrategy: &WildcardTopicMatchingStrategy{},
		maxRetries:       maxRetries,
		timeoutTicks:     timeoutTicks,
	}
}

func (p *PubSubService) AddObserver(observer DeliveryObserver) {
	p.observers = append(p.observers, observer)
}

func (p *PubSubService) SubscriberFor(subscriberID string) *Subscriber {
	subscriber, ok := p.subscribers[subscriberID]
	if !ok {
		subscriber = NewSubscriber(subscriberID)
		p.subscribers[subscriberID] = subscriber
		p.subscriberOrder = append(p.subscriberOrder, subscriberID)
	}
	return subscriber
}

func (p *PubSubService) strategyFor(pattern string) TopicMatchingStrategy {
	if strings.Contains(pattern, "*") {
		return p.wildcardStrategy
	}
	return p.exactStrategy
}

func (p *PubSubService) Subscribe(subscriberID, pattern string) error {
	if strings.TrimSpace(pattern) == "" {
		return &InvalidTopicPatternException{"Topic pattern must not be blank"}
	}
	p.SubscriberFor(subscriberID).AddPattern(pattern)
	return nil
}

func (p *PubSubService) Publish(topic, payload string, factory *MessageIdFactory) int {
	matchedCount := 0
	for _, id := range p.subscriberOrder {
		subscriber := p.subscribers[id]
		matched := false
		for _, pattern := range subscriber.TopicPatterns() {
			if p.strategyFor(pattern).Matches(pattern, topic) {
				matched = true
				break
			}
		}
		if matched {
			message := NewMessage(factory.NextMessageID(), topic, payload)
			subscriber.Enqueue(message)
			matchedCount++
		}
	}
	for _, obs := range p.observers {
		obs.OnMessagePublished(topic, matchedCount)
	}
	return matchedCount
}

func (p *PubSubService) Receive(subscriberID string) (*Message, error) {
	subscriber := p.SubscriberFor(subscriberID)
	if !subscriber.HasPending() {
		return nil, &EmptyQueueException{"No pending messages for " + subscriberID}
	}
	message := subscriber.DequeueFront()
	subscriber.MarkInFlight(message, p.currentTick)
	return message, nil
}

func (p *PubSubService) Acknowledge(subscriberID, messageID string) error {
	subscriber := p.SubscriberFor(subscriberID)
	if !subscriber.IsInFlight(messageID) {
		return &InvalidAcknowledgmentException{messageID + " is not in flight for " + subscriberID}
	}
	subscriber.ClearInFlight(messageID)
	for _, obs := range p.observers {
		obs.OnMessageAcknowledged(subscriberID, messageID)
	}
	return nil
}

func (p *PubSubService) AdvanceTick() { p.currentTick++ }

func (p *PubSubService) CheckForRedelivery() {
	for _, id := range p.subscriberOrder {
		subscriber := p.subscribers[id]
		var timedOut []string
		for _, messageID := range subscriber.InFlightOrder() {
			if p.currentTick-subscriber.InFlightDeliveredAtTick()[messageID] >= p.timeoutTicks {
				timedOut = append(timedOut, messageID)
			}
		}
		for _, messageID := range timedOut {
			message := subscriber.InFlightMessages()[messageID]
			subscriber.ClearInFlight(messageID)
			message.IncrementDeliveryCount()
			if message.DeliveryCount() > p.maxRetries {
				subscriber.AddToDeadLetter(message)
				for _, obs := range p.observers {
					obs.OnMessageDeadLettered(subscriber.SubscriberID(), message)
				}
			} else {
				subscriber.RequeueFront(message)
			}
		}
	}
}

func main() {
	service := NewPubSubService(1, 3)
	service.AddObserver(&ConsoleDeliveryObserver{})
	factory := &MessageIdFactory{}

	service.Subscribe("SubA", "orders.created")
	service.Subscribe("SubB", "orders.*")
	service.Subscribe("SubC", "payments.*")

	service.Publish("orders.created", "Order123", factory)
	service.Publish("orders.cancelled", "Order124", factory)
	service.Publish("orders.created.urgent", "Order125", factory)

	subAMessage, _ := service.Receive("SubA")
	service.Acknowledge("SubA", subAMessage.MessageID())

	service.Receive("SubB")
	service.Receive("SubB")

	service.AdvanceTick()
	service.AdvanceTick()
	service.AdvanceTick()
	service.CheckForRedelivery()

	redeliveredFirst, _ := service.Receive("SubB")
	service.Acknowledge("SubB", redeliveredFirst.MessageID())

	service.Receive("SubB")

	service.AdvanceTick()
	service.AdvanceTick()
	service.AdvanceTick()
	service.CheckForRedelivery()

	if _, err := service.Receive("SubB"); err != nil {
		if e, ok := err.(*EmptyQueueException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	if err := service.Acknowledge("SubB", "nonexistent-id"); err != nil {
		if e, ok := err.(*InvalidAcknowledgmentException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	if err := service.Subscribe("SubD", ""); err != nil {
		if e, ok := err.(*InvalidTopicPatternException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	subscriberB := service.SubscriberFor("SubB")
	fmt.Printf("Dead letter count for SubB: %d\n", len(subscriberB.DeadLetterList()))
	for _, m := range subscriberB.DeadLetterList() {
		fmt.Println("Dead lettered payload: " + m.Payload())
	}
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/pubsub/
  Message.java
  Subscriber.java
  MessageIdFactory.java
  TopicMatchingStrategy.java
  ExactTopicMatchingStrategy.java
  WildcardTopicMatchingStrategy.java
  DeliveryObserver.java
  ConsoleDeliveryObserver.java
  PubSubService.java
  exceptions/
    InvalidTopicPatternException.java
    EmptyQueueException.java
    InvalidAcknowledgmentException.java
  Main.java
```

**python**

```python
pubsub/
  __init__.py
  message.py
  subscriber.py
  message_id_factory.py
  topic_matching_strategy.py
  delivery_observer.py
  exceptions.py
  pubsub_service.py
  main.py
```

**cpp**

```cpp
pubsub/
  include/
    Message.h
    Subscriber.h
    MessageIdFactory.h
    TopicMatchingStrategy.h
    DeliveryObserver.h
    Exceptions.h
    PubSubService.h
  src/
    MessageIdFactory.cpp
    WildcardTopicMatchingStrategy.cpp
    PubSubService.cpp
    main.cpp
```

**csharp**

```csharp
pubsub/
  Message.cs
  Subscriber.cs
  MessageIdFactory.cs
  TopicMatchingStrategy.cs
  DeliveryObserver.cs
  Exceptions.cs
  PubsubService.cs
  Program.cs
```

**go**

```go
pubsub/
  message.go
  subscriber.go
  message_id_factory.go
  topic_matching_strategy.go
  delivery_observer.go
  exceptions.go
  pubsub_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String[] tree = {
            "src/main/java/pubsub/",
            "  Message.java",
            "  Subscriber.java",
            "  MessageIdFactory.java",
            "  TopicMatchingStrategy.java",
            "  ExactTopicMatchingStrategy.java",
            "  WildcardTopicMatchingStrategy.java",
            "  DeliveryObserver.java",
            "  ConsoleDeliveryObserver.java",
            "  PubSubService.java",
            "  exceptions/",
            "    InvalidTopicPatternException.java",
            "    EmptyQueueException.java",
            "    InvalidAcknowledgmentException.java",
            "  Main.java"
        };
        for (String line : tree) {
            System.out.println(line);
        }
    }
}

```

---

## Interview Discussion Points

- Why does redelivery put a message back at the FRONT of the queue rather than the back? To preserve as much of the original delivery order as possible, a message that already waited once should generally be retried before newer messages that have not been attempted at all.
- Why require the same number of segments for a wildcard match instead of letting a wildcard match zero or more segments? Because a single-segment wildcard is simple to reason about and implement correctly, a multi-level wildcard is explicitly called out as a natural but more complex follow-up.
- How would you extend this to guarantee exactly-once delivery instead of at-least-once? Track processed message ids per subscriber (an idempotency-style approach) so a redelivered message that was actually already handled can be recognized and skipped, at the cost of extra bookkeeping.

---

## Trade-offs & Alternative Designs

- **At-least-once with acknowledgment vs fire-and-forget observer callbacks:** acknowledgment-based delivery survives a subscriber that is temporarily slow or crashes mid-processing, at the cost of extra bookkeeping (queues, in-flight tracking, redelivery sweeps) that a simple observer callback does not need.
- **Single-segment wildcard vs full multi-level wildcard matching:** a single-segment wildcard is simple and fast to evaluate, at the cost of not supporting patterns that should match a variable-depth topic hierarchy.
- **Deterministic tick-based timeouts vs real wall-clock timeouts:** tick-based timeouts make behavior fully reproducible and testable, at the cost of needing an explicit driver to advance time, rather than timeouts simply happening on their own in real time.

---

## Production Considerations & Best Practices

- Persist messages and their per-subscriber delivery status in a durable store using the schema in the Database Design section, so in-flight state survives a service restart.
- Replace the deterministic tick counter with a real wall-clock timeout check driven by a background sweep thread in production.
- Alert on a growing dead-letter list per subscriber, since it usually signals a bug or outage in that subscriber's processing logic.
- Partition topics across multiple broker instances in a large-scale deployment, so publish and delivery load is not bottlenecked on a single process.
