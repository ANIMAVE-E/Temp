# Design Notification Service

*High Level Design Interview Practice › Asynchronous Systems*

Difficulty: **Medium** · Asked: **High** · Companies: Amazon, Google, Meta · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-notification-service

## 1. Problem Statement

Design a notification service, the system responsible for taking one logical event, such as an order shipping or a suspicious login, and reliably reaching the affected user through one of several possible channels: push notification, SMS, or email. This is the first problem in this project's final category, Asynchronous Systems, and it introduces a fan-out shape genuinely different from the fan-out already covered elsewhere. Live comments and the news feed fan a single event out to many different users. This fans a single event out across multiple channels for one single user, gated by that user's own preferences, with automatic fallback if the preferred channel does not confirm delivery.

![One logical notification event is gated by the user's own per-channel preferences, then tried across channels in priority order, stopping the instant one confirms delivery, or honestly reporting undelivered if none do](../images/design-notification-service/1785207979641-423727629.png)

The two techniques that define this design are per-user, per-channel preference gating with an urgency bypass, so a user's own opt-out choices are respected for ordinary messages but cannot silence a genuinely critical alert about their own account, and channel fallback with delivery confirmation, trying channels in priority order and stopping at the first one that genuinely confirms the message landed, rather than blindly firing at every channel at once.

---

## 2. Functional Requirements

A triggering event elsewhere in the platform should be able to request a notification be sent to a specific user, optionally marked urgent. The system should respect that user's own per-channel preferences for ordinary, non-urgent messages. A genuinely urgent notification should still reach the user through some channel, regardless of that user's opt-out preferences. The system should attempt delivery through channels in priority order, stopping as soon as one channel confirms the message actually landed. If no allowed channel confirms delivery, the system should honestly report the notification as undelivered rather than silently assuming success.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first two are in direct, deliberate tension with each other, which is exactly what the urgency bypass exists to resolve.

![Respecting each user's own channel preferences, still reaching the user for genuinely urgent events, avoiding notification fatigue, delivering time-sensitive notifications within seconds, and knowing definitively whether a notification actually landed](../images/design-notification-service/1785207994496-442819247.png)

Respecting each user's own channel preferences means a user opting out of a channel for ordinary messages must genuinely stop receiving them there. Still reaching the user for urgent events means a security alert or other critical, account-affecting event should still reach the user through some channel, even one they have otherwise opted out of. Avoiding notification fatigue means many similar low-priority events arriving in a short window should collapse into a single digest rather than many separate, redundant pings. Delivering time-sensitive notifications quickly means an urgent notification needs its first delivery attempt to begin within a few seconds of the triggering event. And knowing definitively whether a notification landed means the sender needs a genuine, confirmed answer from the channel itself, not an optimistic assumption that firing a request was the same thing as delivering it.

---

## 4. Clarifying Questions

- What exactly counts as urgent enough to bypass a user's own channel preferences, and who decides that classification for a given event type?
- Should the channel fallback order be fixed platform-wide, or configurable per event type, for example security alerts preferring SMS first while marketing preferring email first?
- Is digesting and batching similar low-priority notifications in scope in depth, or can this design treat it as a later addition on top of the core delivery path?
- What counts as a genuine delivery confirmation for each channel, a network-level acknowledgment from the provider, or an actual read receipt from the user?
- Should a user be able to configure quiet hours during which even allowed channels defer non-urgent notifications until later?

---

## 5. Assumptions & Constraints

This design assumes urgency is decided by the triggering event itself at the moment it requests a notification, based on a small, well-known set of event types classified as urgent, such as security alerts, rather than by any per-notification manual review. Delivery confirmation is assumed to mean a network-level acknowledgment from the channel's own provider that the message was accepted for delivery, not a full read receipt from the user, since requiring the latter would make honest, timely fallback impossible for channels like SMS that rarely offer one. Digesting and batching of low-priority notifications is assumed to be a layer that groups events before they ever reach the core preference-gating and fallback path described here, keeping that core path's logic simple and testable on its own.

---

## 6. Capacity Estimation

A large platform can realistically trigger millions of individual notification events across a single busy day, with a widely relevant event, such as a platform-wide incident notice, capable of spiking a large burst of notifications within the very same minute. Urgent notifications specifically need their first delivery attempt to begin within a few seconds of the triggering event, since the entire point of urgency classification is timely reach.

![A large platform can trigger millions of notification events a day, a widely relevant event can spike a burst within the same minute, and urgent notifications need their first attempt within a few seconds](../images/design-notification-service/1785207999984-272495737.png)

---

## 7. High-Level Architecture

A triggering event elsewhere in the platform reaches the notification service, which reads the affected user's own per-channel preferences to determine which channels are allowed for this particular message. The channel fallback router then tries those allowed channels in priority order, handing each attempt to that channel's own dedicated worker, push, SMS, or email, stopping the instant any one of them confirms delivery.

![A triggering event reaches the notification service, which checks per-user channel preferences and routes through a channel fallback router to independent push, SMS, and email workers](../images/design-notification-service/1785208013224-721023815.png)

### 7.1 Preference Gating

Each channel under consideration for a given notification is checked against that user's own stored preference for it. If the user has opted in, the channel is included among those this notification may use; if they have opted out and the message is not urgent, that channel is excluded entirely, never even attempted.

![A channel is allowed only if the user has opted into it, unless the message is urgent, in which case a channel the user opted out of is still excluded only from this specific gating step for non-urgent traffic](../images/design-notification-service/1785396513112-777249024.png)

### 7.2 The Urgency Bypass

A genuinely urgent notification, such as a security alert about the user's own account, bypasses per-channel opt-out preferences entirely, every channel becomes eligible regardless of what the user has otherwise chosen. This exists specifically because a user should never be able to accidentally silence a critical alert about their own account simply by having opted out of routine notifications on a given channel.

![A genuinely urgent notification bypasses the user's own opt out preferences entirely, since a user should not be able to accidentally silence a critical alert about their own account](../images/design-notification-service/1785208034196-275134460.png)

### 7.3 Channel Fallback

Delivery is attempted through the highest-priority allowed channel first. If that channel confirms delivery, the process stops immediately, no further channels are tried. If it does not confirm, whether due to an outage, a rate limit, or simply an unreachable device, the request falls through to the next allowed channel in priority order, continuing until one confirms or the allowed channels are exhausted.

![Delivery is attempted through the highest priority allowed channel first, stopping immediately on confirmation, or falling through to the next allowed channel if it does not confirm](../images/design-notification-service/1785208044441-764624813.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Notification Service | The entry point that accepts a triggering event and coordinates its delivery | The single place every notification request passes through | Scales horizontally, stateless per request |
| Preference Store | Holds each user's own per-channel opt-in and opt-out settings | What the preference gating step reads on every non-urgent request | Read-heavy, benefits from aggressive, short-lived caching |
| Channel Fallback Router | Tries allowed channels in priority order and stops at the first confirmation | Where the fallback guarantee is actually enforced | Stateless per notification, scales with total notification volume |
| Push, SMS, and Email Workers | Each independently attempts delivery through its own specific provider | Isolates one channel's own outages or rate limits from every other channel | Each channel scales its own worker pool independently |
| Digest and Batching Layer | Groups similar low-priority events before they reach the core delivery path | Prevents notification fatigue from many small, similar events | Scales with event volume, operates upstream of the core path |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /notifications/send | POST | Request a notification be sent to a user, with an urgency flag and a channel priority list |
| /users/:userId/preferences | GET | Read a user's own current per-channel preferences |
| /users/:userId/preferences | PUT | Update a user's own per-channel opt-in and opt-out settings |

The send endpoint deliberately requires an explicit urgency flag rather than inferring it, forcing every calling system elsewhere in the platform to make a conscious, auditable decision about whether a given event genuinely deserves to bypass user preferences.

---

## 10. Database Design

![User with many ChannelPreferences and many NotificationEvents, each NotificationEvent generating one or more DeliveryAttempts across different channels](../images/design-notification-service/1785209478921-569929592.png)

ChannelPreference is deliberately small and read-optimized, one row per user per channel, since it sits directly on the hot path of every non-urgent notification decision.

---

## 11. Data Modeling Decisions

A user's channel preferences are modeled as a small, independently cacheable set of rows precisely because they are read on nearly every notification but change rarely, the opposite read-write ratio of the delivery attempt log, which is written constantly but read far less often, mostly for support and analytics. Every delivery attempt, confirmed or not, across every channel tried, is recorded, giving a complete, honest picture of exactly how a given notification was, or was not, ultimately delivered.

---

## 12. High-Level Data Flow

### 12.1 Normal Delivery Flow

![A non-urgent notification is filtered by the user's own preferences, fails to confirm on push, and successfully falls through to SMS](../images/design-notification-service/1785209496862-712393699.png)

### 12.2 Urgent Bypass Flow

![An urgent notification bypasses the user's own opt-out preferences entirely, falling through push and SMS before finally confirming on email, a channel the user had otherwise disabled](../images/design-notification-service/1785209517469-933868290.png)

---

## 13. Detailed Workflows

The happy path is the normal delivery flow above, a preference-filtered set of channels tried in order until one confirms. The workflow worth walking through separately is the urgent bypass, where the exact same fallback mechanism runs, but against a channel list unfiltered by the user's own preferences, this is deliberately the same code path with a different input, not a separate, parallel implementation, keeping the two behaviors consistent and easy to reason about together.

---

## 14. Caching Strategy

![A user's own channel preferences, read on nearly every notification, are cached with a short refresh so a recent preference change still takes effect promptly](../images/design-notification-service/1785208087601-612044892.png)

Caching preference lookups aggressively is essential here, since they sit directly on the hot path of every non-urgent decision, but the cache is deliberately kept short-lived rather than indefinite, so a user who just opted out of a channel does not keep receiving it there for an extended period afterward.

---

## 15. Message Queues & Async Processing

![Every triggered notification event is routed into a separate queue per channel type, with each channel's own worker pool draining its queue independently](../images/design-notification-service/1785208095280-613901795.png)

Separating channels into their own independent queues is what isolates one channel's own slowdown or outage, such as an SMS provider rate limit, from ever backing up delivery attempts for a completely unrelated channel like push.

---

## 16. Load Balancing Strategy

![A notification allowed to use a given channel is load balanced across that channel's own independent worker pool, entirely separate from every other channel's pool](../images/design-notification-service/1785208099778-681719662.png)

Each channel's worker pool is scaled and load balanced completely independently of every other channel's, since push, SMS, and email each have entirely different provider rate limits, latency characteristics, and failure modes.

---

## 17. Scaling Strategy

![A single channel's queue depth growing faster than its own worker pool can drain triggers adding more workers to that one channel's pool independently](../images/design-notification-service/1785208106109-2371385.png)

Scaling here means growing one specific channel's own worker pool in response to that channel's own observed load, never scaling all channels together as one undifferentiated unit, since their real-world bottlenecks are entirely unrelated to each other.

---

## 18. Database Scaling

The preference store scales as a small, read-heavy dataset, easily replicated widely given how infrequently it changes relative to how often it is read. The delivery attempt log scales as an ordinary, append-heavy, time-partitioned log, similar in shape to this project's existing time-series design, read far more for later analysis than for any single live delivery decision.

---

## 19. Consistency & Availability

![A user's own current channel preferences should be read reasonably fresh, since a stale read could send through a channel they just disabled; the historical delivery attempt log is only eventually consistent, fine for audit and analytics](../images/design-notification-service/1785208109118-487322475.png)

Preference freshness matters because a stale read has a real, user-visible consequence, sending through a channel the user believed they had just turned off, while the delivery attempt log exists purely for audit and analytics and can lag without affecting any live decision.

---

## 20. Reliability & Fault Tolerance

![One channel's worker pool becoming fully unavailable is handled by the same fallback chain that handles an ordinary non-confirmation, continuing to the next allowed channel without the sender needing to know a whole channel was down](../images/design-notification-service/1785208116372-368570259.png)

The fallback mechanism itself doubles as the reliability mechanism, a full outage of one channel's provider looks, from the fallback router's point of view, exactly like that channel simply failing to confirm every attempt, so no separate outage-handling logic is needed at all.

---

## 21. Security Considerations

![An outgoing notification is only sent if it originates from a genuine, authenticated internal trigger; a forged or unauthenticated trigger is rejected before ever reaching a real user](../images/design-notification-service/1785208121855-855851965.png)

Preventing notification spoofing, a malicious or compromised system triggering fake, convincing notifications, such as a fraudulent security alert used for phishing, is this design's defining security concern, distinct from every other category's angle in this project, since users are conditioned to trust and act on notifications that appear to come from the platform itself.

---

## 22. Monitoring & Observability

Per-channel confirmation rate is the most important thing to watch, a sudden drop for one specific channel signals a provider-side outage or rate-limit issue before it fully exhausts that channel's fallback capacity. The rate of notifications that exhaust every allowed channel without ever confirming is also worth tracking closely, since it directly measures how often users are genuinely not being reached at all.

---

## 23. Bottlenecks & Single Points of Failure

![A single channel provider having its own rate limit or outage, preference lookups on the hot path if not cached aggressively enough, and a single widely relevant event triggering an enormous simultaneous burst across all channels](../images/design-notification-service/1785208127149-681207219.png)

Unlike several other designs in this project, none of these bottlenecks are structural single-writer requirements, they are ordinary capacity and dependency risks, each channel's own worker pool and provider relationship is the natural place to add resilience and headroom independently.

---

## 24. Trade-Offs

| Approach | Respects user preference | Reaches user for urgent events | Where it breaks down |
|---|---|---|---|
| Preference gating with an urgency bypass and channel fallback | Yes, for ordinary messages | Yes, urgent messages bypass opt-outs entirely | Requires every calling system to correctly classify urgency |
| Always send through every channel regardless of preference | No, actively disrespects a user's own explicit opt-out choices | Yes, trivially | Causes real notification fatigue and user trust erosion over time |
| Strictly respect preference with no urgency bypass at all | Yes, fully | No, a user could accidentally silence a critical account alert | A genuinely dangerous gap for security-relevant notifications |

> Preference gating combined with an urgency bypass and channel fallback is the right default because it is the only approach that respects a user's ordinary choices while still guaranteeing that a genuinely critical alert about their own account can never be accidentally silenced.

---

## 25. Cost Optimization

Stopping the fallback chain the instant any channel confirms delivery is itself a meaningful cost optimization, avoiding unnecessary sends through every remaining channel once the user has genuinely already been reached. Digesting and batching similar low-priority notifications before they reach the core delivery path further reduces total send volume across every channel, particularly for high-frequency, low-urgency event types.

---

## 26. Edge Cases

- A user has opted out of every single channel and a non-urgent notification is triggered for them, correctly resulting in the notification being honestly suppressed rather than forced through any channel.
- A user has opted out of every channel but an urgent notification is triggered, correctly bypassing every opt-out and still attempting delivery across all channels.
- A channel confirms delivery but the confirmation itself is delayed past when the next channel in the fallback chain was already attempted, correctly still recorded as a successful delivery on the first channel, with the redundant later attempt simply not needed.
- A user updates their preferences at the exact moment a notification is being evaluated, correctly resolved by whichever preference state the read happened to observe, an acceptable, bounded staleness given the short cache refresh window.

---

## 27. Production Considerations

A change to which event types are classified as urgent needs careful, deliberate review, since over-classifying routine events as urgent erodes the entire point of the preference system, while under-classifying a genuinely critical event risks a user never being reached about it. Per-channel confirmation rates deserve their own dedicated alerting, a silent, gradual drop in one channel's confirmation rate can go unnoticed far longer than an obvious, total outage would.

---

## 28. Future Improvements

User-configurable quiet hours, deferring non-urgent notifications until a user-chosen time window even on an otherwise allowed channel, could be layered on top of this same preference-gating architecture as an additional filtering step. Smarter, adaptive channel ordering, learning per-user which channel has historically confirmed fastest for them rather than using one fixed, platform-wide priority order, would let the fallback chain reach most users on its very first attempt more often.

---

## 29. Follow-Up Questions

- How would you extend this design to support user-configurable quiet hours for non-urgent notifications?
- How would you design adaptive, per-user channel ordering based on each user's own historical confirmation speed?
- How would you detect and prevent a compromised internal system from triggering convincing but fraudulent urgent notifications?

---

## 30. Final Architecture Diagram

![The complete system: a triggering event flows through the notification service and preference store into a channel fallback router, reaching independent push, SMS, and email workers, with an authenticity check and monitoring watching the critical path closely](../images/design-notification-service/1785208130402-884839367.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of preference gating, the urgency bypass, and channel fallback, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating a non-urgent notification correctly filtered and falling through to a second channel, an urgent notification correctly bypassing an opted-out channel, and a fully opted-out non-urgent notification correctly suppressed entirely.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        NotificationService service = new NotificationService();
        service.setPreference("alice", "push", true);
        service.setPreference("alice", "sms", true);
        service.setPreference("alice", "email", false);

        List<String> priority = Arrays.asList("push", "sms", "email");

        // Notification 1: not urgent, push fails to confirm, falls through to sms
        Map<String, Boolean> ack1 = new LinkedHashMap<>();
        ack1.put("push", false);
        ack1.put("sms", true);
        ack1.put("email", true);
        System.out.println(service.send("alice", "Your order shipped", priority, false, ack1));

        // Notification 2: urgent, bypasses alice's own email opt-out, push and sms fail, email confirms
        Map<String, Boolean> ack2 = new LinkedHashMap<>();
        ack2.put("push", false);
        ack2.put("sms", false);
        ack2.put("email", true);
        System.out.println(service.send("alice", "Security alert: new login", priority, true, ack2));

        // Notification 3: not urgent, only email offered, but alice has opted out and it is not urgent
        Map<String, Boolean> ack3 = new LinkedHashMap<>();
        ack3.put("email", true);
        System.out.println(service.send("alice", "Weekly newsletter", Arrays.asList("email"), false, ack3));
    }
}

// A notification service: per-user, per-channel preferences gate which
// channels an ordinary message may use, an urgent message bypasses that
// gating entirely, and channels are tried in priority order, stopping at
// the first one that genuinely confirms delivery.
class NotificationService {
    private final Map<String, Map<String, Boolean>> preferences = new HashMap<>();

    void setPreference(String userId, String channel, boolean optedIn) {
        preferences.computeIfAbsent(userId, k -> new HashMap<>()).put(channel, optedIn);
    }

    String send(String userId, String message, List<String> priorityChannels, boolean urgent, Map<String, Boolean> simulatedAck) {
        List<String> allowed = new ArrayList<>();
        Map<String, Boolean> userPrefs = preferences.getOrDefault(userId, new HashMap<>());
        for (String channel : priorityChannels) {
            boolean optedIn = userPrefs.getOrDefault(channel, false);
            if (urgent || optedIn) {
                allowed.add(channel);
            }
        }

        if (allowed.isEmpty()) {
            return "\"" + message + "\": SUPPRESSED (no channels allowed by preference, message was not urgent)";
        }

        for (String channel : allowed) {
            if (Boolean.TRUE.equals(simulatedAck.get(channel))) {
                return "\"" + message + "\": DELIVERED via " + channel;
            }
        }

        return "\"" + message + "\": UNDELIVERED (no channel among " + allowed + " confirmed delivery)";
    }
}
```

**python**

```python
class NotificationService:
    # A notification service: per-user, per-channel preferences gate which
    # channels an ordinary message may use, an urgent message bypasses that
    # gating entirely, and channels are tried in priority order, stopping at
    # the first one that genuinely confirms delivery.
    def __init__(self):
        self.preferences = {}  # userId -> {channel: optedIn}

    def set_preference(self, user_id, channel, opted_in):
        self.preferences.setdefault(user_id, {})[channel] = opted_in

    def send(self, user_id, message, priority_channels, urgent, simulated_ack):
        user_prefs = self.preferences.get(user_id, {})
        allowed = [
            channel for channel in priority_channels
            if urgent or user_prefs.get(channel, False)
        ]

        if not allowed:
            return f'"{message}": SUPPRESSED (no channels allowed by preference, message was not urgent)'

        for channel in allowed:
            if simulated_ack.get(channel):
                return f'"{message}": DELIVERED via {channel}'

        return f'"{message}": UNDELIVERED (no channel among {allowed} confirmed delivery)'


def main():
    service = NotificationService()
    service.set_preference("alice", "push", True)
    service.set_preference("alice", "sms", True)
    service.set_preference("alice", "email", False)

    priority = ["push", "sms", "email"]

    # Notification 1: not urgent, push fails to confirm, falls through to sms
    ack1 = {"push": False, "sms": True, "email": True}
    print(service.send("alice", "Your order shipped", priority, False, ack1))

    # Notification 2: urgent, bypasses alice's own email opt-out, push and sms fail, email confirms
    ack2 = {"push": False, "sms": False, "email": True}
    print(service.send("alice", "Security alert: new login", priority, True, ack2))

    # Notification 3: not urgent, only email offered, but alice has opted out and it is not urgent
    ack3 = {"email": True}
    print(service.send("alice", "Weekly newsletter", ["email"], False, ack3))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <unordered_map>
using namespace std;

// A notification service: per-user, per-channel preferences gate which
// channels an ordinary message may use, an urgent message bypasses that
// gating entirely, and channels are tried in priority order, stopping at
// the first one that genuinely confirms delivery.
class NotificationService {
public:
    void setPreference(const string& userId, const string& channel, bool optedIn) {
        preferences[userId][channel] = optedIn;
    }

    string send(const string& userId, const string& message, const vector<string>& priorityChannels,
                bool urgent, const map<string, bool>& simulatedAck) {
        vector<string> allowed;
        auto userPrefsIt = preferences.find(userId);
        for (const auto& channel : priorityChannels) {
            bool optedIn = false;
            if (userPrefsIt != preferences.end()) {
                auto chIt = userPrefsIt->second.find(channel);
                if (chIt != userPrefsIt->second.end()) optedIn = chIt->second;
            }
            if (urgent || optedIn) {
                allowed.push_back(channel);
            }
        }

        if (allowed.empty()) {
            return "\"" + message + "\": SUPPRESSED (no channels allowed by preference, message was not urgent)";
        }

        for (const auto& channel : allowed) {
            auto ackIt = simulatedAck.find(channel);
            if (ackIt != simulatedAck.end() && ackIt->second) {
                return "\"" + message + "\": DELIVERED via " + channel;
            }
        }

        return "\"" + message + "\": UNDELIVERED (no channel among " + joinChannels(allowed) + " confirmed delivery)";
    }

private:
    unordered_map<string, unordered_map<string, bool>> preferences;

    static string joinChannels(const vector<string>& channels) {
        string result = "[";
        for (size_t i = 0; i < channels.size(); i++) {
            result += channels[i];
            if (i + 1 < channels.size()) result += ", ";
        }
        result += "]";
        return result;
    }
};

int main() {
    NotificationService service;
    service.setPreference("alice", "push", true);
    service.setPreference("alice", "sms", true);
    service.setPreference("alice", "email", false);

    vector<string> priority = {"push", "sms", "email"};

    // Notification 1: not urgent, push fails to confirm, falls through to sms
    map<string, bool> ack1 = {{"push", false}, {"sms", true}, {"email", true}};
    cout << service.send("alice", "Your order shipped", priority, false, ack1) << endl;

    // Notification 2: urgent, bypasses alice's own email opt-out, push and sms fail, email confirms
    map<string, bool> ack2 = {{"push", false}, {"sms", false}, {"email", true}};
    cout << service.send("alice", "Security alert: new login", priority, true, ack2) << endl;

    // Notification 3: not urgent, only email offered, but alice has opted out and it is not urgent
    map<string, bool> ack3 = {{"email", true}};
    cout << service.send("alice", "Weekly newsletter", {"email"}, false, ack3) << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: per-user per-channel preference gating with an urgency bypass, paired with channel fallback that stops at the first confirmed delivery.
- Capacity: a large platform triggering millions of notification events a day, with urgent notifications needing their first delivery attempt within a few seconds.
- The core techniques: preference gating with an urgency bypass and channel fallback, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a small, read-heavy, cacheable preference store alongside a durable, append-heavy delivery attempt log.
- End-to-end workflows: a normal preference-filtered fallback flow and an urgent bypass flow, both traced as sequence diagrams.
- Consistency: reasonably fresh preference reads on the hot path, paired with an eventually consistent delivery attempt log used only for audit and analytics.
- Trade-offs: preference gating with an urgency bypass versus always sending through every channel versus strict preference respect with no bypass, compared directly on user trust and reach for critical events.
