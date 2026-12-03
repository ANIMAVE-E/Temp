# Design Slack

*High Level Design Interview Practice › Real-Time Communication*

Difficulty: **Hard** · Asked: **High** · Companies: Slack, Microsoft, Atlassian · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-slack

## 1. Problem Statement

WhatsApp is built around a private conversation between two people, or a small group. Slack is built around something structurally different: a **persistent, searchable team workspace** organized into channels, where messages are not fleeting but form a durable record the whole team can search through months later. A message posted to a busy channel needs to reach everyone currently online instantly, while someone who logs in the next morning needs to catch up cleanly from wherever they left off, and anyone at all needs to be able to search across the entire history of every channel they belong to for a phrase they vaguely remember from three weeks ago.

We are going to design the core of a team messaging platform: workspaces containing channels, real-time message delivery to every connected device, a lightweight way to track what a user has and has not read, threaded replies, and full-text search across message history.

---

## 2. Functional Requirements

- **Post a message to a channel:** a user sends a message that becomes part of that channel's permanent history.
- **Real-time delivery:** every device currently connected and subscribed to a channel receives a new message instantly.
- **Catch-up sync:** a user reconnecting after being offline sees everything they missed, in order.
- **Track read state:** the system knows how much of a channel a user has read, without tracking every individual message's read status.
- **Thread a reply:** a message can have a threaded conversation of replies attached to it.
- **Search:** a user can search across message history in their workspace by keyword.

---

## 3. Non-Functional Requirements

- **Low message delivery latency:** a posted message should reach connected recipients within a fraction of a second.
- **Multi-device consistency:** the same user connected on desktop, mobile, and web should see a consistent unread state across all of them.
- **High availability:** message posting and delivery should stay up through partial infrastructure failures.
- **Durable message history:** once posted, a message must never be lost, since it is part of a searchable, permanent record.
- **Reasonably fresh search:** a newly posted message should become searchable within a short delay, not necessarily instantly.

| Requirement | Target |
|---|---|
| Message delivery latency (p99) | Under 300ms |
| Search index lag | Under 10 seconds |
| Availability | 99.95% |
| Read cursor consistency across devices | Under 1 second |

---

## 4. Clarifying Questions

- Should message history be end-to-end encrypted, or is server-side readability an actual requirement for search and compliance?
- How many members can a single channel realistically have, and does that change the delivery strategy?
- Is search limited to the current workspace, or does it need to span multiple workspaces a user belongs to?
- Should read state be tracked per channel only, or also per thread separately?
- Are direct messages between two users in scope, in addition to channels, or is this design limited to channels?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- **Messages are not end-to-end encrypted**, a deliberate and explicit design choice, discussed in depth in the security section, since full-text search, compliance retention, and admin visibility are genuine product requirements for a workplace tool, unlike a purely personal messaging app.
- Read state is tracked as a single last-read watermark per user per channel, not a per-message read receipt.
- A channel can have thousands of members, and delivery needs to scale to that without treating every channel as a special case.
- Direct messages are modeled as a channel with exactly two members, reusing the same channel and message machinery rather than a separate system.
- Search covers the current workspace only for this design; cross-workspace search is noted as a future extension.

---

## 6. Capacity Estimation

### 6.1 Traffic Estimates

Suppose a workspace platform has **5 million daily active users** across all workspaces, each posting a modest average of 20 messages a day and reading roughly 10 times that many. That is 5,000,000 times 20, or **100 million messages posted per day**, averaging 100,000,000 divided by 86,400, about **1,150 writes per second**. Reads, at roughly 10 times that, land around **11,500 reads per second on average**, spiking well higher during business hours across time zones.

![A split showing roughly 90 percent of traffic being message and search reads and 10 percent being new message writes](../images/design-slack/1785207907836-525050624.png)

### 6.2 Search Index Growth

At 100 million messages a day, even a modest average message length of 100 bytes means roughly 100,000,000 times 100 bytes, or **about 10GB of new raw message text every day** that eventually needs to be indexed for search, which is why search indexing is treated as its own scalable, asynchronous pipeline rather than something computed inline with posting.

| Metric | Estimate |
|---|---|
| Daily active users | 5 million |
| Daily messages posted | 100 million |
| Average write rate | ~1,150/sec |
| Average read rate | ~11,500/sec |
| New raw text indexed per day | ~10GB |

---

## 7. High-Level Architecture

A posted message takes two paths at once: it is persisted and immediately published to a real-time pub-sub layer so every currently connected, subscribed device gets it within milliseconds, and separately it is queued for asynchronous indexing so it becomes searchable a few seconds later. These two paths deliberately do not block each other.

![A diagram showing a posted message taking two paths at once: persisted and published for instant real-time delivery, while separately queued for asynchronous search indexing](../images/design-slack/1785207910027-558010019.png)

Splitting the service layer by responsibility shows how posting, searching, and read-cursor tracking are genuinely separate concerns.

![A microservices diagram showing an API gateway routing to a message service, a search service, and a read cursor service, with the message service publishing to a pub sub layer and a thread service handling replies](../images/design-slack/1785207913368-222064756.png)

The real-time delivery mechanism itself deserves a close look, since it is what makes this feel instant rather than like a polling-based inbox.

![A zoomed-in diagram of channel pub sub delivery: a new message looks up every connected session subscribed to that channel and pushes to them in real time, while a disconnected member simply catches up later from persisted history](../images/design-slack/1785207918037-29821240.png)

---

## 8. Core Components

### 8.1 WebSocket Gateway

Holds the persistent connection to every online client device, and is the endpoint that actually pushes a new message to a browser or app the instant it is published.

### 8.2 Message Service

Accepts a new message, persists it durably, publishes it to the channel's pub-sub topic for real-time fan out, and enqueues it for asynchronous search indexing.

### 8.3 Channel Pub Sub Router

Tracks which connected sessions are subscribed to which channels and handles the actual real-time fan out of a new message to every one of them.

### 8.4 Read Cursor Service

Owns the lightweight, single-watermark read state per user per channel, letting any of a user's devices compute an unread count without per-message bookkeeping.

### 8.5 Search Indexer and Search Service

The indexer asynchronously builds an inverted index over message content; the search service answers keyword queries against that index, entirely decoupled from the low-latency message-posting path.

---

## 9. API Design

- POST /api/channels/{id}/messages posts a new message to a channel.
- GET /api/channels/{id}/messages?since={cursor} fetches messages after a given point, used for catch-up sync.
- POST /api/channels/{id}/read advances the caller's read cursor for that channel.
- POST /api/messages/{id}/replies posts a threaded reply to an existing message.
- GET /api/search?q={query} searches message history in the caller's workspace.

> **Why a single read cursor instead of per-message read receipts**
> 
> WhatsApp needs per-message delivery and read receipts because a 1:1 or small group conversation is short enough that tracking every message's state individually is cheap and the sender genuinely wants to know "did they see THIS message." A busy Slack channel can have thousands of messages a day across thousands of members; tracking a read receipt per message per member would be an enormous amount of bookkeeping for a signal nobody actually needs at that granularity. A single last-read watermark per user per channel answers "how many unread messages do I have" just as well, at a small fraction of the storage and write cost.

---

## 10. Database Design

![A data model diagram showing a workspace containing channels, channels holding messages, messages optionally having replies, and users tracking a read cursor per channel](../images/design-slack/1785396014224-966543192.png)

The **Message** table's **parentMessageId** column supports threaded replies without a separate table, mirroring the same self-reference pattern used for comment threading elsewhere. **ReadCursor** is intentionally tiny, one row per user per channel holding just the last-read message id, not one row per message.

---

## 11. Data Modeling Decisions

The choice to model unread state as a **single watermark rather than per-message receipts** is the most consequential modeling decision in this system, and it is worth seeing side by side with the alternative.

![A comparison of per message read receipts versus a single last read cursor per user per channel, with the watermark approach being much lighter weight](../images/design-slack/1785207924200-897168693.png)

Messages and channels shard by **workspaceId**, since a query almost never needs to cross workspace boundaries, and this keeps a workspace's entire message history and search index colocated for fast access.

![A shard router splitting channels and messages by a hash of the workspace id](../images/design-slack/1785207928196-59577518.png)

---

## 12. High-Level Data Flow

### 12.1 Write Flow (Post a Message)

![A diagram showing a client posting a message, which is persisted and published to every connected subscriber of the channel](../images/design-slack/1785226987793-329943083.png)

### 12.2 Read Flow (Catch-Up Sync)

![A diagram showing a client fetching messages since its last read cursor, then advancing that cursor](../images/design-slack/1785226989740-25582173.png)

---

## 13. Detailed Workflows

![A worked example diagram: Alice posts a message in a shared channel, and Bob, connected on both desktop and mobile, receives it instantly on both devices](../images/design-slack/1785226991320-157002864.png)

**Alice** posts an update in the team's shared channel. The message service persists it and publishes it to the channel's pub-sub topic. **Bob**, who happens to have both his laptop and his phone connected at that moment, receives the message on both devices within a fraction of a second, since the pub-sub router fans out to every one of his active sessions, not just one. When Bob reads the message on his phone, his read cursor for that channel advances; the next time he glances at his laptop, its unread count for that channel has already caught up too, since the cursor lives server-side and is shared across every device he is connected from, not tracked independently per device.

The offline case matters just as much: if Bob had been fully disconnected when Alice posted, he simply fetches everything since his last cursor position the next time he opens the app, in the exact same order the messages were actually posted.

---

## 14. Caching Strategy

The most recent messages in an actively-viewed channel are cached, since a freshly opened channel almost always wants to show the latest handful of messages immediately. Read cursors, being tiny and frequently read, are also cached aggressively, since a per-device unread-count check happens far more often than a cursor actually advances.

---

## 15. Message Queues & Async Processing

Search indexing is the clearest asynchronous workload here: it deliberately runs a few seconds behind message posting, decoupled through a queue, so an indexing slowdown never adds latency to the actual act of sending a message.

![A diagram showing a new message flowing through an async indexing queue, being tokenized into inverted index entries, with search queries reading from that same index](../images/design-slack/1785207949067-77482111.png)

---

## 16. Load Balancing Strategy

![A load balancer distributing client connections across WebSocket gateway instances](../images/design-slack/1785207957440-194781526.png)

WebSocket connections are inherently **sticky** for their lifetime (a persistent connection stays on the gateway instance it was established with), so load balancing here is really about evenly distributing new connections across gateway instances, not about routing individual requests.

---

## 17. Scaling Strategy

![A flowchart showing gateway instances being added when connected sessions per instance exceed capacity](../images/design-slack/1785207968422-972578845.png)

Gateway instances scale off concurrent connection count, since that is the resource that actually constrains a single instance, more so than raw message throughput. The search indexing pipeline scales independently off queue depth, the same pattern used for other bursty async workloads in this course.

---

## 18. Database Scaling

Sharding by workspaceId, as discussed, keeps a given workspace's data together, with read replicas absorbing the heavy read volume from message history fetches and catch-up syncs.

---

## 19. Consistency & Availability

![A diagram showing the choice of availability plus eventual consistency for delivery and search, since a message visible a moment late or a search index a few seconds behind is harmless](../images/design-slack/1785207979786-401737830.png)

Message delivery and search both lean toward availability with a small, bounded amount of eventual consistency. The one place needing real care is the **read cursor**: two devices racing to advance it should never leave a stale, backward-moving cursor in place, so cursor updates need a simple last-writer-wins-by-timestamp rule at minimum, ensuring the cursor only ever moves forward.

---

## 20. Reliability & Fault Tolerance

![A primary gateway instance with a standby instance, failing over if the primary goes down](../images/design-slack/1785207996351-143793333.png)

If a gateway instance fails, every connection it was holding drops and reconnects to another instance, catching up via the same read-cursor-based sync mechanism used for any offline period, so a gateway failure looks identical to a brief network blip from the client's perspective.

---

## 21. Security Considerations

![A diagram showing the deliberate choice of server-side readable, encrypted at rest and in transit messages rather than end to end encryption, since search, compliance, and admin visibility are core requirements for a workplace tool](../images/design-slack/1785208013204-993061094.png)

This is the most important security-adjacent design decision in the whole system, and it is worth stating plainly: **messages here are not end-to-end encrypted**. They are encrypted in transit and at rest, and access is protected by standard authentication and per-workspace authorization, but the server itself can read message content, because full-text search, legal compliance retention, and administrator visibility are genuine, load-bearing product requirements for a workplace communication tool, not afterthoughts. This is a direct, deliberate inversion of WhatsApp's end-to-end encrypted design, driven entirely by a different product context.

---

## 22. Monitoring & Observability

The signals worth watching most closely are **message delivery latency** from post to real-time push, **search index lag** (how far behind the indexing pipeline has fallen), and **gateway connection count and churn rate**, since a sudden spike in reconnections often signals an underlying gateway or network issue before it shows up anywhere else.

---

## 23. Bottlenecks & Single Points of Failure

![A map of two bottlenecks: a very large channel with thousands of connected members, fixed by fanning out through a dedicated pub sub layer rather than the message service itself, and search indexing falling behind during a burst of messages, fixed by autoscaling indexing workers off queue depth](../images/design-slack/1785208026220-535894292.png)

A company-wide announcement channel with tens of thousands of simultaneously connected members is the clearest fan-out bottleneck, which is exactly why fan out is handled by a dedicated pub-sub layer rather than looping over subscribers inside the message service itself.

---

## 24. Trade-Offs

The single-watermark read cursor model (section 11) trades away per-message read visibility (you cannot know exactly which teammates have seen a specific message) for a dramatically simpler and cheaper unread-tracking system, the right trade for a busy team channel where that fine-grained signal is rarely needed. The choice not to end-to-end encrypt (section 21) trades away the strongest possible privacy guarantee for search, compliance, and administrative capabilities that are genuine requirements in a workplace context, an explicit product trade rather than an oversight.

---

## 25. Cost Optimization

![A cost breakdown showing message history storage growing with every workspace, and search indexing compute scaling with message volume](../images/design-slack/1785208034207-78535556.png)

Message history storage grows without bound as workspaces accumulate history, making tiered storage for very old, rarely-searched history a natural cost lever, similar to the pattern used for other content-heavy systems in this course.

---

## 26. Edge Cases

- A user connected on three devices simultaneously advances their read cursor from two of them at nearly the same moment, requiring the cursor update to be resolved so it only ever moves forward, never backward.
- A message is posted to a channel with zero currently connected members, which should still persist and index normally, just with no real-time fan out to anyone.
- A threaded reply is posted to a message that itself has since been deleted, requiring a defined behavior rather than an undefined error.
- Search indexing falls behind during a sudden burst of messages, meaning a very recently posted message is briefly not yet searchable, which is an accepted, bounded staleness rather than a bug.

---

## 27. Production Considerations

![A canary deployment flowchart routing a small percentage of traffic to a new version before a full rollout](../images/design-slack/1785208046207-312273732.png)

Gateway deployments are especially sensitive, since rolling out a new version drops every connection on the instances being upgraded; a canary rollout combined with graceful connection draining (letting existing connections finish naturally rather than dropping abruptly) minimizes user-visible disruption.

---

## 28. Future Improvements

- Cross-workspace search for users who belong to multiple workspaces.
- Per-thread read cursors, in addition to per-channel, for busy threads that deserve their own unread tracking.
- Message editing and deletion with a clear, auditable history, layered on top of the existing append-oriented model.
- Rich integrations and bot webhooks that can post messages into channels programmatically.

---

## 29. Follow-Up Questions

- How would you extend the read cursor model to support per-thread unread tracking without losing its simplicity?
- How would you handle search relevance ranking as message volume grows into the billions across a large workspace?
- What changes if channels needed to support message editing and deletion with a full audit trail?
- How would you design cross-workspace search for a user who belongs to many different workspaces?

---

## 30. Final Architecture Diagram

Pulling every piece together: multi-device clients connect through a load-balanced WebSocket gateway; posted messages are persisted, published through a pub-sub layer for instant delivery to every connected session, and asynchronously indexed for search; read cursors track unread state per user per channel across every device; and monitoring watches the whole thing end to end.

![A final, complete architecture diagram showing multi device clients, global DNS, load balancing, a WebSocket gateway, a message service, a pub sub layer, a search indexing pipeline, a read cursor service, and monitoring](../images/design-slack/1785208055821-735978622.png)

Thread replies and multi-device synchronization are worth one more close look each, since they are both distinctive to this kind of workspace platform.

![A diagram showing a top level channel message with a thread of replies attached, and an aggregated reply count shown in the channel view](../images/design-slack/1785208069446-558540820.png)

![A diagram showing the same user connected via desktop, mobile, and web sessions, with a read cursor update on any one device propagating to all of them](../images/design-slack/1785208079304-681694186.png)

---

## Complete Code Implementation

The following classes illustrate the core mechanisms discussed above: channel pub-sub fan out, the read cursor watermark model, and a simplified search indexer.

**java**

```java
import java.util.*;

// Tracks which sessions are subscribed to which channels and fans out a
// new message to every currently connected subscriber in real time.
public class ChannelPubSubRouter {
    private final Map<String, Set<String>> channelToSessions = new HashMap<>(); // channelId -> connected session ids

    public void subscribe(String channelId, String sessionId) {
        channelToSessions.computeIfAbsent(channelId, k -> new HashSet<>()).add(sessionId); // register a subscriber
    }

    public void unsubscribe(String channelId, String sessionId) {
        Set<String> sessions = channelToSessions.get(channelId); // look up subscribers
        if (sessions != null) sessions.remove(sessionId);          // drop this session if present
    }

    public Set<String> publish(String channelId, String messageId, GatewayClient gateway) {
        Set<String> sessions = channelToSessions.getOrDefault(channelId, Collections.emptySet()); // who is listening
        for (String sessionId : sessions) {                                                          // push to each
            gateway.push(sessionId, messageId);
        }
        return sessions; // hand back who received it, for logging or testing
    }

    public interface GatewayClient {
        void push(String sessionId, String messageId);
    }
}
```

**python**

```python
# Tracks which sessions are subscribed to which channels and fans out a
# new message to every currently connected subscriber in real time.
class ChannelPubSubRouter:
    def __init__(self):
        self.channel_to_sessions = {}  # channelId -> connected session ids

    def subscribe(self, channel_id, session_id):
        self.channel_to_sessions.setdefault(channel_id, set()).add(session_id)  # register a subscriber

    def unsubscribe(self, channel_id, session_id):
        sessions = self.channel_to_sessions.get(channel_id)  # look up subscribers
        if sessions is not None:
            sessions.discard(session_id)  # drop this session if present

    def publish(self, channel_id, message_id, gateway_push):
        sessions = self.channel_to_sessions.get(channel_id, set())  # who is listening
        for session_id in sessions:                                    # push to each
            gateway_push(session_id, message_id)
        return sessions  # hand back who received it, for logging or testing
```

**cpp**

```cpp
#include <string>
#include <map>
#include <set>
#include <functional>
using namespace std;

// Tracks which sessions are subscribed to which channels and fans out a
// new message to every currently connected subscriber in real time.
class ChannelPubSubRouter {
    map<string, set<string>> channelToSessions; // channelId -> connected session ids

public:
    void subscribe(string channelId, string sessionId) {
        channelToSessions[channelId].insert(sessionId); // register a subscriber
    }

    void unsubscribe(string channelId, string sessionId) {
        auto it = channelToSessions.find(channelId); // look up subscribers
        if (it != channelToSessions.end()) it->second.erase(sessionId); // drop this session if present
    }

    set<string> publish(string channelId, string messageId, function<void(string, string)> gatewayPush) {
        set<string> sessions = channelToSessions.count(channelId) ? channelToSessions[channelId] : set<string>(); // who is listening
        for (auto& sessionId : sessions) {                                                                          // push to each
            gatewayPush(sessionId, messageId);
        }
        return sessions; // hand back who received it, for logging or testing
    }
};
```

The read cursor service implementing the single-watermark unread model:

**java**

```java
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

// Tracks a single last-read watermark per user per channel, letting any of
// a user's devices compute an unread count without per-message bookkeeping.
public class ReadCursorService {
    private final Map<String, Integer> cursors = new ConcurrentHashMap<>(); // "userId|channelId" -> last read sequence number

    public void advanceCursor(String userId, String channelId, int upToSequenceNumber) {
        String key = userId + "|" + channelId;                       // composite key for this user and channel
        cursors.merge(key, upToSequenceNumber, Math::max);              // only ever move the cursor forward, never backward
    }

    public int getCursor(String userId, String channelId) {
        return cursors.getOrDefault(userId + "|" + channelId, 0);      // 0 means nothing read yet
    }

    public int unreadCount(String userId, String channelId, int latestSequenceNumberInChannel) {
        int lastRead = getCursor(userId, channelId);                    // where this user last left off
        return Math.max(0, latestSequenceNumberInChannel-lastRead);      // everything after that is unread
    }
}
```

**python**

```python
# Tracks a single last-read watermark per user per channel, letting any of
# a user's devices compute an unread count without per-message bookkeeping.
class ReadCursorService:
    def __init__(self):
        self.cursors = {}  # "userId|channelId" -> last read sequence number

    def advance_cursor(self, user_id, channel_id, up_to_sequence_number):
        key = f"{user_id}|{channel_id}"  # composite key for this user and channel
        current = self.cursors.get(key, 0)  # existing cursor, if any
        self.cursors[key] = max(current, up_to_sequence_number)  # only ever move the cursor forward, never backward

    def get_cursor(self, user_id, channel_id):
        return self.cursors.get(f"{user_id}|{channel_id}", 0)  # 0 means nothing read yet

    def unread_count(self, user_id, channel_id, latest_sequence_number_in_channel):
        last_read = self.get_cursor(user_id, channel_id)  # where this user last left off
        return max(0, latest_sequence_number_in_channel-last_read)  # everything after that is unread
```

**cpp**

```cpp
#include <string>
#include <map>
#include <algorithm>
using namespace std;

// Tracks a single last-read watermark per user per channel, letting any of
// a user's devices compute an unread count without per-message bookkeeping.
class ReadCursorService {
    map<string, int> cursors; // "userId|channelId" -> last read sequence number

public:
    void advanceCursor(string userId, string channelId, int upToSequenceNumber) {
        string key = userId + "|" + channelId;                              // composite key for this user and channel
        cursors[key] = max(cursors.count(key) ? cursors[key] : 0, upToSequenceNumber); // only ever move forward
    }

    int getCursor(string userId, string channelId) {
        string key = userId + "|" + channelId;
        return cursors.count(key) ? cursors[key] : 0; // 0 means nothing read yet
    }

    int unreadCount(string userId, string channelId, int latestSequenceNumberInChannel) {
        int lastRead = getCursor(userId, channelId);              // where this user last left off
        return max(0, latestSequenceNumberInChannel-lastRead);      // everything after that is unread
    }
};
```

A simplified search indexer building an inverted index over message content:

**java**

```java
import java.util.*;

// A simplified inverted index: maps each word to the set of message ids
// containing it, letting a keyword search find matching messages quickly.
public class SearchIndexer {
    private final Map<String, Set<String>> invertedIndex = new HashMap<>(); // word -> message ids containing it

    public void indexMessage(String messageId, String text) {
        for (String word : tokenize(text)) {                                  // split into searchable terms
            invertedIndex.computeIfAbsent(word, k -> new HashSet<>()).add(messageId); // record this message under the word
        }
    }

    public Set<String> search(String query) {
        Set<String> results = null;                                            // accumulator, null means not started
        for (String word : tokenize(query)) {                                     // every query term must match
            Set<String> matches = invertedIndex.getOrDefault(word, Collections.emptySet());
            if (results == null) {
                results = new HashSet<>(matches);                                    // first term seeds the result set
            } else {
                results.retainAll(matches);                                            // intersect with subsequent terms
            }
        }
        return results == null ? Collections.emptySet() : results; // messages containing every query term
    }

    private List<String> tokenize(String text) {
        List<String> words = new ArrayList<>();                        // collected lowercase words
        for (String raw : text.toLowerCase().split("\\s+")) {           // split on whitespace
            if (!raw.isEmpty()) words.add(raw);                            // skip empty fragments
        }
        return words; // simplified tokenization, a real system would strip punctuation and stem words too
    }
}
```

**cpp**

```cpp
#include <algorithm>
#include <iterator>
#include <map>
#include <set>
#include <sstream>
#include <string>
#include <vector>

// A simplified inverted index: maps each word to the set of message ids
// containing it, letting a keyword search find matching messages quickly.
class SearchIndexer {
public:
    void indexMessage(const std::string& messageId, const std::string& text) {
        for (auto& word : tokenize(text))                                     // split into searchable terms
            invertedIndex_[word].insert(messageId);                              // record this message under the word
    }

    std::set<std::string> search(const std::string& query) {
        std::set<std::string> results;
        bool started = false;                                                 // accumulator started flag
        for (auto& word : tokenize(query)) {                                      // every query term must match
            auto it = invertedIndex_.find(word);
            std::set<std::string> matches = it != invertedIndex_.end() ? it->second : std::set<std::string>();
            if (!started) {
                results = matches;                                                      // first term seeds the result set
                started = true;
            } else {
                std::set<std::string> intersected;
                std::set_intersection(results.begin(), results.end(), matches.begin(), matches.end(),
                                       std::inserter(intersected, intersected.begin()));
                results = intersected;                                                     // intersect with subsequent terms
            }
        }
        return results;   // messages containing every query term
    }

private:
    std::vector<std::string> tokenize(const std::string& text) {
        std::vector<std::string> words;                                    // collected lowercase words
        std::string lower = text;
        std::transform(lower.begin(), lower.end(), lower.begin(), ::tolower);
        std::istringstream iss(lower);
        std::string raw;
        while (iss >> raw) words.push_back(raw);                               // split on whitespace, skip empties
        return words;   // simplified tokenization, a real system would strip punctuation and stem words too
    }

    std::map<std::string, std::set<std::string>> invertedIndex_;   // word -> message ids containing it
};

```

**python**

```python
from typing import Dict, List, Optional, Set


# A simplified inverted index: maps each word to the set of message ids
# containing it, letting a keyword search find matching messages quickly.
class SearchIndexer:
    def __init__(self):
        self._inverted_index: Dict[str, Set[str]] = {}   # word -> message ids containing it

    def index_message(self, message_id: str, text: str) -> None:
        for word in self._tokenize(text):                                  # split into searchable terms
            self._inverted_index.setdefault(word, set()).add(message_id)       # record this message under the word

    def search(self, query: str) -> Set[str]:
        results: Optional[Set[str]] = None                                  # accumulator, None means not started
        for word in self._tokenize(query):                                     # every query term must match
            matches = self._inverted_index.get(word, set())
            if results is None:
                results = set(matches)                                            # first term seeds the result set
            else:
                results &= matches                                                   # intersect with subsequent terms
        return results if results is not None else set()                    # messages containing every query term

    def _tokenize(self, text: str) -> List[str]:
        words = []                                                       # collected lowercase words
        for raw in text.lower().split():                                    # split on whitespace
            if raw:
                words.append(raw)                                              # skip empty fragments
        return words   # simplified tokenization, a real system would strip punctuation and stem words too

```

---

## Deliverables Recap

This design covers channel-based real-time pub-sub delivery to every connected device, a lightweight single-watermark read cursor model in place of per-message receipts, an asynchronous search indexing pipeline decoupled from the message-posting path, threaded replies via a self-referencing message model, and an explicit, deliberate security trade-off (server-side readable messages, not end-to-end encrypted) justified by search, compliance, and admin visibility being genuine requirements for a workplace collaboration tool.
