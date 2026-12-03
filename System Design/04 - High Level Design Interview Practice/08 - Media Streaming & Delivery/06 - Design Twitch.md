# Design Twitch

*High Level Design Interview Practice › Media Streaming & Delivery*

Difficulty: **Hard** · Asked: **Medium** · Companies: Amazon, YouTube · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-twitch

## 1. Problem Statement

Design a live streaming platform like Twitch, letting a streamer broadcast video in real time to potentially hundreds of thousands of simultaneous viewers, each watching at whatever quality their own connection can actually sustain. This category's other video designs cover on-demand content, transcoded once, offline, with no urgency at all. A live stream flips that constraint entirely: every single segment of video must be transcoded to every quality level within a strict, ongoing latency budget, over and over, for as long as the stream continues, since a live moment that takes too long to reach viewers stops being live at all.

![Every captured live segment is transcoded to every quality level under a strict latency budget and distributed immediately, while each viewer's player continuously selects whichever quality its own current bandwidth can actually sustain](../images/design-twitch/1785230301552-551593633.png)

The two techniques that make this work are a real-time transcoding pipeline racing a strict per-segment latency budget, rather than the leisurely, one-time transcode an on-demand video affords, and adaptive bitrate selection, where each viewer's own player continuously measures its available bandwidth and picks the best quality rendition it can currently sustain, switching smoothly at the next segment boundary as conditions change.

---

## 2. Functional Requirements

A streamer should be able to broadcast live video, authenticated by a stream key, to an ingest server. The platform should transcode each captured segment into multiple quality levels in real time and make them available to viewers within a few seconds. A viewer's player should automatically select the best video quality its current bandwidth can sustain, adapting smoothly as conditions change. Viewers should be able to chat in real time alongside the live video.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first is the entire reason live streaming is a genuinely different problem from on-demand video.

![Genuinely low, real time latency, smooth and adaptive playback quality, massive concurrent live viewership, real time chat alongside video, and protected streamer identity](../images/design-twitch/1785230303591-957812757.png)

Genuinely low, real-time latency means a live moment has to reach viewers within a few seconds, nothing close to the minutes of processing delay that would be entirely acceptable for on-demand video. Smooth, adaptive playback quality means a viewer's connection quality changes constantly, and playback needs to adapt to that smoothly rather than stalling or buffering. Massive concurrent live viewership means a single popular stream can draw hundreds of thousands of simultaneous viewers all watching the exact same live moment together. Real-time chat alongside video means chat needs to feel genuinely synchronized with what is happening on screen, not a system operating apart from it. And protected streamer identity means a stolen stream key would let an attacker broadcast fraudulently as if they were someone else entirely.

---

## 4. Clarifying Questions

- What end-to-end latency target is expected, a few seconds, or an even tighter, genuinely real-time budget?
- Is live chat itself in scope in depth, or can this design assume the same massive fan-out approach this project's dedicated live-comments design already covers?
- How many distinct quality levels should a live stream be transcoded into simultaneously?
- What should happen to a segment that fails to finish transcoding within its latency budget, dropped entirely, or delivered late at reduced quality?
- Is stream key rotation and revocation, in case of a suspected leak, in scope for this design?

---

## 5. Assumptions & Constraints

This design assumes chat reuses the same massive fan-out architecture this project's dedicated live-comments design already covers, and focuses instead on what is genuinely unique here, real-time video transcoding and adaptive playback. A segment that fails to finish transcoding within its latency budget is assumed dropped outright, rather than delivered late, since a live stream falling progressively further behind defeats its entire purpose more than an occasional dropped segment does. Stream keys are assumed rotatable and revocable, letting a streamer immediately invalidate a suspected-leaked key without needing to change their account credentials.

---

## 6. Capacity Estimation

A platform at real scale might have tens of thousands of concurrent live streams at any given moment, with a single, especially popular stream drawing hundreds of thousands of simultaneous viewers on its own. End-to-end live latency, from a streamer's camera to a viewer's screen, is typically targeted in the low single-digit seconds. Chat volume on a large, active stream can itself reach thousands of messages per second, a genuinely high-throughput problem layered directly alongside the video itself.

![Tens of thousands of concurrent live streams, a single popular stream drawing hundreds of thousands of simultaneous viewers, low-single-digit-second end-to-end latency targets, and chat volume reaching thousands of messages per second on a large stream](../images/design-twitch/1785230305239-110209631.png)

---

## 7. High-Level Architecture

A streamer's broadcast reaches a nearby ingest server, which hands each newly captured segment to a live transcoding pipeline racing to produce every quality rendition within a strict latency budget. Finished renditions are distributed immediately to a CDN, and each viewer's player continuously selects and requests whichever quality its own current bandwidth can sustain, switching smoothly as conditions change.

![A streamer's segments are transcoded in real time to every quality level and distributed through the CDN, while each viewer's player adaptively selects the best quality its own bandwidth can sustain](../images/design-twitch/1785230306859-985499630.png)

### 7.1 The Live Latency Budget

Every newly captured segment must finish transcoding into every quality level within a strict, ongoing latency budget. A segment that finishes on time is distributed immediately, keeping live latency low; one that misses the budget is dropped outright, rather than delivered late and pushing every viewer progressively further and further behind the true live moment.

![A segment must finish transcoding within a strict latency budget; one that finishes on time is distributed immediately, while one that misses the budget is dropped rather than delaying viewers further](../images/design-twitch/1785230308510-77621097.png)

### 7.2 Adaptive Bitrate Selection

Each viewer's own player continuously measures its currently available bandwidth and selects the highest quality rendition that still comfortably fits within it, switching to a different rendition at the very next segment boundary as conditions change, rather than waiting for a stall to force a change.

![A viewer's continuously measured bandwidth determines the highest quality rendition that still comfortably fits, with playback switching to it at the very next segment boundary](../images/design-twitch/1785230310144-338011709.png)

### 7.3 Live Versus On-Demand

This is the sharpest contrast with this category's on-demand video design, on-demand content is transcoded once, offline, with no time pressure at all, while a live stream is transcoded continuously, segment by segment, forever for as long as the broadcast continues, under a strict, unforgiving latency budget the entire time.

![On-demand video is transcoded once, offline, with no latency pressure; a live stream is transcoded continuously, in real time, under a strict per-segment latency budget for as long as the broadcast continues](../images/design-twitch/1785230311820-84916629.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Ingest Server | Accepts a streamer's live broadcast, validated by their stream key | The entry point for a stream's raw video reaching the platform at all | Scales by adding more ingest points, routed by streamer location |
| Live Transcoding Pipeline | Transcodes each captured segment into every quality level within its latency budget | This is where the core real-time, low-latency guarantee is actually delivered | Scales with concurrent stream count, one pipeline instance per active stream |
| Segment Store | Briefly holds recent segment renditions before they are cached and consumed | Short-lived storage for content that only matters while the stream is actually live | Scales with concurrent stream volume, short retention |
| CDN Edge | Delivers segment renditions from locations close to each viewer | Playback needs to start and continue with minimal added network latency | Scales via edge caching, shared with this project's other streaming designs |
| Adaptive Bitrate Selector | Chooses which quality rendition a viewer's player requests next | Keeps playback smooth despite a viewer's constantly changing bandwidth | Runs client-side, per viewer, no server-side scaling concern |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /ingest/:streamKey | POST | Begin a live broadcast, authenticated by a stream key |
| /streams/:streamId/manifest | GET | Fetch the current live manifest listing available quality renditions |
| /streams/:streamId/segments/:quality/:segmentId | GET | Fetch a specific segment at a specific quality rendition |

The manifest endpoint is deliberately refreshed continuously by an active viewer's player, reflecting exactly which segments and qualities are currently actually available, letting the adaptive bitrate selector make its next choice from real, current information.

---

## 10. Database Design

![Stream tracking its live status, Segment recording when it was captured, and Rendition holding each quality level's bitrate for that segment](../images/design-twitch/1785396017690-11801371.png)

Segment and Rendition rows are deliberately treated as short-lived, unlike this project's on-demand video design's permanent records, since a live segment's usefulness genuinely ends once the stream itself has moved well past it.

---

## 11. Data Modeling Decisions

A segment's capturedAt timestamp is what the latency budget check is actually computed against, comparing it directly to when transcoding for that segment actually completes. Renditions are modeled per segment rather than per stream, since availability genuinely varies segment by segment, a specific quality level can miss its latency budget for one segment while succeeding for the next.

---

## 12. High-Level Data Flow

### 12.1 Live Segment Flow

![A captured segment is transcoded to every quality level under the latency budget and distributed immediately once ready](../images/design-twitch/1785230315552-694269633.png)

### 12.2 Adaptive Playback Flow

![A viewer's player continuously selects the best quality its current bandwidth supports, switching automatically as conditions change](../images/design-twitch/1785230317237-247005806.png)

---

## 13. Detailed Workflows

The happy path is the live segment flow above, a segment transcoded to every quality well within its latency budget and distributed immediately. The workflow worth walking through separately is a viewer's bandwidth genuinely dropping mid-stream, their player detects the change, and rather than waiting for an outright stall, proactively requests a lower-quality rendition for the very next segment, keeping playback smooth and continuous even though the visual quality itself has stepped down.

---

## 14. Caching Strategy

![A live segment already cached at a nearby CDN edge is served instantly; one not yet cached is fetched once from the segment store and cached briefly for the many other viewers requesting it at nearly the same moment](../images/design-twitch/1785230318844-680154100.png)

Live segment caching is deliberately short-lived compared to this project's on-demand video design, since an enormous number of viewers of the same popular stream request the exact same segment within a narrow window, but that same segment has essentially no value once the live broadcast has moved well past it.

---

## 15. Message Queues & Async Processing

![A raw, just-captured segment is queued for transcoding, processed by workers racing to finish every quality rendition within the latency budget](../images/design-twitch/1785396017431-950409137.png)

Queuing transcoding work still has to respect the latency budget directly, unlike an ordinary background job queue elsewhere in this project, a transcoding worker here is racing a real, unforgiving deadline on every single segment, not merely processing eventually.

---

## 16. Load Balancing Strategy

![A streamer's broadcast is routed to whichever ingest server is geographically closest to them](../images/design-twitch/1785396017689-582971008.png)

Routing a streamer to their nearest ingest server minimizes the very first leg of the entire latency budget, the trip from the streamer's own camera to the platform, before transcoding and distribution even begin.

---

## 17. Scaling Strategy

![A growing transcoding backlog, or one stream suddenly going viral, triggers adding more transcoding workers or CDN edge capacity specifically for that stream](../images/design-twitch/1785396018030-341288243.png)

Because each live stream's transcoding pipeline is independent, a single stream suddenly going viral can be given additional dedicated capacity without needing to over-provision every other, ordinary stream on the platform at the same time.

---

## 18. Database Scaling

The segment store scales with concurrent live stream count rather than total historical content volume, since old segments are simply discarded once their short retention window passes, a fundamentally different growth pattern from this project's on-demand video design. CDN edge capacity scales with concurrent viewership, which can spike dramatically and quickly for a single, suddenly popular stream.

---

## 19. Consistency & Availability

![Exactly which segment a specific viewer is currently watching is approximate, viewers can be a few seconds apart from each other; the displayed current viewer count is also approximate, refreshed periodically rather than on every single join or leave](../images/design-twitch/1785230325265-829583503.png)

Neither of these needs strong, exact consistency, a viewer being a couple of seconds behind another, or a viewer count that is very slightly stale, are both completely normal, expected properties of live streaming at this scale, not correctness problems.

---

## 20. Reliability & Fault Tolerance

![A streamer's ingest server becoming unavailable mid-broadcast triggers a reconnect to the next nearest healthy ingest server, with the broadcast continuing after only a brief interruption](../images/design-twitch/1785230326833-764460642.png)

Because a stream's ingest connection is not tied to one single, irreplaceable server, a failure there is a routine, quickly recoverable event rather than an outright, extended outage for the streamer and every one of their viewers.

---

## 21. Security Considerations

![An incoming broadcast connection is checked against a valid, still-active stream key before being accepted as a genuine broadcast](../images/design-twitch/1785230328386-246715565.png)

Stream key protection is this design's defining security concern, distinct from every other category's angle in this project, since a leaked stream key does not merely expose data, it would let an attacker broadcast fraudulent content while impersonating a real streamer's actual identity and audience.

---

## 22. Monitoring & Observability

End-to-end live latency, from capture to actual viewer playback, is the single most important metric in this entire system, since it is the literal definition of whether the stream still feels genuinely live. Segment drop rate, how often a segment misses its latency budget and gets discarded, is worth its own dedicated monitoring, a rising drop rate directly signals the transcoding pipeline falling behind before viewers necessarily notice anything wrong themselves.

---

## 23. Bottlenecks & Single Points of Failure

![A stream suddenly going viral and generating a massive, sudden viewer spike, live transcoding workers falling behind and pushing latency past the acceptable budget, and chat volume for a huge, active stream overwhelming its fan-out capacity](../images/design-twitch/1785230329992-169252138.png)

The second of these is exactly why segment drop, rather than segment delay, is the deliberate response to a missed latency budget, letting latency itself creep upward without bound would be a far worse outcome than occasionally, visibly dropping one segment.

---

## 24. Trade-Offs

| Approach | End-to-end latency | Behavior under transcoding pressure | Where it breaks down |
|---|---|---|---|
| Real-time transcoding with a strict latency budget, drop late segments | Consistently low, a few seconds | A late segment is dropped, latency stays bounded | An occasional, visibly dropped segment during genuine overload |
| Transcode segments in order, no latency budget, deliver whenever ready | Can grow unbounded under sustained pressure | Never drops a segment, but latency drifts further and further behind | The stream stops feeling live at all once latency grows large enough |
| Pre-transcode the entire stream after it ends, like on-demand video | Not live at all, only available after the broadcast finishes | No time pressure whatsoever | Defeats the entire purpose of a live broadcast |

> Enforcing a strict latency budget and dropping a segment that misses it is the right default because live streaming's entire value proposition depends on staying close to real time, an occasional dropped segment is a far smaller cost than latency quietly drifting until the stream no longer feels live at all.

---

## 25. Cost Optimization

Short-lived segment retention, rather than storing every live segment indefinitely like on-demand content, keeps storage cost proportional to concurrent live activity rather than accumulating forever. Per-stream transcoding pipelines that scale independently avoid over-provisioning capacity for every ordinary stream just to handle the rare, viral one.

---

## 26. Edge Cases

- A segment finishes transcoding at exactly its latency budget deadline, correctly treated as on time rather than a borderline, ambiguous case.
- A viewer's bandwidth genuinely improves mid-stream, correctly upgrading to a higher quality rendition at the next segment boundary rather than staying artificially capped.
- A streamer's stream key is suspected leaked, correctly revocable immediately, ending any unauthorized broadcast using it without needing a full account credential change.
- A previously ordinary stream suddenly goes viral, correctly triggering additional dedicated transcoding and CDN capacity for that one stream specifically.

---

## 27. Production Considerations

A change to the transcoding pipeline's latency budget or drop logic needs careful, gradual rollout with real monitoring of both end-to-end latency and segment drop rate, since these constants directly shape the live viewing experience for every stream on the platform. Stream key rotation logic deserves particular caution too, a bug that fails to properly revoke a compromised key leaves an impersonation risk open longer than acceptable.

---

## 28. Future Improvements

Sub-second, genuinely ultra-low-latency streaming, tightening the latency budget well beyond today's low-single-digit-second target, would suit especially interactive use cases like live auctions or competitive gaming commentary even more closely. Predictive pre-positioning of CDN capacity ahead of an anticipated viewer surge, based on signals like a streamer's own historical popularity pattern, would reduce the lag between a stream going viral and capacity actually catching up.

---

## 29. Follow-Up Questions

- How would you tighten this design toward genuinely sub-second, ultra-low-latency streaming for especially interactive use cases?
- How would you predict and pre-position CDN capacity ahead of an anticipated viewer surge, rather than only reacting after it starts?
- How would you extend stream key protection to detect a compromised key being used for simultaneous, conflicting broadcasts before the streamer even notices?

---

## 30. Final Architecture Diagram

![The complete system: a streamer's segments are transcoded in real time under a strict latency budget and distributed through the CDN, while each viewer's player adaptively selects the best sustainable quality, all watched by monitoring](../images/design-twitch/1785230331562-856416441.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of latency-budget-enforced live transcoding and adaptive bitrate selection, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating a segment that finishes within its latency budget being distributed on time, one that misses it being dropped, and a viewer's selected quality correctly adapting as their measured bandwidth changes.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        LiveTranscodePipeline pipeline = new LiveTranscodePipeline(4000); // 4 second latency budget

        // Segment 1: captured at t=1000, finishes transcoding at t=3500 (2500ms latency): within budget.
        System.out.println("Segment 1: " + pipeline.processSegment("seg-1", 1000, 3500));

        // Segment 2: captured at t=1000, finishes transcoding at t=6000 (5000ms latency): exceeds budget.
        System.out.println("Segment 2: " + pipeline.processSegment("seg-2", 1000, 6000));

        // Adaptive bitrate selection.
        Map<String, Integer> qualities = new LinkedHashMap<>();
        qualities.put("1080p", 6000);
        qualities.put("720p", 3000);
        qualities.put("480p", 1500);
        qualities.put("360p", 800);
        AdaptiveBitrateSelector selector = new AdaptiveBitrateSelector(qualities);

        System.out.println("Viewer with 5000 kbps selects: " + selector.selectQuality(5000));
        System.out.println("Viewer with 7000 kbps selects: " + selector.selectQuality(7000));
        System.out.println("Viewer with 500 kbps (very poor connection) selects: " + selector.selectQuality(500));

        System.out.println("Same viewer, bandwidth drops to 1000 kbps, next segment selects: " + selector.selectQuality(1000));
    }
}

// Enforces a strict per-segment latency budget for live transcoding: a
// segment finishing within budget is distributed on time, one that misses
// it is dropped rather than allowed to delay the live stream further.
class LiveTranscodePipeline {
    private final long latencyBudgetMillis;

    LiveTranscodePipeline(long latencyBudgetMillis) {
        this.latencyBudgetMillis = latencyBudgetMillis;
    }

    String processSegment(String segmentId, long capturedAt, long transcodingCompletedAt) {
        long latency = transcodingCompletedAt - capturedAt;
        if (latency <= latencyBudgetMillis) {
            return "ON_TIME, latency=" + latency + "ms, distributed immediately";
        } else {
            return "DROPPED, latency=" + latency + "ms exceeds the " + latencyBudgetMillis + "ms budget";
        }
    }
}

// Selects the highest quality rendition whose bitrate still comfortably fits
// within a viewer's currently measured bandwidth, falling back to the lowest
// available quality if even that does not fit, rather than showing nothing at all.
class AdaptiveBitrateSelector {
    private final Map<String, Integer> qualityBitratesKbps; // quality label -> required bitrate

    AdaptiveBitrateSelector(Map<String, Integer> qualityBitratesKbps) {
        this.qualityBitratesKbps = qualityBitratesKbps;
    }

    String selectQuality(double measuredBandwidthKbps) {
        String best = null;
        int bestBitrate = -1;
        String lowestQuality = null;
        int lowestBitrate = Integer.MAX_VALUE;

        for (Map.Entry<String, Integer> entry : qualityBitratesKbps.entrySet()) {
            int bitrate = entry.getValue();
            if (bitrate < lowestBitrate) {
                lowestBitrate = bitrate;
                lowestQuality = entry.getKey(); // track the lowest quality as a fallback
            }
            if (bitrate <= measuredBandwidthKbps && bitrate > bestBitrate) {
                bestBitrate = bitrate;
                best = entry.getKey(); // the highest quality that still comfortably fits
            }
        }

        return (best != null) ? best : lowestQuality; // fall back to the lowest quality rather than nothing at all
    }
}
```

**python**

```python
class LiveTranscodePipeline:
    # Enforces a strict per-segment latency budget for live transcoding: a
    # segment finishing within budget is distributed on time, one that misses
    # it is dropped rather than allowed to delay the live stream further.
    def __init__(self, latency_budget_millis):
        self.latency_budget_millis = latency_budget_millis

    def process_segment(self, segment_id, captured_at, transcoding_completed_at):
        latency = transcoding_completed_at - captured_at
        if latency <= self.latency_budget_millis:
            return f"ON_TIME, latency={latency}ms, distributed immediately"
        else:
            return f"DROPPED, latency={latency}ms exceeds the {self.latency_budget_millis}ms budget"


class AdaptiveBitrateSelector:
    # Selects the highest quality rendition whose bitrate still comfortably
    # fits within a viewer's currently measured bandwidth, falling back to
    # the lowest available quality if even that does not fit, rather than
    # showing nothing at all.
    def __init__(self, quality_bitrates_kbps):
        self.quality_bitrates_kbps = quality_bitrates_kbps  # quality label -> required bitrate

    def select_quality(self, measured_bandwidth_kbps):
        best = None
        best_bitrate = -1
        lowest_quality = None
        lowest_bitrate = float('inf')

        for quality, bitrate in self.quality_bitrates_kbps.items():
            if bitrate < lowest_bitrate:
                lowest_bitrate = bitrate
                lowest_quality = quality  # track the lowest quality as a fallback
            if bitrate <= measured_bandwidth_kbps and bitrate > best_bitrate:
                best_bitrate = bitrate
                best = quality  # the highest quality that still comfortably fits

        return best if best is not None else lowest_quality  # fall back to the lowest quality rather than nothing at all


def main():
    pipeline = LiveTranscodePipeline(4000)  # 4 second latency budget

    # Segment 1: captured at t=1000, finishes transcoding at t=3500 (2500ms latency): within budget.
    print("Segment 1:", pipeline.process_segment("seg-1", 1000, 3500))

    # Segment 2: captured at t=1000, finishes transcoding at t=6000 (5000ms latency): exceeds budget.
    print("Segment 2:", pipeline.process_segment("seg-2", 1000, 6000))

    # Adaptive bitrate selection.
    qualities = {"1080p": 6000, "720p": 3000, "480p": 1500, "360p": 800}
    selector = AdaptiveBitrateSelector(qualities)

    print("Viewer with 5000 kbps selects:", selector.select_quality(5000))
    print("Viewer with 7000 kbps selects:", selector.select_quality(7000))
    print("Viewer with 500 kbps (very poor connection) selects:", selector.select_quality(500))

    print("Same viewer, bandwidth drops to 1000 kbps, next segment selects:", selector.select_quality(1000))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <string>
#include <climits>
using namespace std;

// Enforces a strict per-segment latency budget for live transcoding: a
// segment finishing within budget is distributed on time, one that misses
// it is dropped rather than allowed to delay the live stream further.
class LiveTranscodePipeline {
public:
    LiveTranscodePipeline(long latencyBudgetMillis) : latencyBudgetMillis(latencyBudgetMillis) {}

    string processSegment(const string& segmentId, long capturedAt, long transcodingCompletedAt) {
        long latency = transcodingCompletedAt - capturedAt;
        if (latency <= latencyBudgetMillis) {
            return "ON_TIME, latency=" + to_string(latency) + "ms, distributed immediately";
        } else {
            return "DROPPED, latency=" + to_string(latency) + "ms exceeds the " + to_string(latencyBudgetMillis) + "ms budget";
        }
    }

private:
    long latencyBudgetMillis;
};

// Selects the highest quality rendition whose bitrate still comfortably fits
// within a viewer's currently measured bandwidth, falling back to the lowest
// available quality if even that does not fit, rather than showing nothing at all.
class AdaptiveBitrateSelector {
public:
    AdaptiveBitrateSelector(const map<string, int>& qualityBitratesKbps) : qualityBitratesKbps(qualityBitratesKbps) {}

    string selectQuality(double measuredBandwidthKbps) {
        string best = "";
        int bestBitrate = -1;
        string lowestQuality = "";
        int lowestBitrate = INT_MAX;

        for (const auto& entry : qualityBitratesKbps) {
            int bitrate = entry.second;
            if (bitrate < lowestBitrate) {
                lowestBitrate = bitrate;
                lowestQuality = entry.first; // track the lowest quality as a fallback
            }
            if (bitrate <= measuredBandwidthKbps && bitrate > bestBitrate) {
                bestBitrate = bitrate;
                best = entry.first; // the highest quality that still comfortably fits
            }
        }

        return !best.empty() ? best : lowestQuality; // fall back to the lowest quality rather than nothing at all
    }

private:
    map<string, int> qualityBitratesKbps; // quality label -> required bitrate
};

int main() {
    LiveTranscodePipeline pipeline(4000); // 4 second latency budget

    // Segment 1: captured at t=1000, finishes transcoding at t=3500 (2500ms latency): within budget.
    cout << "Segment 1: " << pipeline.processSegment("seg-1", 1000, 3500) << endl;

    // Segment 2: captured at t=1000, finishes transcoding at t=6000 (5000ms latency): exceeds budget.
    cout << "Segment 2: " << pipeline.processSegment("seg-2", 1000, 6000) << endl;

    // Adaptive bitrate selection. Using a map keeps qualities ordered by bitrate ascending.
    map<string, int> qualities = {{"360p", 800}, {"480p", 1500}, {"720p", 3000}, {"1080p", 6000}};
    AdaptiveBitrateSelector selector(qualities);

    cout << "Viewer with 5000 kbps selects: " << selector.selectQuality(5000) << endl;
    cout << "Viewer with 7000 kbps selects: " << selector.selectQuality(7000) << endl;
    cout << "Viewer with 500 kbps (very poor connection) selects: " << selector.selectQuality(500) << endl;

    cout << "Same viewer, bandwidth drops to 1000 kbps, next segment selects: " << selector.selectQuality(1000) << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: real-time, latency-budget-enforced transcoding of every live segment into multiple quality levels, distributed through a CDN, with each viewer's player adaptively selecting the best sustainable quality.
- Capacity: tens of thousands of concurrent live streams, a single popular stream drawing hundreds of thousands of viewers, and low-single-digit-second end-to-end latency targets.
- The core techniques: latency-budget-enforced live transcoding and adaptive bitrate selection, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a short-lived, concurrent-stream-scaled segment and rendition store, a fundamentally different growth pattern from on-demand video's permanent records.
- End-to-end workflows: a normal live segment flow and an adaptive playback flow, both traced as sequence diagrams.
- Consistency: approximate, few-seconds-apart viewer synchronization and approximate viewer counts, neither needing strong, exact consistency at this scale.
- Trade-offs: strict latency budget with segment dropping versus no budget with unbounded latency drift versus offline pre-transcoding like on-demand video, compared directly on end-to-end latency and behavior under transcoding pressure.
