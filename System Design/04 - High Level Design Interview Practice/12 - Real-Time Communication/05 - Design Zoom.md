# Design Zoom

*High Level Design Interview Practice › Real-Time Communication*

Difficulty: **Hard** · Asked: **Medium** · Companies: Zoom, Microsoft, Google · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-zoom

## 1. Problem Statement

Design the real-time video and audio conferencing system behind something like Zoom, where several people join the same call, see and hear each other live, and the whole experience keeps working reasonably well even when someone's home internet connection is having a bad day. This problem is a genuine departure from everything else in this category. WhatsApp, Slack, and even the live comment stream on a video are all fundamentally about moving discrete pieces of data, a message or a comment, from one place to another reliably. A video call is about moving a continuous stream of audio and video samples with almost no tolerance for delay, and a surprisingly high tolerance for occasionally losing a piece of it entirely.The single idea that shapes almost every decision in this design is that a video call has two completely separate jobs: figuring out who is talking to whom and how (signaling), and actually moving the audio and video bits between them fast (media transport). Keeping those two jobs on two entirely different paths, rather than treating a video call like one more kind of message to route, is what makes the rest of this design make sense.

---

## 2. Functional Requirements

Users need to be able to create and join a meeting, with multiple participants sending and receiving audio and video simultaneously. A participant should be able to share their screen instead of, or alongside, their camera. Meetings should support muting your own audio or video, and a host should be able to mute others. The active speaker, whoever is currently talking, should be visually highlighted for everyone. A meeting should optionally be recorded and made available afterward. A large meeting should support a webinar mode, one or a few presenters broadcasting to a large, mostly silent audience.

---

## 3. Non-Functional Requirements

Five qualities matter here, and a couple of them are close to the opposite of what mattered in the text-based systems earlier in this category.

![Ultra-low latency, loss tolerance, adaptiveness to bandwidth, scalability to large meetings, and secure media transport](../images/design-zoom/1785229440397-462391925.png)

Latency has to stay under roughly a hundred and fifty milliseconds one way or a conversation starts to feel unnatural, people talk over each other because they cannot tell if the other side has actually finished speaking. Loss tolerance is the sharpest reversal compared to a chat message: a dropped video frame is simply skipped and the next one is shown, retransmitting it would arrive too late to be useful anyway, so this system happily trades perfect delivery for staying current. Adaptiveness matters because real networks fluctuate constantly, and a participant's quality should degrade smoothly rather than freeze entirely when their bandwidth drops. Scalability has an unusually wide range here, an ordinary call has a handful of people, but a webinar can have thousands of silent viewers watching one presenter, and those are almost different problems architecturally. And media has to be encrypted in transit the whole way, since a video call is about as sensitive a data stream as a platform carries.

---

## 4. Clarifying Questions

- What is the realistic maximum participant count, a small team call, or a large webinar with thousands of viewers?
- Is recording a required feature, and if so, does it need to be a per-participant recording or one mixed-down file?
- Is end-to-end encryption, where even the server cannot see raw media, a hard requirement, or is server-side visibility for features like transcription acceptable?
- Should the system support dialing in from a regular phone line alongside app-based participants?
- Is screen sharing expected to run at the same latency and frame rate targets as camera video, or is some extra lag acceptable there?

---

## 5. Assumptions & Constraints

This design uses a Selective Forwarding Unit architecture rather than a full mesh or a Multipoint Control Unit, for reasons worked through in detail in section 24. Media travels over UDP using RTP, encrypted as SRTP, since UDP's willingness to drop rather than retransmit is exactly what low-latency media transport wants. A TURN relay is assumed as a fallback path for participants behind especially restrictive NATs or firewalls, where a direct connection to the SFU cannot be established. Recording, when enabled, captures server-side at the SFU rather than stitching together each participant's local recording. Phone dial-in is treated as a gateway that translates a phone call into the same RTP stream everything else uses, not a fundamentally different path.

---

## 6. Capacity Estimation

At peak, the platform might be handling a million concurrent calls. The overwhelming majority of those are small, four to six participants, which is the shape this design optimizes for by default. The outlier case, a large webinar with one or a few presenters and up to ten thousand viewers, is architecturally different enough that it gets its own topology in section 17 rather than being treated as just a bigger version of an ordinary call. Bandwidth-wise, a single participant sending HD video costs roughly one and a half megabits per second, and that number, multiplied across every participant in a call and then across every simultaneous call on the platform, is what actually drives infrastructure cost, examined further in section 25.

![A million concurrent calls at peak, a typical call size of four to six participants, a large webinar reaching up to ten thousand viewers, and roughly 1.5 megabits per second per participant for HD video](../images/design-zoom/1785229442132-922581258.png)

---

## 7. High-Level Architecture

Two paths run in parallel and almost never talk to each other directly. The signaling path is a fairly ordinary WebSocket-based service: it tells a joining client which SFU instance is hosting their meeting, and relays the SDP offers, answers, and ICE candidates each client needs to establish its actual media connection. Once that handshake finishes, the signaling server steps out of the way entirely, and every subsequent audio and video packet flows directly between the client and the SFU, never through the signaling server at all. The SFU is the one place actually doing work on the media itself: each participant uploads their audio and video exactly once, and the SFU selectively forwards those streams to whichever other participants need them, at whatever quality level fits each recipient's bandwidth.

![Clients negotiate the call over a signaling server, then send and receive media directly with an SFU cluster, falling back to a TURN relay when a direct connection cannot be established, with an async recording pipeline and a stateless meeting metadata API on the side](../images/design-zoom/1785229443798-543843516.png)

### 7.1 Mesh, SFU, or MCU

This is the single most important architectural fork in the whole problem, and it is worth seeing all three options side by side before committing to one.

![A full mesh has every client connect to every other client directly and its upload cost grows with each new participant; an SFU has every client upload once while the server selectively forwards; an MCU has the server decode and mix every stream into one combined stream](../images/design-zoom/1785229445671-360288528.png)

A full mesh is the simplest option conceptually and needs no media server at all, but a client's upload cost grows with every additional participant, since it has to send its own stream separately to each one, which makes it fall apart past a handful of people. An MCU keeps client bandwidth low no matter how large the call gets, since the server does all the mixing, but that mixing means the server has to decode and re-encode every single stream, a heavy, expensive compute cost per call. The SFU sits in between: a client uploads exactly once regardless of how many people are in the call, and the server does comparatively cheap work, forwarding packets rather than decoding and re-encoding them, which is why it is the right default for the participant counts this system actually needs to support.

### 7.2 Simulcast Forwarding

An SFU's forwarding decision is not all-or-nothing. Each client actually uploads several quality versions of its own video at once, called simulcast layers, and the SFU picks which layer to forward to each individual recipient based on that recipient's own available bandwidth.

![Alice uploads low, medium, and high quality layers once; the SFU forwards the high layer to Bob, who has bandwidth to spare, and only the low layer to Carol, who does not](../images/design-zoom/1785229447523-443006235.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Signaling Server | Negotiates call setup, relays SDP and ICE messages between clients | Someone has to help two clients agree on how to connect, before any media flows | Stateless once a call is established, scales like an ordinary service |
| SFU | Receives each participant's uploaded media and selectively forwards it to others | This is the actual media transport layer, the core of the whole system | One instance per meeting, cascaded for very large webinars |
| TURN Relay | Relays media for participants whose network blocks a direct connection | Some NATs and firewalls make a direct client to SFU connection impossible | Scales with how often direct connections fail, ideally a small fraction of traffic |
| Recording Service | Asynchronously captures and encodes a copy of a meeting's media | Recording should never add latency to the live call itself | Scales with concurrent recorded meetings, independent of live call scaling |
| Meeting API | Handles scheduling, joining, and participant metadata | A stateless, ordinary REST surface for everything that is not live media | Scales like any other stateless service |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /meetings | POST | Schedule a new meeting, returns a join link and meeting id |
| /meetings/:meetingId/join | POST | Request to join, returns which signaling server and SFU to connect to |
| /meetings/:meetingId/signal | WebSocket | Exchange SDP offers, answers, and ICE candidates to establish the media connection |
| /meetings/:meetingId/recordings | GET | List recordings available for a past meeting |

The actual audio and video never travels through any of these endpoints. Once the WebSocket signaling handshake completes, media flows directly over RTP between the client and the SFU, which is precisely why the signaling path and the media path are drawn as two separate lines in every diagram in this document.

---

## 10. Database Design

![Meeting, Participant, and Recording, with Meeting carrying the id of whichever SFU instance is currently hosting it](../images/design-zoom/1785229449685-533197480.png)

This schema is intentionally small, because almost nothing about a live call is durable data in the traditional sense. The one field worth calling out is assignedSfuId on Meeting, which is exactly what lets the signaling server tell a joining participant which SFU instance to connect to, and what makes SFU failover in section 20 possible to coordinate.

---

## 11. Data Modeling Decisions

Almost all of the interesting state during a call, who is currently speaking, who is subscribed to which simulcast layer, current packet loss per participant, lives in the SFU's own memory for the duration of the call and is never written to a database at all. The only durable records are meeting scheduling metadata, the participant roster, and, if recording was enabled, a pointer to where the recorded file ended up in object storage. This is a deliberately thin persistence layer, because trying to durably persist every moment of a live call's ephemeral state would add latency to the one path in this whole system that can least afford it.

---

## 12. High-Level Data Flow

### 12.1 Call Join Flow

![A joining client is told which SFU hosts the meeting, exchanges SDP and ICE candidates with it over signaling, and then sends and receives media directly with that SFU](../images/design-zoom/1785229451446-491177621.png)

### 12.2 Adaptive Quality Downgrade Flow

![A participant whose network is degrading is switched by the SFU from a high simulcast layer to a low one, trading quality for continuity instead of freezing](../images/design-zoom/1785229456359-650783220.png)

---

## 13. Detailed Workflows

The happy path is exactly the join flow above: a client connects, negotiates, and starts sending and receiving media within a couple of round trips. The workflow worth walking through separately is what happens when a direct connection cannot be established at all, which happens more often than it might seem, since plenty of home and corporate networks sit behind NATs or firewalls that block unsolicited inbound connections. The client and the SFU first try to connect directly using addresses learned from a STUN server. If that fails, both sides fall back to relaying every packet through a TURN server instead, which works reliably but costs an extra network hop and doubles the bandwidth that hop consumes, since the TURN server has to both receive and re-send everything.

![A direct connection attempt is tried first, since it has the lowest latency; only if that fails does the system fall back to relaying media through a TURN server](../images/design-zoom/1785229458165-177048917.png)

---

## 14. Caching Strategy

![Live audio and video is never cached, since it exists only for the instant it is shown; meeting metadata and the participant list cache normally, since they barely change during a call](../images/design-zoom/1785229459865-601535925.png)

It is worth being explicit about what caching does not apply to here, since that is a genuinely different answer than almost every other system in this document. There is no sense in which a video frame from three seconds ago is worth caching, it is simply gone. The only things worth caching at all are the boring, low-volume pieces: who is in the meeting, what the meeting's title is, whether recording is currently enabled.

---

## 15. Message Queues & Async Processing

![The SFU forwards a copy of the media asynchronously to a recording queue, which an encoder consumes and writes to durable storage, entirely decoupled from the live call](../images/design-zoom/1785396014223-453337828.png)

Recording is the one place in this design that genuinely benefits from an async queue, precisely because it is the one output that does not need to happen in real time at all, the recording only needs to exist sometime after the meeting ends, which frees it to run behind a queue without ever touching the latency-sensitive live path.

---

## 16. Load Balancing Strategy

![A participant joining an existing meeting is routed to whichever SFU instance is already hosting it; a brand-new meeting is assigned to the nearest healthy SFU instance](../images/design-zoom/1785229462878-572305196.png)

Like the document router in a collaborative editor, this is sticky rather than round robin, but for a different underlying reason: every participant in one meeting needs to be reachable through the same SFU instance so that instance can actually forward media between them, not because of any ordering guarantee.

---

## 17. Scaling Strategy

![Ordinary call volume scales by adding new SFU instances for new meetings; an unusually large webinar instead grows a cascaded, hierarchical layer of leaf SFUs beneath a root](../images/design-zoom/1785229464457-949366283.png)

An ordinary meeting comfortably fits on one SFU instance. A ten-thousand-person webinar does not, and forcing it onto a single instance would recreate exactly the kind of single-hot-shard problem discussed in the live comment system's design.

![A presenter's single upload reaches a root SFU, which forwards it to several leaf SFUs, each serving its own batch of viewers, rather than one SFU trying to serve all ten thousand directly](../images/design-zoom/1785229465969-36851813.png)

---

## 18. Database Scaling

Durable data here is small and low-volume, meeting metadata and participant rosters, so it does not need aggressive sharding the way the comment or message stores in other designs in this category do. Recording storage is the one part that grows meaningfully over time, and it scales the ordinary way object storage scales, sharded by meeting id across a distributed storage system, since recordings are large, immutable blobs with no need for complex querying.

---

## 19. Consistency & Availability

![What actually matters is audio and video staying in sync with each other, which is very noticeable when it drifts; whether every participant agrees on exact data barely matters, since a skipped frame here and there is invisible](../images/design-zoom/1785229467420-908848890.png)

Traditional data consistency barely applies to a live media stream in the first place, there is no shared ledger of frames that every participant needs to agree on. What actually matters, and what this design spends real engineering effort protecting, is audio-video synchronization within a single participant's stream, since even a small drift between the sound of someone talking and the movement of their lips is immediately, uncomfortably obvious to a viewer in a way that a dropped frame never is.

---

## 20. Reliability & Fault Tolerance

![When an SFU instance hosting a call crashes, the signaling server detects it and reassigns the meeting to a new instance, and participants briefly freeze while reconnecting](../images/design-zoom/1785396014226-11052915.png)

This is a harder failure to hide gracefully than most of the failovers elsewhere in this document, because unlike a document's content, which can be reconstructed exactly from an operation log, there is no way to replay the last few seconds of a dropped live video stream. The honest goal here is a brief, visible freeze followed by a fast reconnect, not a seamless, invisible recovery.

---

## 21. Security Considerations

![Media in transit is always encrypted with SRTP, with keys exchanged over DTLS; joining a meeting requires either the correct password or explicit admission from a waiting room](../images/design-zoom/1785229470659-279409037.png)

Beyond encrypting the media itself, meeting access control matters just as much in practice, since an unprotected meeting link being shared or guessed is a far more common real-world security failure than a cryptographic break, which is exactly why waiting rooms and meeting passwords are treated as first-class security features rather than an afterthought.

---

## 22. Monitoring & Observability

The metrics that matter most here map directly to what a participant actually experiences: packet loss percentage, jitter, and round-trip time, all measured per participant per call, since these three numbers together are a very good proxy for perceived call quality. A spike in TURN relay usage across many calls at once is also worth watching closely, since it can signal a network provider issue well before enough individual users complain about it.

---

## 23. Bottlenecks & Single Points of Failure

![One SFU instance hosting an unusually large meeting alone, heavy reliance on the TURN relay doubling bandwidth cost for restrictive networks, and a recording pipeline falling behind during very long or very large calls](../images/design-zoom/1785229472219-875103702.png)

Every one of these gets mitigated the same way bottlenecks were mitigated elsewhere in this category: split the hot thing further, whether that means cascading SFUs for a huge meeting, improving direct-connection success rates to reduce TURN reliance, or scaling the recording consumer pool independently of live call capacity.

---

## 24. Trade-Offs

The mesh, SFU, and MCU comparison from section 7.1 is worth putting into concrete numbers, since the right answer genuinely depends on expected call size.

| Topology | Client upload cost | Server compute cost | Where it breaks down |
|---|---|---|---|
| Full mesh | Grows with every additional participant | None, no media server needed | Past roughly four to six participants, upload bandwidth becomes unmanageable |
| SFU | Constant, one upload regardless of call size | Low, forwarding packets without decoding them | A single instance still needs cascading for extremely large webinars |
| MCU | Constant and low, one combined stream downloaded | High, decoding and re-encoding every participant's stream | Server compute cost scales directly with call size, expensive at scale |

> This is why an SFU is the right default for this system's actual participant counts from section 6: it avoids the mesh's collapse at small scale and the MCU's heavy compute bill at any scale, at the modest cost of needing simulcast to still adapt to each recipient's bandwidth individually.

---

## 25. Cost Optimization

Bandwidth is the dominant cost in this system, not compute, which flips the usual cost conversation. Minimizing TURN relay usage by improving direct connection success rates saves real money, since every relayed packet is paid for twice, once inbound to the relay and once outbound to its destination. Choosing an SFU over an MCU also saves substantially on compute, since forwarding packets is far cheaper than decoding and re-encoding every stream server-side. Recording storage costs are managed the ordinary way, tiering older recordings to cheaper, colder storage classes over time.

---

## 26. Edge Cases

- A participant's bandwidth degrades mid-call and needs to smoothly drop to a lower simulcast layer without an obvious quality cliff.
- A participant is behind a symmetric NAT that requires falling back to TURN relay immediately, with no working direct-connection option at all.
- A screen share needs a different quality treatment than camera video, typically higher resolution but a lower frame rate, since shared slides matter more for sharpness than motion smoothness.
- A very large webinar's single presenter has their upload become the one thing every viewer depends on, making that one stream's reliability disproportionately important.

---

## 27. Production Considerations

Deploying a new SFU version cannot simply restart the process, since that would silently drop every live call it is hosting; a drain approach is needed instead, letting existing calls finish naturally on the old version while new calls land on the updated one. Load testing an SFU deployment needs to simulate realistic packet loss and jitter conditions, not just clean network traffic, since a change that looks fine in a pristine lab network can behave very differently against the messy reality of real-world connections.

---

## 28. Future Improvements

End-to-end encryption, where even the SFU cannot see raw media content, is a natural next step for privacy-sensitive use cases, though it is genuinely harder here than in a text messaging system, since the SFU still needs some visibility into simulcast layer structure to make forwarding decisions, typically solved by encrypting the media payload while leaving just enough metadata unencrypted for routing. AI-driven noise suppression and virtual backgrounds are increasingly expected features, most efficiently run on-device rather than adding server-side compute load. Deeper webinar features, like moderated question queues, are a natural extension once the core large-audience broadcast topology from section 17 is solid.

---

## 29. Follow-Up Questions

- How would you support end-to-end encrypted media while still allowing the SFU to make per-recipient simulcast layer decisions?
- How would you extend this design to support a ten-thousand-person webinar cleanly, beyond the cascaded SFU sketch in section 17?
- How would you detect and gracefully recover from a participant's network degrading before they notice their own call quality has dropped?

---

## 30. Final Architecture Diagram

![The complete system: clients negotiate over signaling, exchange media directly with an SFU cluster or through a TURN relay fallback, feed an async recording pipeline, and are backed by a stateless meeting metadata API, all watched by monitoring](../images/design-zoom/1785229473773-920447147.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of the signaling relay and the SFU's simulcast layer selection logic, exactly as you would actually copy, compile and run it, demonstrating two participants being assigned the same SFU, one relaying a message to the other, and simulcast layer choices adapting to changing bandwidth.

**java**

```java
import java.util.*;
import java.util.concurrent.*;

public class Main {
    public static void main(String[] args) {
        SignalingServer signalingServer = new SignalingServer(); // the control plane

        WebSocketSession aliceSession = new WebSocketSession("alice");   // alice's signaling connection
        WebSocketSession bobSession = new WebSocketSession("bob");          // bob's signaling connection

        signalingServer.onParticipantConnect("meeting-1", "alice", aliceSession); // alice joins the meeting
        signalingServer.onParticipantConnect("meeting-1", "bob", bobSession);         // bob joins the same meeting

        SfuAssignment aliceAssignment = (SfuAssignment) aliceSession.getReceived().get(0); // what alice was told
        SfuAssignment bobAssignment = (SfuAssignment) bobSession.getReceived().get(0);         // what bob was told
        System.out.println("Alice assigned to: " + aliceAssignment.getSfuId());
        System.out.println("Bob assigned to: " + bobAssignment.getSfuId());
        System.out.println("Both participants share the same SFU: " + aliceAssignment.getSfuId().equals(bobAssignment.getSfuId()));

        // Alice sends an SDP offer to Bob, relayed untouched by the signaling server.
        signalingServer.relaySignalingMessage("alice", "bob", new SignalingMessage("offer", "v=0 o=alice ..."));
        System.out.println("Messages Bob received: " + bobSession.getReceived().size()); // the SFU assignment, plus the relayed offer
        System.out.println("Bob's latest message: " + bobSession.getReceived().get(bobSession.getReceived().size()-1));

        // Now demonstrate the SFU's simulcast layer decisions for a few different bandwidth estimates.
        SimulcastForwardingDecider decider = new SimulcastForwardingDecider();
        System.out.println("Layer for 2000 kbps: " + decider.chooseLayerFor(2000));  // plenty of bandwidth
        System.out.println("Layer for 700 kbps: " + decider.chooseLayerFor(700));      // moderate bandwidth
        System.out.println("Layer for 200 kbps: " + decider.chooseLayerFor(200));        // weak bandwidth

        SimulcastForwardingDecider.Layer stableLayer = decider.reevaluate("carol", 2100, SimulcastForwardingDecider.Layer.HIGH);
        System.out.println("Reevaluating a stable, still-strong connection stays at: " + stableLayer);

        SimulcastForwardingDecider.Layer downgradedLayer = decider.reevaluate("carol", 300, SimulcastForwardingDecider.Layer.HIGH);
        System.out.println("Reevaluating after bandwidth drops downgrades to: " + downgradedLayer);
    }
}

// A tiny stand in for a real WebSocket connection, capturing every message
// actually sent to it so this demo can verify delivery.
class WebSocketSession {
    private final String participantId;                       // whose connection this is
    private final List<Object> received = new ArrayList<>();     // every message delivered so far

    public WebSocketSession(String participantId) {
        this.participantId = participantId; // store id
    }

    public void send(Object message) {
        received.add(message); // record whatever was sent, whether an SfuAssignment or a SignalingMessage
    }

    public List<Object> getReceived() { return received; } // full delivery history getter
}

// One SDP offer, answer, or ICE candidate being relayed between two clients.
class SignalingMessage {
    private final String type;      // "offer", "answer", or "ice-candidate"
    private final String payload;      // the actual SDP or candidate content

    public SignalingMessage(String type, String payload) {
        this.type = type;           // store the message kind
        this.payload = payload;        // store the payload
    }

    @Override
    public String toString() { return type + ": " + payload; } // readable form for printing
}

// Tells a joining client which SFU instance to connect its media to.
class SfuAssignment {
    private final String sfuId; // which SFU instance was assigned

    public SfuAssignment(String sfuId) {
        this.sfuId = sfuId; // store the assignment
    }

    public String getSfuId() { return sfuId; } // sfu id getter

    @Override
    public String toString() { return "SfuAssignment(" + sfuId + ")"; } // readable form for printing
}

// Relays SDP offers, answers, and ICE candidates between two clients
// setting up a connection to the same SFU. The signaling server never
// touches the actual media, only the handshake messages that precede it.
class SignalingServer {
    private final Map<String, WebSocketSession> sessionsByParticipant = new ConcurrentHashMap<>(); // participantId -> their connection
    private final Map<String, String> assignedSfuByMeeting = new ConcurrentHashMap<>();                // meetingId -> chosen SFU

    public void onParticipantConnect(String meetingId, String participantId, WebSocketSession session) {
        sessionsByParticipant.put(participantId, session);                                     // remember this participant's connection
        String sfuId = assignedSfuByMeeting.computeIfAbsent(meetingId, id -> pickNearestHealthySfu()); // reuse the meeting's SFU if already chosen
        session.send(new SfuAssignment(sfuId)); // tell the client which SFU to connect to
    }

    // Relays an SDP offer or answer, or an ICE candidate, without inspecting its contents.
    public void relaySignalingMessage(String fromParticipantId, String toParticipantId, SignalingMessage message) {
        WebSocketSession target = sessionsByParticipant.get(toParticipantId); // the intended recipient's connection
        if (target != null) {
            target.send(message); // forward it, untouched
        }
    }

    private String pickNearestHealthySfu() {
        // In a real system, this consults a service registry and client region.
        return "sfu-instance-1";
    }
}

// Runs on the SFU: decides, per recipient, which simulcast layer of a
// sender's video to actually forward, based on that recipient's current
// bandwidth estimate.
class SimulcastForwardingDecider {
    enum Layer { LOW, MEDIUM, HIGH }

    // Chooses the highest layer that still fits comfortably within the
    // recipient's estimated available bandwidth, leaving headroom so a
    // small fluctuation does not immediately force another switch.
    public Layer chooseLayerFor(double recipientBandwidthKbps) {
        double safetyMargin = 0.8;                            // only use 80 percent of estimated bandwidth
        double usable = recipientBandwidthKbps * safetyMargin;   // the bandwidth this decision actually relies on
        if (usable >= 1500) return Layer.HIGH;                      // plenty of headroom, send the best layer
        if (usable >= 500) return Layer.MEDIUM;                       // moderate headroom, send the middle layer
        return Layer.LOW;                                                // limited headroom, send the safest layer
    }

    // Called whenever a recipient's bandwidth estimate changes meaningfully,
    // for example after packet loss or jitter measurements shift.
    public Layer reevaluate(String recipientId, double newBandwidthKbps, Layer currentLayer) {
        Layer target = chooseLayerFor(newBandwidthKbps); // what the new bandwidth estimate calls for
        if (target == currentLayer) {
            return currentLayer; // no change needed, avoid unnecessary layer switches
        }
        return target; // switch, the SFU will begin forwarding this layer instead
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <memory>
#include <string>
#include <vector>

// A message that can be either an SfuAssignment or a SignalingMessage, so a
// session's inbox can hold either kind, matching the Java Object-typed list.
struct InboxMessage {
    virtual std::string toString() const = 0;
    virtual ~InboxMessage() = default;
};

// One SDP offer, answer, or ICE candidate being relayed between two clients.
class SignalingMessage : public InboxMessage {
public:
    SignalingMessage(std::string type, std::string payload) : type_(std::move(type)), payload_(std::move(payload)) {}
    std::string toString() const override { return type_ + ": " + payload_; }

private:
    std::string type_;      // "offer", "answer", or "ice-candidate"
    std::string payload_;      // the actual SDP or candidate content
};

// Tells a joining client which SFU instance to connect its media to.
class SfuAssignment : public InboxMessage {
public:
    explicit SfuAssignment(std::string sfuId) : sfuId_(std::move(sfuId)) {}
    const std::string& getSfuId() const { return sfuId_; }
    std::string toString() const override { return "SfuAssignment(" + sfuId_ + ")"; }

private:
    std::string sfuId_;   // which SFU instance was assigned
};

// A tiny stand in for a real WebSocket connection, capturing every message
// actually sent to it so this demo can verify delivery.
class WebSocketSession {
public:
    explicit WebSocketSession(std::string participantId) : participantId_(std::move(participantId)) {}

    void send(std::shared_ptr<InboxMessage> message) {
        received_.push_back(message);   // record whatever was sent, whether an SfuAssignment or a SignalingMessage
    }
    const std::vector<std::shared_ptr<InboxMessage>>& getReceived() const { return received_; }

private:
    std::string participantId_;
    std::vector<std::shared_ptr<InboxMessage>> received_;
};

// Relays SDP offers, answers, and ICE candidates between two clients
// setting up a connection to the same SFU. The signaling server never
// touches the actual media, only the handshake messages that precede it.
class SignalingServer {
public:
    void onParticipantConnect(const std::string& meetingId, const std::string& participantId, WebSocketSession* session) {
        sessionsByParticipant_[participantId] = session;                    // remember this participant's connection
        if (assignedSfuByMeeting_.find(meetingId) == assignedSfuByMeeting_.end()) {   // reuse the meeting's SFU if already chosen
            assignedSfuByMeeting_[meetingId] = pickNearestHealthySfu();
        }
        session->send(std::make_shared<SfuAssignment>(assignedSfuByMeeting_[meetingId]));   // tell the client which SFU to connect to
    }

    // Relays an SDP offer or answer, or an ICE candidate, without inspecting its contents.
    void relaySignalingMessage(const std::string&, const std::string& toParticipantId, std::shared_ptr<SignalingMessage> message) {
        auto it = sessionsByParticipant_.find(toParticipantId);   // the intended recipient's connection
        if (it != sessionsByParticipant_.end()) {
            it->second->send(message);   // forward it, untouched
        }
    }

private:
    std::string pickNearestHealthySfu() {
        // In a real system, this consults a service registry and client region.
        return "sfu-instance-1";
    }

    std::map<std::string, WebSocketSession*> sessionsByParticipant_;
    std::map<std::string, std::string> assignedSfuByMeeting_;
};

enum class Layer { LOW, MEDIUM, HIGH };

std::string layerName(Layer l) {
    switch (l) { case Layer::LOW: return "LOW"; case Layer::MEDIUM: return "MEDIUM"; case Layer::HIGH: return "HIGH"; }
    return "?";
}

// Runs on the SFU: decides, per recipient, which simulcast layer of a
// sender's video to actually forward, based on that recipient's current
// bandwidth estimate.
class SimulcastForwardingDecider {
public:
    // Chooses the highest layer that still fits comfortably within the
    // recipient's estimated available bandwidth, leaving headroom so a
    // small fluctuation does not immediately force another switch.
    Layer chooseLayerFor(double recipientBandwidthKbps) {
        double safetyMargin = 0.8;                              // only use 80 percent of estimated bandwidth
        double usable = recipientBandwidthKbps * safetyMargin;     // the bandwidth this decision actually relies on
        if (usable >= 1500) return Layer::HIGH;                        // plenty of headroom, send the best layer
        if (usable >= 500) return Layer::MEDIUM;                         // moderate headroom, send the middle layer
        return Layer::LOW;                                                  // limited headroom, send the safest layer
    }

    // Called whenever a recipient's bandwidth estimate changes meaningfully,
    // for example after packet loss or jitter measurements shift.
    Layer reevaluate(const std::string&, double newBandwidthKbps, Layer currentLayer) {
        Layer target = chooseLayerFor(newBandwidthKbps);   // what the new bandwidth estimate calls for
        if (target == currentLayer) return currentLayer;      // no change needed, avoid unnecessary layer switches
        return target;                                            // switch, the SFU will begin forwarding this layer instead
    }
};

int main() {
    std::cout << std::boolalpha;
    SignalingServer signalingServer;   // the control plane

    WebSocketSession aliceSession("alice");   // alice's signaling connection
    WebSocketSession bobSession("bob");          // bob's signaling connection

    signalingServer.onParticipantConnect("meeting-1", "alice", &aliceSession);   // alice joins the meeting
    signalingServer.onParticipantConnect("meeting-1", "bob", &bobSession);          // bob joins the same meeting

    auto aliceAssignment = std::static_pointer_cast<SfuAssignment>(aliceSession.getReceived()[0]);   // what alice was told
    auto bobAssignment = std::static_pointer_cast<SfuAssignment>(bobSession.getReceived()[0]);          // what bob was told
    std::cout << "Alice assigned to: " << aliceAssignment->getSfuId() << "\n";
    std::cout << "Bob assigned to: " << bobAssignment->getSfuId() << "\n";
    std::cout << "Both participants share the same SFU: " << (aliceAssignment->getSfuId() == bobAssignment->getSfuId()) << "\n";

    // Alice sends an SDP offer to Bob, relayed untouched by the signaling server.
    signalingServer.relaySignalingMessage("alice", "bob", std::make_shared<SignalingMessage>("offer", "v=0 o=alice ..."));
    std::cout << "Messages Bob received: " << bobSession.getReceived().size() << "\n";   // the SFU assignment, plus the relayed offer
    std::cout << "Bob's latest message: " << bobSession.getReceived().back()->toString() << "\n";

    // Now demonstrate the SFU's simulcast layer decisions for a few different bandwidth estimates.
    SimulcastForwardingDecider decider;
    std::cout << "Layer for 2000 kbps: " << layerName(decider.chooseLayerFor(2000)) << "\n";   // plenty of bandwidth
    std::cout << "Layer for 700 kbps: " << layerName(decider.chooseLayerFor(700)) << "\n";        // moderate bandwidth
    std::cout << "Layer for 200 kbps: " << layerName(decider.chooseLayerFor(200)) << "\n";           // weak bandwidth

    Layer stableLayer = decider.reevaluate("carol", 2100, Layer::HIGH);
    std::cout << "Reevaluating a stable, still-strong connection stays at: " << layerName(stableLayer) << "\n";

    Layer downgradedLayer = decider.reevaluate("carol", 300, Layer::HIGH);
    std::cout << "Reevaluating after bandwidth drops downgrades to: " << layerName(downgradedLayer) << "\n";
    return 0;
}

```

**python**

```python
from enum import Enum
from typing import Dict, List, Union


# A tiny stand in for a real WebSocket connection, capturing every message
# actually sent to it so this demo can verify delivery.
class WebSocketSession:
    def __init__(self, participant_id: str):
        self._participant_id = participant_id
        self._received: List[object] = []

    def send(self, message: object) -> None:
        self._received.append(message)   # record whatever was sent, whether an SfuAssignment or a SignalingMessage

    def get_received(self) -> List[object]:
        return self._received


# One SDP offer, answer, or ICE candidate being relayed between two clients.
class SignalingMessage:
    def __init__(self, msg_type: str, payload: str):
        self._type = msg_type          # "offer", "answer", or "ice-candidate"
        self._payload = payload           # the actual SDP or candidate content

    def __str__(self) -> str:
        return f"{self._type}: {self._payload}"


# Tells a joining client which SFU instance to connect its media to.
class SfuAssignment:
    def __init__(self, sfu_id: str):
        self._sfu_id = sfu_id

    def get_sfu_id(self) -> str: return self._sfu_id

    def __str__(self) -> str:
        return f"SfuAssignment({self._sfu_id})"


# Relays SDP offers, answers, and ICE candidates between two clients
# setting up a connection to the same SFU. The signaling server never
# touches the actual media, only the handshake messages that precede it.
class SignalingServer:
    def __init__(self):
        self._sessions_by_participant: Dict[str, WebSocketSession] = {}
        self._assigned_sfu_by_meeting: Dict[str, str] = {}

    def on_participant_connect(self, meeting_id: str, participant_id: str, session: WebSocketSession) -> None:
        self._sessions_by_participant[participant_id] = session   # remember this participant's connection
        if meeting_id not in self._assigned_sfu_by_meeting:           # reuse the meeting's SFU if already chosen
            self._assigned_sfu_by_meeting[meeting_id] = self._pick_nearest_healthy_sfu()
        sfu_id = self._assigned_sfu_by_meeting[meeting_id]
        session.send(SfuAssignment(sfu_id))   # tell the client which SFU to connect to

    # Relays an SDP offer or answer, or an ICE candidate, without inspecting its contents.
    def relay_signaling_message(self, from_participant_id: str, to_participant_id: str, message: SignalingMessage) -> None:
        target = self._sessions_by_participant.get(to_participant_id)   # the intended recipient's connection
        if target is not None:
            target.send(message)   # forward it, untouched

    def _pick_nearest_healthy_sfu(self) -> str:
        # In a real system, this consults a service registry and client region.
        return "sfu-instance-1"


class Layer(Enum):
    LOW = "low"
    MEDIUM = "medium"
    HIGH = "high"


# Runs on the SFU: decides, per recipient, which simulcast layer of a
# sender's video to actually forward, based on that recipient's current
# bandwidth estimate.
class SimulcastForwardingDecider:
    # Chooses the highest layer that still fits comfortably within the
    # recipient's estimated available bandwidth, leaving headroom so a
    # small fluctuation does not immediately force another switch.
    def choose_layer_for(self, recipient_bandwidth_kbps: float) -> Layer:
        safety_margin = 0.8                            # only use 80 percent of estimated bandwidth
        usable = recipient_bandwidth_kbps * safety_margin   # the bandwidth this decision actually relies on
        if usable >= 1500:
            return Layer.HIGH        # plenty of headroom, send the best layer
        if usable >= 500:
            return Layer.MEDIUM      # moderate headroom, send the middle layer
        return Layer.LOW             # limited headroom, send the safest layer

    # Called whenever a recipient's bandwidth estimate changes meaningfully,
    # for example after packet loss or jitter measurements shift.
    def reevaluate(self, recipient_id: str, new_bandwidth_kbps: float, current_layer: Layer) -> Layer:
        target = self.choose_layer_for(new_bandwidth_kbps)   # what the new bandwidth estimate calls for
        if target == current_layer:
            return current_layer   # no change needed, avoid unnecessary layer switches
        return target   # switch, the SFU will begin forwarding this layer instead


if __name__ == "__main__":
    signaling_server = SignalingServer()   # the control plane

    alice_session = WebSocketSession("alice")   # alice's signaling connection
    bob_session = WebSocketSession("bob")          # bob's signaling connection

    signaling_server.on_participant_connect("meeting-1", "alice", alice_session)   # alice joins the meeting
    signaling_server.on_participant_connect("meeting-1", "bob", bob_session)          # bob joins the same meeting

    alice_assignment: SfuAssignment = alice_session.get_received()[0]   # what alice was told
    bob_assignment: SfuAssignment = bob_session.get_received()[0]          # what bob was told
    print(f"Alice assigned to: {alice_assignment.get_sfu_id()}")
    print(f"Bob assigned to: {bob_assignment.get_sfu_id()}")
    print(f"Both participants share the same SFU: {str(alice_assignment.get_sfu_id() == bob_assignment.get_sfu_id()).lower()}")

    # Alice sends an SDP offer to Bob, relayed untouched by the signaling server.
    signaling_server.relay_signaling_message("alice", "bob", SignalingMessage("offer", "v=0 o=alice ..."))
    print(f"Messages Bob received: {len(bob_session.get_received())}")   # the SFU assignment, plus the relayed offer
    print(f"Bob's latest message: {bob_session.get_received()[-1]}")

    # Now demonstrate the SFU's simulcast layer decisions for a few different bandwidth estimates.
    decider = SimulcastForwardingDecider()
    print(f"Layer for 2000 kbps: {decider.choose_layer_for(2000).name}")  # plenty of bandwidth
    print(f"Layer for 700 kbps: {decider.choose_layer_for(700).name}")      # moderate bandwidth
    print(f"Layer for 200 kbps: {decider.choose_layer_for(200).name}")        # weak bandwidth

    stable_layer = decider.reevaluate("carol", 2100, Layer.HIGH)
    print(f"Reevaluating a stable, still-strong connection stays at: {stable_layer.name}")

    downgraded_layer = decider.reevaluate("carol", 300, Layer.HIGH)
    print(f"Reevaluating after bandwidth drops downgrades to: {downgraded_layer.name}")

```

```java
import java.util.*;
import java.util.concurrent.*;

// A tiny stand in for a real WebSocket connection, capturing every message
// actually sent to it so this demo can verify delivery.
class WebSocketSession {
    private final String participantId;                       // whose connection this is
    private final List<Object> received = new ArrayList<>();     // every message delivered so far

    public WebSocketSession(String participantId) {
        this.participantId = participantId; // store id
    }

    public void send(Object message) {
        received.add(message); // record whatever was sent, whether an SfuAssignment or a SignalingMessage
    }

    public List<Object> getReceived() { return received; } // full delivery history getter
}

// One SDP offer, answer, or ICE candidate being relayed between two clients.
class SignalingMessage {
    private final String type;      // "offer", "answer", or "ice-candidate"
    private final String payload;      // the actual SDP or candidate content

    public SignalingMessage(String type, String payload) {
        this.type = type;           // store the message kind
        this.payload = payload;        // store the payload
    }

    @Override
    public String toString() { return type + ": " + payload; } // readable form for printing
}

// Tells a joining client which SFU instance to connect its media to.
class SfuAssignment {
    private final String sfuId; // which SFU instance was assigned

    public SfuAssignment(String sfuId) {
        this.sfuId = sfuId; // store the assignment
    }

    public String getSfuId() { return sfuId; } // sfu id getter

    @Override
    public String toString() { return "SfuAssignment(" + sfuId + ")"; } // readable form for printing
}

// Relays SDP offers, answers, and ICE candidates between two clients
// setting up a connection to the same SFU. The signaling server never
// touches the actual media, only the handshake messages that precede it.
class SignalingServer {
    private final Map<String, WebSocketSession> sessionsByParticipant = new ConcurrentHashMap<>(); // participantId -> their connection
    private final Map<String, String> assignedSfuByMeeting = new ConcurrentHashMap<>();                // meetingId -> chosen SFU

    public void onParticipantConnect(String meetingId, String participantId, WebSocketSession session) {
        sessionsByParticipant.put(participantId, session);                                     // remember this participant's connection
        String sfuId = assignedSfuByMeeting.computeIfAbsent(meetingId, id -> pickNearestHealthySfu()); // reuse the meeting's SFU if already chosen
        session.send(new SfuAssignment(sfuId)); // tell the client which SFU to connect to
    }

    // Relays an SDP offer or answer, or an ICE candidate, without inspecting its contents.
    public void relaySignalingMessage(String fromParticipantId, String toParticipantId, SignalingMessage message) {
        WebSocketSession target = sessionsByParticipant.get(toParticipantId); // the intended recipient's connection
        if (target != null) {
            target.send(message); // forward it, untouched
        }
    }

    private String pickNearestHealthySfu() {
        // In a real system, this consults a service registry and client region.
        return "sfu-instance-1";
    }
}

// Runs on the SFU: decides, per recipient, which simulcast layer of a
// sender's video to actually forward, based on that recipient's current
// bandwidth estimate.
class SimulcastForwardingDecider {
    enum Layer { LOW, MEDIUM, HIGH }

    // Chooses the highest layer that still fits comfortably within the
    // recipient's estimated available bandwidth, leaving headroom so a
    // small fluctuation does not immediately force another switch.
    public Layer chooseLayerFor(double recipientBandwidthKbps) {
        double safetyMargin = 0.8;                            // only use 80 percent of estimated bandwidth
        double usable = recipientBandwidthKbps * safetyMargin;   // the bandwidth this decision actually relies on
        if (usable >= 1500) return Layer.HIGH;                      // plenty of headroom, send the best layer
        if (usable >= 500) return Layer.MEDIUM;                       // moderate headroom, send the middle layer
        return Layer.LOW;                                                // limited headroom, send the safest layer
    }

    // Called whenever a recipient's bandwidth estimate changes meaningfully,
    // for example after packet loss or jitter measurements shift.
    public Layer reevaluate(String recipientId, double newBandwidthKbps, Layer currentLayer) {
        Layer target = chooseLayerFor(newBandwidthKbps); // what the new bandwidth estimate calls for
        if (target == currentLayer) {
            return currentLayer; // no change needed, avoid unnecessary layer switches
        }
        return target; // switch, the SFU will begin forwarding this layer instead
    }
}

public class Main {
    public static void main(String[] args) {
        SignalingServer signalingServer = new SignalingServer(); // the control plane

        WebSocketSession aliceSession = new WebSocketSession("alice");   // alice's signaling connection
        WebSocketSession bobSession = new WebSocketSession("bob");          // bob's signaling connection

        signalingServer.onParticipantConnect("meeting-1", "alice", aliceSession); // alice joins the meeting
        signalingServer.onParticipantConnect("meeting-1", "bob", bobSession);         // bob joins the same meeting

        SfuAssignment aliceAssignment = (SfuAssignment) aliceSession.getReceived().get(0); // what alice was told
        SfuAssignment bobAssignment = (SfuAssignment) bobSession.getReceived().get(0);         // what bob was told
        System.out.println("Alice assigned to: " + aliceAssignment.getSfuId());
        System.out.println("Bob assigned to: " + bobAssignment.getSfuId());
        System.out.println("Both participants share the same SFU: " + aliceAssignment.getSfuId().equals(bobAssignment.getSfuId()));

        // Alice sends an SDP offer to Bob, relayed untouched by the signaling server.
        signalingServer.relaySignalingMessage("alice", "bob", new SignalingMessage("offer", "v=0 o=alice ..."));
        System.out.println("Messages Bob received: " + bobSession.getReceived().size()); // the SFU assignment, plus the relayed offer
        System.out.println("Bob's latest message: " + bobSession.getReceived().get(bobSession.getReceived().size()-1));

        // Now demonstrate the SFU's simulcast layer decisions for a few different bandwidth estimates.
        SimulcastForwardingDecider decider = new SimulcastForwardingDecider();
        System.out.println("Layer for 2000 kbps: " + decider.chooseLayerFor(2000));  // plenty of bandwidth
        System.out.println("Layer for 700 kbps: " + decider.chooseLayerFor(700));      // moderate bandwidth
        System.out.println("Layer for 200 kbps: " + decider.chooseLayerFor(200));        // weak bandwidth

        SimulcastForwardingDecider.Layer stableLayer = decider.reevaluate("carol", 2100, SimulcastForwardingDecider.Layer.HIGH);
        System.out.println("Reevaluating a stable, still-strong connection stays at: " + stableLayer);

        SimulcastForwardingDecider.Layer downgradedLayer = decider.reevaluate("carol", 300, SimulcastForwardingDecider.Layer.HIGH);
        System.out.println("Reevaluating after bandwidth drops downgrades to: " + downgradedLayer);
    }
}
```

---

## Deliverables Recap

- Architecture: a signaling path and a media path that almost never intersect, an SFU that forwards rather than transcodes, and a TURN relay fallback for restrictive networks.
- Capacity: a million concurrent calls at peak, typical calls of four to six participants, webinars reaching up to ten thousand viewers, and roughly 1.5 megabits per second per HD participant.
- The core trade-off: mesh versus SFU versus MCU, compared directly on client upload cost, server compute cost, and where each one breaks down.
- Database: a deliberately thin schema, since almost all live-call state is ephemeral and lives only in the SFU's memory for the duration of a call.
- End-to-end workflows: the call join handshake and adaptive simulcast downgrade under degrading bandwidth, both traced as sequence diagrams.
- Consistency: what matters is audio-video sync within one stream, not agreement across participants on exact data, a genuinely different notion of correctness than every other system in this category.
- Production considerations: connection-draining SFU deployments and load testing against realistic packet loss and jitter, not clean lab conditions.
