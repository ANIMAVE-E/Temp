# Design Ad Click Aggregator

*High Level Design Interview Practice › Search & Aggregation Systems*

Difficulty: **Medium** · Asked: **Medium** · Companies: Google, Meta, Amazon · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-ad-click-aggregator

## 1. Problem Statement

Design an ad click aggregator, the system that ingests a massive stream of ad click and impression events and turns them into per-ad counts, powering both near real time advertiser dashboards and, far more critically, the exact figures advertisers are actually billed against. This category's three prior problems all counted or ranked things where an occasional approximation was an acceptable, even deliberate, trade-off. This one cannot make that same trade for its most important output, since a miscounted click is not a cosmetic inaccuracy, it is real money charged incorrectly to a real advertiser.The two techniques that make this possible are event-time windowed aggregation with watermarks, which decide when a time window can safely be considered done, and a two-layer lambda-style architecture, a fast streaming layer for dashboards paired with a slower, exact batch layer that reprocesses the full raw log for billing.

---

## 2. Functional Requirements

The system should ingest click and impression events at high volume and aggregate them into per-ad, per-time-window counts. Advertisers should see a near real time dashboard of their ad's performance. The platform should produce exact, final counts per ad per billing period, used for actual invoicing. Events that arrive late, after their window has already been considered closed, should still be correctly incorporated into the final billing figures rather than silently lost. Fraudulent or invalid clicks should be identified and excluded before they ever reach a bill.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the very first one is what separates this design from every other counting system in this category.

![Exact counting for billing, low latency dashboards, scalable ingestion, fraud resistance, and durable, no lost events](../images/design-ad-click-aggregator/1785229611680-288606074.png)

Exact counting for billing means the final numbers this system produces are not an estimate, advertisers are charged based on them directly, so an undercount or an overcount is a genuine financial error, not a rounding nuance. Low latency dashboards means advertisers still expect to see roughly current performance within seconds, even though the exact billing figures are allowed to finalize more slowly. Scalable ingestion means the system has to absorb millions of events per second across the whole ad platform. Fraud resistance means a bot, or a competitor deliberately clicking an ad to drain its budget, must not generate real charges. And durability means a dropped event is not a recoverable bug, it is a permanent, uncorrectable loss of real revenue for either the advertiser or the platform.

---

## 4. Clarifying Questions

- How long can the system wait before a window's count is considered exact and final for billing purposes?
- Is click fraud detection in scope for this design, or handled entirely by a separate, upstream system?
- What delivery guarantee does the event ingestion pipeline itself provide, at-least-once, or exactly-once?
- Should dashboard counts and final billing counts be exposed through the same API, or kept as clearly separate figures?
- Is impression counting in scope alongside click counting, since both ultimately feed the same billing pipeline?

---

## 5. Assumptions & Constraints

This design assumes the event ingestion pipeline delivers at-least-once, meaning a network retry can redeliver the same event more than once, and deduplication by a unique event id is required to avoid double counting, covered in section 7. Windows are defined by event time, when the click actually happened, not by when it happened to arrive at the server. A bounded allowed lateness controls how long a window stays open for straggling events before the streaming layer considers it closed, while the batch layer's reconciliation pass is what actually finalizes the exact billing number, incorporating any event that arrived even later than that.

---

## 6. Capacity Estimation

At real platform scale, click and impression events can arrive at a combined rate of millions per second, spread across tens of millions of distinct active ads. Only a small fraction of events genuinely arrive late, after their window's watermark has passed, but that fraction still has to be handled correctly rather than dropped, since each one represents real, billable activity. Dashboards can afford to lag live activity by a few seconds; the exact, final billing figures are allowed to lag considerably further, precisely so they have time to absorb whatever arrives late.

![Millions of click and impression events per second, tens of millions of distinct active ads, a small late-arriving fraction of events, and a deliberate gap between near real time dashboard lag and slower, exact billing lag](../images/design-ad-click-aggregator/1785229613335-610802096.png)

---

## 7. High-Level Architecture

An incoming click or impression event is durably logged in full and simultaneously pushed onto a streaming ingest queue. On the streaming side, a fraud filter screens it, a deduplicator rejects it if its event id has already been counted, and a windowed aggregator groups it by ad and event-time window, publishing near real time counts to a dashboard store. Separately and on a slower cadence, a batch reconciliation job reprocesses the complete raw event log, including anything that arrived too late for the streaming layer's windows, and publishes the exact, final counts that billing actually relies on.

![Events are durably logged and streamed through a fraud filter, deduplicator, and windowed aggregator for near real time dashboards, while the full raw log is separately reprocessed by a batch job into the exact figures used for billing](../images/design-ad-click-aggregator/1785396015190-820021595.png)

### 7.1 Deduplication

Every event carries its own unique event id, assigned once at its true origin. Before being counted, an event is checked against the set of event ids already counted; if it has been seen before, it is a retried duplicate and is discarded, and only a genuinely new event id is ever counted.

![An incoming event is checked against previously counted event ids; a duplicate is discarded, and only a genuinely new event id is counted](../images/design-ad-click-aggregator/1785229616502-522938366.png)

### 7.2 Event-Time Windows and Watermarks

Events are grouped into fixed-size time windows based on when they actually happened, their event time, not when they happened to arrive. A watermark tracks how far event time has progressed, and once it passes a window's end, that window is considered closed by the streaming layer, its count published to the dashboard.

![Events are grouped into windows by event time; once the watermark passes a window's end, that window closes and its count is published](../images/design-ad-click-aggregator/1785229618102-777176580.png)

### 7.3 Late Events

An event that arrives after its own window has already closed is never silently discarded, it is instead routed to a separate late-event store, to be picked up and correctly incorporated the next time the batch reconciliation job runs.

![An event arriving after its window has closed is stored separately rather than dropped, and the next batch reconciliation pass corrects the final billing count to include it](../images/design-ad-click-aggregator/1785396015190-982661017.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Ingestion Service | Accepts incoming events, writes them to the raw log, and pushes them onto the streaming queue | A single, durable entry point is needed before any processing happens | Scales horizontally, stateless |
| Fraud Filter | Screens events for known invalid-click patterns before they are counted | Fraudulent clicks must never become real charges | Scales with event volume, stateless per event |
| Deduplicator | Rejects any event whose id has already been counted | At-least-once delivery means retries are expected and must not double count | State grows with distinct event id volume, partitioned by ad or event id |
| Windowed Aggregator | Groups events by ad and event-time window, tracking a watermark per window | Turns a raw event stream into per-ad, per-window counts | Partitioned by ad id, scales with distinct ad count |
| Batch Reconciliation Job | Periodically reprocesses the full raw log, including late events, into exact final counts | Streaming alone cannot guarantee every late event is captured before billing | Scales as a large periodic batch job, independent of live traffic |
| Dashboard Store | Holds near real time, per-ad counts for advertiser-facing dashboards | Advertisers expect to see roughly current performance quickly | Read-heavy, cached, refreshed continuously from the streaming layer |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /events/click | POST | Submit a click event, carrying its unique event id and event time |
| /dashboard/:adId/counts | GET | Fetch near real time click and impression counts for a given ad |
| /billing/:adId/period/:periodId | GET | Fetch the exact, finalized counts for a billing period, once reconciliation has completed |

The billing endpoint is deliberately kept separate from the dashboard endpoint, since the two return figures with genuinely different consistency guarantees, and conflating them risks an advertiser mistaking a near real time estimate for their actual, final bill.

---

## 10. Database Design

![Ad, ClickEvent recording each individual event and whether it was flagged as fraudulent, and WindowCount recording each per-ad, per-window count and whether it has been finalized by reconciliation](../images/design-ad-click-aggregator/1785229621094-903614758.png)

The finalized flag on WindowCount is what distinguishes a still-adjustable, near real time dashboard figure from an exact, billing-grade one, once the batch reconciliation job has processed a window's full late-event tail, that window's count is marked finalized and never recomputed again.

---

## 11. Data Modeling Decisions

The raw event log is the true source of truth, stored in full and never mutated, precisely so the batch reconciliation job can always recompute an exact count from first principles regardless of what the streaming layer already published. The streaming layer's windowed counts are, by contrast, a fast, continuously-updated but not-yet-final view of the same underlying data, openly allowed to be revised once reconciliation runs.

---

## 12. High-Level Data Flow

### 12.1 Ingest Flow

![A click event passes through fraud filtering and deduplication before being added to its time window, updating the near real time dashboard count](../images/design-ad-click-aggregator/1785229622533-257493791.png)

### 12.2 Reconciliation Flow

![A late event is stored separately, then picked up by the next batch reconciliation pass, which publishes the exact, corrected count used for billing](../images/design-ad-click-aggregator/1785229624104-720103278.png)

---

## 13. Detailed Workflows

The happy path is the ingest flow above, a fresh, on-time, genuine event flows straight through into both the near real time dashboard and, eventually, the exact billing figure with no correction needed. The workflow worth walking through separately is a late event, one whose window the streaming layer already considered closed by the time it arrives. Rather than being dropped, it lands in the late-event store, and the next scheduled batch reconciliation pass folds it into that window's count before that window is ever marked finalized for billing, so the exact figure advertisers are actually charged against is always correct, even though the earlier, near real time dashboard figure briefly undercounted it.

---

## 14. Caching Strategy

![A dashboard request for an ad's current count is served from a brief cache when available, and reloaded from the latest aggregated figure otherwise](../images/design-ad-click-aggregator/1785229625596-890513432.png)

Dashboard reads happen far more often than the underlying counts actually change meaningfully within any few-second window, making a short cache an easy, low-risk win, since the count being served is already understood to be a near real time estimate rather than the exact final figure.

---

## 15. Message Queues & Async Processing

![The ingestion service publishes onto an ad-id-partitioned streaming queue, consumed in turn by fraud filter, deduplication, and windowed aggregation worker pools](../images/design-ad-click-aggregator/1785396014901-314479212.png)

Partitioning the queue itself by ad id, not just the downstream aggregation step, is what keeps every event for one ad flowing through processing in a consistent, ordered path, which matters for both deduplication state and window watermark tracking staying coherent per ad.

---

## 16. Load Balancing Strategy

![A click event is routed by a hash of its ad id, so every event for one ad consistently lands on the same stream partition](../images/design-ad-click-aggregator/1785229628669-229770837.png)

This is the same domain-consistent-hashing idea the web crawler design used for per-domain politeness, applied here so that one ad's deduplication state and window watermark are always handled by the same partition, without needing cross-partition coordination.

---

## 17. Scaling Strategy

![Growing ingest queue lag or high aggregation worker CPU triggers adding more fraud filter, deduplication, or aggregation workers](../images/design-ad-click-aggregator/1785396014903-586865556.png)

Because every stage is partitioned by ad id and stateless in its own scaling dimension, adding more workers to any one stage of the pipeline does not require rebalancing the others, each layer scales independently to absorb its own share of load.

---

## 18. Database Scaling

The raw event log scales as an append-only, partitioned store, since it is written far more than it is read, and is only ever read in full by the batch reconciliation job. The dashboard store, by contrast, is heavily read-optimized and replicated, since it serves a continuous stream of advertiser-facing reads against a comparatively small amount of frequently-changing state.

---

## 19. Consistency & Availability

![Dashboard counts stay eventually consistent and near real time, allowed to shift slightly as late events arrive; final billing counts are strongly consistent and exact, only finalized once batch reconciliation completes](../images/design-ad-click-aggregator/1785229631800-104524294.png)

This split is the central design decision of the entire system, it lets the dashboard stay fast and responsive without ever pretending to be the source of financial truth, while the slower, exact billing path is the only one advertisers are actually charged against.

---

## 20. Reliability & Fault Tolerance

![A redelivered duplicate event, caused by an at-least-once retry somewhere upstream, is caught and rejected by deduplication rather than being counted twice](../images/design-ad-click-aggregator/1785229633294-910723764.png)

Durability here means two distinct things working together, the raw event log itself must never lose a genuine event, and deduplication must never let a redelivered copy of one be counted more than once, both are required for the batch layer's eventual exact count to actually be correct.

---

## 21. Security Considerations

![A click matching known invalid patterns, such as one source clicking repeatedly in a short window, is flagged and excluded before it can ever become a real charge](../images/design-ad-click-aggregator/1785229634852-12764354.png)

Click fraud is this design's defining security concern, distinct from the ranking-manipulation and content-spam concerns elsewhere in this category, since here the direct damage is financial, a bot or a bad actor generating fraudulent clicks is effectively stealing money directly from an advertiser's budget, which is exactly why fraud filtering sits early in the pipeline, before an event ever reaches the counting logic at all.

---

## 22. Monitoring & Observability

The gap between streaming dashboard counts and the eventual exact reconciled counts is the most important thing to watch, a consistently large gap signals either a late-event problem upstream or a bug in the windowing logic itself. Ingest queue lag and per-stage worker throughput catch scaling problems before they become a backlog large enough to delay reconciliation. Fraud filter flag rates are worth tracking too, a sudden spike often signals a coordinated attack rather than ordinary noise.

---

## 23. Bottlenecks & Single Points of Failure

![One extremely popular ad concentrating enormous event volume on a single partition, the batch reconciliation job falling behind and delaying final billing figures, and a fraud filter too slow to keep pace with peak ingestion](../images/design-ad-click-aggregator/1785229636370-627812778.png)

The first of these is the same hot-partition problem seen elsewhere in this project, mitigated the same way, by keeping each stage's worker pool able to scale independently rather than assuming every ad generates roughly equal load.

---

## 24. Trade-Offs

| Approach | Speed | Exactness | Where it breaks down |
|---|---|---|---|
| Streaming only, no batch reconciliation | Fast, near real time | Approximate, late events are simply missed | Unacceptable for billing, since missed late events are permanent undercounts |
| Lambda architecture: streaming plus batch reconciliation | Fast dashboard, slower exact billing | Exact, once reconciliation completes | Added operational complexity of running two processing layers |
| Batch only, no streaming layer | Slow, no near real time visibility at all | Exact | Advertisers get no meaningful dashboard feedback until a batch cycle completes |

![A fast, approximate streaming layer powers dashboards, while a slower, exact batch layer that reprocesses the full raw log, including late events, is the only one billing actually relies on](../images/design-ad-click-aggregator/1785229637833-763989255.png)

> The lambda-style split is the right default because it refuses to force one single trade-off onto two genuinely different needs, an advertiser wants a responsive dashboard, and the platform needs an exact bill, and no single processing layer does both well at once.

---

## 25. Cost Optimization

Running the batch reconciliation job on a fixed schedule, rather than continuously, keeps its considerable compute cost bounded and predictable. Caching dashboard reads, worked out in section 14, avoids repeatedly recomputing or re-querying counts that change only gradually within any short window.

---

## 26. Edge Cases

- The exact same event id is delivered twice due to an upstream retry, correctly counted only once rather than twice.
- An event arrives well after its window has closed, correctly stored separately and folded into the count by the next reconciliation pass rather than dropped.
- A burst of clicks from a single source in a short window is correctly flagged as likely fraudulent and excluded before billing.
- The batch reconciliation job itself fails partway through a run, correctly retried from a consistent checkpoint rather than double-counting or skipping any window.

---

## 27. Production Considerations

A change to the fraud detection rules needs careful, gradual rollout with monitoring for both false positives, genuine clicks wrongly excluded, and false negatives, fraudulent clicks wrongly allowed through, since either direction has a direct financial cost. A change to windowing or watermark logic is even more sensitive, since a bug there risks systematically miscounting billing figures across the entire platform rather than for one isolated ad.

---

## 28. Future Improvements

More sophisticated, model-based fraud detection, looking at broader behavioral patterns rather than simple rate-based rules, would catch subtler forms of invalid traffic that a fixed rule set misses. Exposing a configurable, per-advertiser allowed-lateness window would let high-value advertisers trade a longer dashboard delay for an even smaller residual gap between the dashboard estimate and the eventual exact bill.

---

## 29. Follow-Up Questions

- How would you decide the right allowed-lateness duration for the streaming layer's windows?
- How would you detect and handle a batch reconciliation job that is systematically falling behind schedule?
- How would you design fraud detection to adapt to new abuse patterns without constant manual rule updates?

---

## 30. Final Architecture Diagram

![The complete system: events are durably logged and streamed through fraud filtering, deduplication, and windowed aggregation into a near real time dashboard, while a separate batch reconciliation job reprocesses the full raw log into the exact figures used for billing, all watched by monitoring](../images/design-ad-click-aggregator/1785229639464-600476739.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of event deduplication, event-time windowed aggregation with a watermark, and late-event reconciliation, exactly as you would actually copy, compile and run it, demonstrating a duplicate event correctly rejected, a late event correctly excluded from the near real time count, and that same late event correctly folded in by reconciliation.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        long windowSizeMillis = 60000; // each window covers 1 minute of event time

        WindowedAggregator aggregator = new WindowedAggregator(windowSizeMillis);

        // Two genuine events for ad-1, both inside the window [0, 60000).
        aggregator.process(new ClickEvent("evt-1", "ad-1", 1000));
        aggregator.process(new ClickEvent("evt-2", "ad-1", 2000));

        // A duplicate delivery of evt-1, simulating an at-least-once retry.
        aggregator.process(new ClickEvent("evt-1", "ad-1", 1000));

        // One genuine event for a different ad, ad-2, same window.
        aggregator.process(new ClickEvent("evt-3", "ad-2", 1500));

        // Advance the watermark past this window's end, closing it for the streaming layer.
        aggregator.advanceWatermark(60000);

        System.out.println("Before reconciliation:");
        System.out.println("  ad-1 window [0,60000) count: " + aggregator.getCount("ad-1", 0));
        System.out.println("  ad-2 window [0,60000) count: " + aggregator.getCount("ad-2", 0));
        System.out.println("  duplicate evt-1 correctly not double counted: " + (aggregator.getCount("ad-1", 0) == 2));

        // A late event for ad-1, event time 500, belongs to the already-closed window [0,60000).
        ClickEvent lateEvent = new ClickEvent("evt-4", "ad-1", 500);
        boolean wasLate = aggregator.process(lateEvent);
        System.out.println("Late event correctly routed to the late store instead of the live window: " + wasLate);
        System.out.println("  ad-1 window [0,60000) count still unchanged before reconciliation: " + aggregator.getCount("ad-1", 0));

        // The batch reconciliation job picks up every stored late event and folds it in.
        ReconciliationJob reconciliation = new ReconciliationJob(aggregator);
        reconciliation.run();

        System.out.println("After reconciliation:");
        System.out.println("  ad-1 window [0,60000) exact final count: " + aggregator.getCount("ad-1", 0));
        System.out.println("  ad-2 window [0,60000) exact final count: " + aggregator.getCount("ad-2", 0));
    }
}

// One click event, carrying the identity needed for both deduplication and windowing.
class ClickEvent {
    String eventId;         // unique id, used to detect retried duplicates
    String adId;             // which ad this click belongs to
    long eventTimeMillis;     // when the click actually happened, not when it arrived

    ClickEvent(String eventId, String adId, long eventTimeMillis) {
        this.eventId = eventId;
        this.adId = adId;
        this.eventTimeMillis = eventTimeMillis;
    }
}

// Groups events into fixed-size event-time windows per ad, deduplicates by event
// id, and routes events that arrive after their window's watermark has passed
// into a separate late-event store instead of silently dropping them.
class WindowedAggregator {
    private final long windowSizeMillis;                                          // size of each aggregation window
    private final Set<String> seenEventIds = new HashSet<>();                        // every event id counted so far, for dedup
    private final Map<String, Map<Long, Integer>> countsByAdAndWindow = new HashMap<>(); // adId -> windowStart -> count
    private final List<ClickEvent> lateEvents = new ArrayList<>();                          // events that missed their window
    private long watermark = 0;                                                              // how far event time has progressed

    WindowedAggregator(long windowSizeMillis) {
        this.windowSizeMillis = windowSizeMillis;
    }

    // Returns true if this event was late (routed to the late store), false if it
    // was processed normally (either counted, or rejected as a duplicate).
    boolean process(ClickEvent event) {
        if (seenEventIds.contains(event.eventId)) {
            return false; // a duplicate, at-least-once retry; never counted twice
        }

        long windowStart = windowStartFor(event.eventTimeMillis); // which window this event's time falls into
        long windowEnd = windowStart + windowSizeMillis;

        if (windowEnd <= watermark) {
            // This event's window has already closed from the streaming layer's point of
            // view, so it is stored separately instead of silently being dropped.
            lateEvents.add(event);
            return true;
        }

        seenEventIds.add(event.eventId);                        // mark this event id as counted, guarding against future duplicates
        countsByAdAndWindow
            .computeIfAbsent(event.adId, id -> new HashMap<>())    // get or create this ad's window map
            .merge(windowStart, 1, Integer::sum);                     // increment this window's count by 1
        return false;
    }

    // Advances the watermark, closing any window that now ends at or before it.
    void advanceWatermark(long newWatermark) {
        this.watermark = newWatermark;
    }

    int getCount(String adId, long windowStart) {
        Map<Long, Integer> windows = countsByAdAndWindow.get(adId);
        if (windows == null) return 0;
        return windows.getOrDefault(windowStart, 0);
    }

    // Folds a previously-late event directly into its correct window's count,
    // called only by the reconciliation job, bypassing the watermark check since
    // reconciliation runs after all lateness has already been accounted for.
    void reconcileLateEvent(ClickEvent event) {
        if (seenEventIds.contains(event.eventId)) return; // still guard against double counting even during reconciliation
        seenEventIds.add(event.eventId);
        long windowStart = windowStartFor(event.eventTimeMillis);
        countsByAdAndWindow
            .computeIfAbsent(event.adId, id -> new HashMap<>())
            .merge(windowStart, 1, Integer::sum);
    }

    List<ClickEvent> drainLateEvents() {
        List<ClickEvent> drained = new ArrayList<>(lateEvents);
        lateEvents.clear();
        return drained;
    }

    private long windowStartFor(long eventTimeMillis) {
        return (eventTimeMillis / windowSizeMillis) * windowSizeMillis; // floor to the start of this event's window
    }
}

// Periodically reprocesses every stored late event, correcting the aggregator's
// counts so the final, exact figures used for billing include everything.
class ReconciliationJob {
    private final WindowedAggregator aggregator;

    ReconciliationJob(WindowedAggregator aggregator) {
        this.aggregator = aggregator;
    }

    void run() {
        for (ClickEvent lateEvent : aggregator.drainLateEvents()) {
            aggregator.reconcileLateEvent(lateEvent); // fold each late event into its correct window's exact count
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <set>
#include <string>
#include <vector>

// One click event, carrying the identity needed for both deduplication and windowing.
struct ClickEvent {
    std::string eventId;      // unique id, used to detect retried duplicates
    std::string adId;            // which ad this click belongs to
    long long eventTimeMillis;      // when the click actually happened, not when it arrived
};

// Groups events into fixed-size event-time windows per ad, deduplicates by event
// id, and routes events that arrive after their window's watermark has passed
// into a separate late-event store instead of silently dropping them.
class WindowedAggregator {
public:
    explicit WindowedAggregator(long long windowSizeMillis) : windowSizeMillis_(windowSizeMillis) {}

    // Returns true if this event was late (routed to the late store), false if it
    // was processed normally (either counted, or rejected as a duplicate).
    bool process(const ClickEvent& event) {
        if (seenEventIds_.count(event.eventId)) {
            return false;   // a duplicate, at-least-once retry; never counted twice
        }

        long long windowStart = windowStartFor(event.eventTimeMillis);   // which window this event's time falls into
        long long windowEnd = windowStart + windowSizeMillis_;

        if (windowEnd <= watermark_) {
            // This event's window has already closed from the streaming layer's point of
            // view, so it is stored separately instead of silently being dropped.
            lateEvents_.push_back(event);
            return true;
        }

        seenEventIds_.insert(event.eventId);   // mark this event id as counted, guarding against future duplicates
        countsByAdAndWindow_[event.adId][windowStart]++;   // increment this window's count by 1
        return false;
    }

    // Advances the watermark, closing any window that now ends at or before it.
    void advanceWatermark(long long newWatermark) { watermark_ = newWatermark; }

    int getCount(const std::string& adId, long long windowStart) {
        auto it = countsByAdAndWindow_.find(adId);
        if (it == countsByAdAndWindow_.end()) return 0;
        auto wit = it->second.find(windowStart);
        return wit == it->second.end() ? 0 : wit->second;
    }

    // Folds a previously-late event directly into its correct window's count,
    // called only by the reconciliation job, bypassing the watermark check since
    // reconciliation runs after all lateness has already been accounted for.
    void reconcileLateEvent(const ClickEvent& event) {
        if (seenEventIds_.count(event.eventId)) return;   // still guard against double counting even during reconciliation
        seenEventIds_.insert(event.eventId);
        long long windowStart = windowStartFor(event.eventTimeMillis);
        countsByAdAndWindow_[event.adId][windowStart]++;
    }

    std::vector<ClickEvent> drainLateEvents() {
        std::vector<ClickEvent> drained = lateEvents_;
        lateEvents_.clear();
        return drained;
    }

private:
    long long windowStartFor(long long eventTimeMillis) {
        return (eventTimeMillis / windowSizeMillis_) * windowSizeMillis_;   // floor to the start of this event's window
    }

    long long windowSizeMillis_;                                          // size of each aggregation window
    std::set<std::string> seenEventIds_;                                      // every event id counted so far, for dedup
    std::map<std::string, std::map<long long, int>> countsByAdAndWindow_;       // adId -> windowStart -> count
    std::vector<ClickEvent> lateEvents_;                                          // events that missed their window
    long long watermark_ = 0;                                                       // how far event time has progressed
};

// Periodically reprocesses every stored late event, correcting the aggregator's
// counts so the final, exact figures used for billing include everything.
class ReconciliationJob {
public:
    explicit ReconciliationJob(WindowedAggregator* aggregator) : aggregator_(aggregator) {}

    void run() {
        for (auto& lateEvent : aggregator_->drainLateEvents()) {
            aggregator_->reconcileLateEvent(lateEvent);   // fold each late event into its correct window's exact count
        }
    }

private:
    WindowedAggregator* aggregator_;
};

int main() {
    std::cout << std::boolalpha;
    long long windowSizeMillis = 60000;   // each window covers 1 minute of event time

    WindowedAggregator aggregator(windowSizeMillis);

    // Two genuine events for ad-1, both inside the window [0, 60000).
    aggregator.process({ "evt-1", "ad-1", 1000 });
    aggregator.process({ "evt-2", "ad-1", 2000 });

    // A duplicate delivery of evt-1, simulating an at-least-once retry.
    aggregator.process({ "evt-1", "ad-1", 1000 });

    // One genuine event for a different ad, ad-2, same window.
    aggregator.process({ "evt-3", "ad-2", 1500 });

    // Advance the watermark past this window's end, closing it for the streaming layer.
    aggregator.advanceWatermark(60000);

    std::cout << "Before reconciliation:\n";
    std::cout << "  ad-1 window [0,60000) count: " << aggregator.getCount("ad-1", 0) << "\n";
    std::cout << "  ad-2 window [0,60000) count: " << aggregator.getCount("ad-2", 0) << "\n";
    std::cout << "  duplicate evt-1 correctly not double counted: " << (aggregator.getCount("ad-1", 0) == 2) << "\n";

    // A late event for ad-1, event time 500, belongs to the already-closed window [0,60000).
    ClickEvent lateEvent{ "evt-4", "ad-1", 500 };
    bool wasLate = aggregator.process(lateEvent);
    std::cout << "Late event correctly routed to the late store instead of the live window: " << wasLate << "\n";
    std::cout << "  ad-1 window [0,60000) count still unchanged before reconciliation: " << aggregator.getCount("ad-1", 0) << "\n";

    // The batch reconciliation job picks up every stored late event and folds it in.
    ReconciliationJob reconciliation(&aggregator);
    reconciliation.run();

    std::cout << "After reconciliation:\n";
    std::cout << "  ad-1 window [0,60000) exact final count: " << aggregator.getCount("ad-1", 0) << "\n";
    std::cout << "  ad-2 window [0,60000) exact final count: " << aggregator.getCount("ad-2", 0) << "\n";
    return 0;
}

```

**python**

```python
from typing import Dict, List, Set


# One click event, carrying the identity needed for both deduplication and windowing.
class ClickEvent:
    def __init__(self, event_id: str, ad_id: str, event_time_millis: int):
        self.event_id = event_id            # unique id, used to detect retried duplicates
        self.ad_id = ad_id                     # which ad this click belongs to
        self.event_time_millis = event_time_millis   # when the click actually happened, not when it arrived


# Groups events into fixed-size event-time windows per ad, deduplicates by event
# id, and routes events that arrive after their window's watermark has passed
# into a separate late-event store instead of silently dropping them.
class WindowedAggregator:
    def __init__(self, window_size_millis: int):
        self._window_size_millis = window_size_millis                         # size of each aggregation window
        self._seen_event_ids: Set[str] = set()                                   # every event id counted so far, for dedup
        self._counts_by_ad_and_window: Dict[str, Dict[int, int]] = {}                # adId -> windowStart -> count
        self._late_events: List[ClickEvent] = []                                        # events that missed their window
        self._watermark = 0                                                                # how far event time has progressed

    # Returns true if this event was late (routed to the late store), false if it
    # was processed normally (either counted, or rejected as a duplicate).
    def process(self, event: ClickEvent) -> bool:
        if event.event_id in self._seen_event_ids:
            return False   # a duplicate, at-least-once retry; never counted twice

        window_start = self._window_start_for(event.event_time_millis)   # which window this event's time falls into
        window_end = window_start + self._window_size_millis

        if window_end <= self._watermark:
            # This event's window has already closed from the streaming layer's point of
            # view, so it is stored separately instead of silently being dropped.
            self._late_events.append(event)
            return True

        self._seen_event_ids.add(event.event_id)   # mark this event id as counted, guarding against future duplicates
        windows = self._counts_by_ad_and_window.setdefault(event.ad_id, {})   # get or create this ad's window map
        windows[window_start] = windows.get(window_start, 0) + 1                 # increment this window's count by 1
        return False

    # Advances the watermark, closing any window that now ends at or before it.
    def advance_watermark(self, new_watermark: int) -> None:
        self._watermark = new_watermark

    def get_count(self, ad_id: str, window_start: int) -> int:
        windows = self._counts_by_ad_and_window.get(ad_id)
        if windows is None:
            return 0
        return windows.get(window_start, 0)

    # Folds a previously-late event directly into its correct window's count,
    # called only by the reconciliation job, bypassing the watermark check since
    # reconciliation runs after all lateness has already been accounted for.
    def reconcile_late_event(self, event: ClickEvent) -> None:
        if event.event_id in self._seen_event_ids:
            return   # still guard against double counting even during reconciliation
        self._seen_event_ids.add(event.event_id)
        window_start = self._window_start_for(event.event_time_millis)
        windows = self._counts_by_ad_and_window.setdefault(event.ad_id, {})
        windows[window_start] = windows.get(window_start, 0) + 1

    def drain_late_events(self) -> List[ClickEvent]:
        drained = list(self._late_events)
        self._late_events.clear()
        return drained

    def _window_start_for(self, event_time_millis: int) -> int:
        return (event_time_millis // self._window_size_millis) * self._window_size_millis   # floor to the start of this event's window


# Periodically reprocesses every stored late event, correcting the aggregator's
# counts so the final, exact figures used for billing include everything.
class ReconciliationJob:
    def __init__(self, aggregator: WindowedAggregator):
        self._aggregator = aggregator

    def run(self) -> None:
        for late_event in self._aggregator.drain_late_events():
            self._aggregator.reconcile_late_event(late_event)   # fold each late event into its correct window's exact count


if __name__ == "__main__":
    window_size_millis = 60000   # each window covers 1 minute of event time

    aggregator = WindowedAggregator(window_size_millis)

    # Two genuine events for ad-1, both inside the window [0, 60000).
    aggregator.process(ClickEvent("evt-1", "ad-1", 1000))
    aggregator.process(ClickEvent("evt-2", "ad-1", 2000))

    # A duplicate delivery of evt-1, simulating an at-least-once retry.
    aggregator.process(ClickEvent("evt-1", "ad-1", 1000))

    # One genuine event for a different ad, ad-2, same window.
    aggregator.process(ClickEvent("evt-3", "ad-2", 1500))

    # Advance the watermark past this window's end, closing it for the streaming layer.
    aggregator.advance_watermark(60000)

    print("Before reconciliation:")
    print(f"  ad-1 window [0,60000) count: {aggregator.get_count('ad-1', 0)}")
    print(f"  ad-2 window [0,60000) count: {aggregator.get_count('ad-2', 0)}")
    print(f"  duplicate evt-1 correctly not double counted: {str(aggregator.get_count('ad-1', 0) == 2).lower()}")

    # A late event for ad-1, event time 500, belongs to the already-closed window [0,60000).
    late_event = ClickEvent("evt-4", "ad-1", 500)
    was_late = aggregator.process(late_event)
    print(f"Late event correctly routed to the late store instead of the live window: {str(was_late).lower()}")
    print(f"  ad-1 window [0,60000) count still unchanged before reconciliation: {aggregator.get_count('ad-1', 0)}")

    # The batch reconciliation job picks up every stored late event and folds it in.
    reconciliation = ReconciliationJob(aggregator)
    reconciliation.run()

    print("After reconciliation:")
    print(f"  ad-1 window [0,60000) exact final count: {aggregator.get_count('ad-1', 0)}")
    print(f"  ad-2 window [0,60000) exact final count: {aggregator.get_count('ad-2', 0)}")

```

---

## Deliverables Recap

- Architecture: a fast streaming layer with fraud filtering, deduplication, and event-time windowed aggregation for dashboards, paired with a slower batch reconciliation layer that reprocesses the full raw log into exact billing figures.
- Capacity: millions of click and impression events per second across tens of millions of active ads, with a deliberate gap between near real time dashboard lag and slower, exact billing lag.
- The core techniques: deduplication by event id, event-time windowing with watermarks, and late-event reconciliation, all worked through with a real, verified implementation.
- Database: an append-only raw event log as the source of truth, with a separate, read-optimized dashboard store for near real time figures.
- End-to-end workflows: a normal ingest-and-aggregate flow and a late-event reconciliation flow, both traced as sequence diagrams.
- Consistency: eventually consistent, near real time dashboard counts versus strongly consistent, exact billing counts, finalized only after reconciliation.
- Trade-offs: streaming-only versus a lambda-style streaming-plus-batch architecture versus batch-only, compared directly on speed, exactness, and where each breaks down.
