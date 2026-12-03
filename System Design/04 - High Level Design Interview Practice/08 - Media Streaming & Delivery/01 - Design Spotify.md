# Design Spotify

*High Level Design Interview Practice › Media Streaming & Delivery*

Difficulty: **Hard** · Asked: **High** · Companies: Spotify, Apple, Amazon · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-spotify

## 1. Problem Statement

Design a music streaming platform like Spotify, letting listeners stream tracks instantly from a catalog of tens of millions of songs, download tracks for offline listening, and accurately, fairly counting which plays actually qualify as a genuine, royalty-payable stream. This category's other designs already cover video transcoding and CDN delivery in depth, so this design centers on what is genuinely distinct about music streaming: a play only becomes real money owed to an artist once it meets a genuine minimum listening threshold, and a rapid, repeated restart of the same track must never be allowed to multiply that payout.

![A completed listen only counts as a billable stream if it met the minimum qualifying duration and was not a rapid, repeated replay of the same track by the same listener](../images/design-spotify/1785396017684-580370303.png)

The technique that makes royalty accounting both fair and fraud-resistant is a two-part qualification check on every completed listen, a minimum listen-duration threshold, and a per-listener, per-track cooldown window between counted plays, so a genuine, meaningful listen counts exactly once, while a quick skip or a rapid, repeated restart does not inflate what an artist is actually owed.

---

## 2. Functional Requirements

A listener should be able to search for and instantly play any track in the catalog. A listener should be able to download tracks for offline listening, playable without a network connection for a limited time. A completed listen should be evaluated against a minimum qualifying duration before counting toward a track's royalty-payable stream count. A rapid, repeated replay of the same track by the same listener within a short window should not count as an additional billable stream.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first is the genuinely hard, real-money problem this design centers on.

![Fair, fraud-resistant royalty accounting, reliable offline playback, instant playback start, massive concurrent streaming volume, and licensed content protection](../images/design-spotify/1785230184596-506556146.png)

Fair, fraud-resistant royalty accounting means a rapid, repeated restart of the same track must never be allowed to multiply what an artist is actually paid for it. Reliable offline playback means downloaded music should keep working without a network connection, but only within real, enforced limits tied to an active subscription. Instant playback start means tapping play has to begin audio almost immediately, never with a visible, frustrating delay. Massive concurrent streaming volume means the platform serves millions of simultaneous streams across a catalog of tens of millions of tracks. And licensed content protection means downloaded, offline content must stay tied to a genuine, currently active subscription, not become permanently, freely usable the moment it is downloaded.

---

## 4. Clarifying Questions

- What minimum listen duration should qualify a play as a genuine, royalty-payable stream?
- How long should the anti-abuse cooldown window be between two counted plays of the same track by the same listener?
- Is audio transcoding and CDN delivery itself in scope in depth, or can this design assume the same underlying pipeline this category's other video-streaming designs already cover?
- How long should an offline download's license remain valid before requiring the listener to reconnect and confirm an active subscription?
- Is personalized recommendation, such as a weekly discovery playlist, in scope for this design, or handled by a separate system?

---

## 5. Assumptions & Constraints

This design assumes audio encoding, storage, and CDN delivery reuse the same underlying pipeline this category's other media-streaming designs already cover, and focuses instead on what is genuinely unique here, royalty-qualifying play accounting and offline licensing. A play is assumed to qualify as billable only once it reaches a configured minimum listen duration, and a per-user, per-track cooldown window is assumed to prevent a rapid, repeated replay from counting as more than one stream within that window. Personalized recommendation is assumed to reuse the same two-stage retrieve-then-rank approach this project's discovery-driven feed design already covers, rather than being re-derived here.

---

## 6. Capacity Estimation

A platform at real scale might hold tens of millions of tracks, serving millions of concurrent streams at peak. An individual audio file is typically only a few megabytes, dramatically smaller than a video file, which meaningfully changes the CDN and storage cost profile compared to this category's video-focused designs. The set of plays that actually qualify as billable royalty streams is a real, filtered subset of total raw play attempts, since quick skips and rapid replays are deliberately excluded from that count.

![Tens of millions of tracks in the catalog, millions of concurrent streams at peak, audio files a few megabytes each, and qualifying royalty streams as a filtered, smaller subset of total raw plays](../images/design-spotify/1785230186269-184958740.png)

---

## 7. High-Level Architecture

A listener's playback request is served through the playback service and an audio CDN, while a play tracker records each session's actual listen duration. Once a session ends, a royalty qualification engine checks that duration against the minimum threshold and the listener's own recent play history for that track before recording it in the royalty ledger. Separately, downloading a track for offline listening issues a time-limited license that must be periodically refreshed while the listener remains online and subscribed.

![Playback is served through the CDN while a play tracker records listen duration, feeding a royalty qualification engine that decides whether a completed play actually counts; offline downloads are separately governed by a time-limited, refreshable license](../images/design-spotify/1785230187767-731585036.png)

### 7.1 Royalty Qualification

A completed listen only becomes eligible to count as a billable stream once its actual duration reaches a configured minimum threshold, a quick skip well short of that threshold is simply never counted at all, regardless of how many times it happens.

![A completed listen is checked against a minimum qualifying duration; a quick skip well short of it is never counted as a billable stream](../images/design-spotify/1785230189347-965012835.png)

### 7.2 Anti-Abuse Cooldown

Even a listen that meets the minimum duration is only counted if enough time has passed since that same listener's last counted play of that same track, preventing a rapid, repeated restart from artificially multiplying a track's royalty payout within a short window.

![A qualifying listen is only counted if the anti-abuse cooldown window has passed since the same listener's last counted play of the same track, otherwise it is not counted again](../images/design-spotify/1785230190943-438944129.png)

### 7.3 Offline Licensing

A downloaded track is issued a license with a limited expiry, checked locally during offline playback with no network required at all. Reconnecting and confirming an active subscription before that expiry refreshes the license; failing to do so lets it simply expire, cleanly stopping offline playback until the listener reconnects.

![A downloaded track's license has a limited expiry checked locally during offline playback; reconnecting before expiry and confirming an active subscription refreshes it, otherwise it expires cleanly](../images/design-spotify/1785396017688-406406054.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Playback Service | Serves audio streams to listeners | The entry point for actually listening to any track | Scales horizontally, stateless |
| Audio CDN | Delivers audio content from locations close to each listener | Playback needs to start almost instantly regardless of listener location | Scales via CDN edge caching, reused from this project's other streaming designs |
| Play Event Tracker | Records each playback session's actual listen duration | The raw signal royalty qualification is ultimately decided from | Scales with concurrent stream volume |
| Royalty Qualification Engine | Decides whether a completed listen counts as a billable stream | This is where fair, fraud-resistant royalty accounting is actually enforced | Scales with completed-play volume, partitioned by listener |
| Offline License Service | Issues and refreshes time-limited licenses for downloaded content | Keeps offline playback tied to a genuinely active subscription | Scales with download and check-in volume |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /tracks/:trackId/play | POST | Begin streaming a track |
| /tracks/:trackId/play-ended | POST | Report a completed playback session's actual listen duration |
| /tracks/:trackId/download | POST | Download a track for offline listening, issuing a license |
| /licenses/:licenseId/refresh | POST | Refresh an offline license while the listener remains online and subscribed |

Reporting a completed session's listen duration is deliberately a separate call from starting playback, since royalty qualification genuinely depends on how the session actually ended, not merely that it began.

---

## 10. Database Design

![Track, PlayEvent recording a session's listen duration and whether it counted as billable, and OfflineLicense tracking a downloaded track's expiry per listener](../images/design-spotify/1785230194829-297599089.png)

PlayEvent's own countedAsBillable flag is set once, at qualification time, and never revisited, giving royalty reporting a clear, auditable record of exactly which plays actually counted and why.

---

## 11. Data Modeling Decisions

The anti-abuse cooldown is tracked per listener, per track, rather than globally per track, since the fraud pattern it guards against is specifically one listener rapidly replaying one track, not simply a track being generally popular with many different listeners. Offline licenses are modeled with an explicit expiry timestamp rather than a remaining duration, letting a refresh simply extend that timestamp rather than needing to track elapsed offline time separately.

---

## 12. High-Level Data Flow

### 12.1 Play Flow

![A completed playback session's listen duration is checked against the minimum threshold and the anti-abuse cooldown before deciding whether it counts as a billable stream](../images/design-spotify/1785230196611-17587712.png)

### 12.2 License Refresh Flow

![An offline listener periodically checks in to refresh their license's expiry while still subscribed, or the license simply expires if they never reconnect in time](../images/design-spotify/1785230198198-718060612.png)

---

## 13. Detailed Workflows

The happy path is the play flow above, a genuine, full listen cleanly counted as a billable stream. The workflow worth walking through separately is a listener rapidly restarting the same track several times in quick succession, the first genuine listen counts normally, but each subsequent restart within the cooldown window is correctly excluded from the royalty count, even if each individual restart itself would have otherwise met the minimum duration threshold on its own.

---

## 14. Caching Strategy

![A track's audio already cached at a nearby CDN edge is served instantly; one not yet cached is fetched from origin storage once and cached at the edge for subsequent listeners](../images/design-spotify/1785230199712-877483526.png)

Audio's dramatically smaller file size compared to video means a given CDN edge can cache a much larger fraction of the popular catalog at once, making edge caching an even higher-leverage optimization here than in this category's video-focused designs.

---

## 15. Message Queues & Async Processing

![A completed playback session's final listen duration is queued and processed by workers that apply royalty qualification and update the ledger](../images/design-spotify/1785230201178-589753956.png)

Queuing royalty qualification processing keeps it from ever adding latency to the actual playback experience, a listener never waits on royalty accounting logic before their next track starts.

---

## 16. Load Balancing Strategy

![A play event is routed by hashing the listener's user id, so every event for one listener is handled consistently, keeping the anti-abuse cooldown check local and fast](../images/design-spotify/1785230202662-689645979.png)

Partitioning by listener, rather than by track, is what lets the per-listener, per-track cooldown check stay a fast, local lookup, since it always depends on one specific listener's own recent play history.

---

## 17. Scaling Strategy

![A growing play event backlog or rising CDN origin load triggers adding more royalty processing workers or CDN edge capacity](../images/design-spotify/1785396017686-568687153.png)

Royalty qualification processing and CDN delivery scale independently of each other, letting a spike in concurrent streaming during peak hours be absorbed by adding edge capacity without needing to simultaneously scale the comparatively lighter royalty accounting pipeline.

---

## 18. Database Scaling

The play event and royalty ledger stores are partitioned by listener and scale as a large, append-heavy record, since every single playback session generates an entry regardless of whether it ultimately qualifies as billable. Offline license records are comparatively small and infrequently updated, easily replicated widely.

---

## 19. Consistency & Availability

![Whether a track actually plays right now for a listener is immediate and responsive, entirely independent of royalty accounting timing; a track's exact, final qualifying stream count for a royalty period is reconciled over that period, not required to be instantly exact](../images/design-spotify/1785230205829-339042686.png)

This split is exactly what keeps the listening experience fast regardless of how royalty accounting is actually processed behind the scenes, a listener never perceives any delay related to whether their play will eventually be counted as billable.

---

## 20. Reliability & Fault Tolerance

![An offline client failing to reconnect before its license expires simply stops offline playback for that content cleanly, rather than failing unpredictably, and reconnecting with an active subscription immediately restores it](../images/design-spotify/1785230207411-650969166.png)

Treating a lapsed offline license as a clean, expected state rather than an error is what keeps the offline experience predictable, a listener always knows exactly why offline playback stopped and exactly what restores it.

---

## 21. Security Considerations

![Downloaded, offline audio content is checked against a currently valid license before playback; expired or invalid content is blocked outright](../images/design-spotify/1785396018028-818572423.png)

Licensed content protection for offline downloads is this design's defining security concern, distinct from every other category's angle in this project, since downloaded audio genuinely lives on a listener's own device, making a real, enforced tie back to an active subscription the only thing preventing indefinite, unauthorized use after a subscription lapses.

---

## 22. Monitoring & Observability

The ratio of qualifying to total raw play attempts, tracked per track and in aggregate, is a useful signal for both royalty accuracy and potential fraud, an unusual spike in short, non-qualifying plays for one specific track can indicate exactly the kind of rapid-replay abuse this design is built to resist. Offline license expiry and refresh rates are worth watching too, an unusually high expiry rate might indicate a licensing or connectivity issue worth investigating.

---

## 23. Bottlenecks & Single Points of Failure

![An extremely popular new release generating a massive simultaneous streaming spike, royalty qualification processing falling behind during peak listening hours, and coordinated fraudulent replay activity attempting to inflate a track's royalty payout](../images/design-spotify/1785230210665-629289920.png)

The third of these is exactly why the anti-abuse cooldown exists as a structural part of qualification logic itself, rather than as a separate, after-the-fact fraud review process, catching the pattern at the moment of counting is far more reliable than trying to detect and reverse fraudulent payouts after they have already happened.

---

## 24. Trade-Offs

| Approach | Fraud resistance | Royalty fairness for genuine listens | Where it breaks down |
|---|---|---|---|
| Minimum duration plus per-user-per-track cooldown | Strong, directly resists rapid-replay abuse | Fair, a genuine full listen always counts | Requires choosing sensible threshold and cooldown values |
| Count every play start, no duration or cooldown check | None, trivially inflated by rapid replays | Simple to implement | A track's royalty count can be manipulated arbitrarily by anyone willing to spam replays |
| Require a full, complete listen with no skipping at all to count | Very strong | Overly strict, penalizes a genuine listener who simply skips near the very end | Undercounts real, legitimate listening behavior |

> A minimum duration combined with a per-listener, per-track cooldown is the right default because it resists the specific, well known abuse pattern, rapid replay, without punishing an ordinary listener's completely normal behavior of occasionally skipping a track before its very end.

---

## 25. Cost Optimization

Audio's small file size compared to video is itself a major cost advantage across storage and CDN delivery for this entire category. Queuing royalty qualification processing, rather than computing it synchronously during playback, avoids that accounting work ever competing with the platform's actual, latency-sensitive streaming path.

---

## 26. Edge Cases

- A listener skips a track after only a few seconds, correctly never counted as a billable stream regardless of how many times it happens.
- A listener genuinely replays a favorite track after the cooldown window has fully passed, correctly counted as a separate, new billable stream.
- An offline listener's subscription lapses while they are disconnected, correctly resulting in their license failing to refresh and offline playback stopping once its expiry is reached.
- Two different listeners each play the exact same track at the exact same time, correctly evaluated and counted entirely independently of one another.

---

## 27. Production Considerations

A change to the minimum qualifying duration or anti-abuse cooldown values needs careful, gradual rollout with real monitoring of qualifying-stream rates, since these constants directly determine real royalty payouts to real artists. Offline license logic changes deserve equal caution, a bug that fails to properly expire an invalid license risks unauthorized, unpaid-for offline access continuing indefinitely.

---

## 28. Future Improvements

More sophisticated fraud detection, correlating unusual play patterns across many different tracks and accounts rather than only a single-track cooldown, would catch subtler, more coordinated forms of stream manipulation. Adaptive, listening-behavior-aware qualification thresholds, rather than one fixed platform-wide minimum duration, could better reflect genuinely different listening norms across different music genres and track lengths.

---

## 29. Follow-Up Questions

- How would you detect a more sophisticated, coordinated stream manipulation pattern spanning many different tracks and accounts?
- How would you choose a sensible, fair minimum qualifying duration across tracks of very different natural lengths?
- How would you design offline license refresh to gracefully handle a listener with genuinely unreliable, intermittent connectivity, without either prematurely expiring or leaving a lapsed subscription usable too long?

---

## 30. Final Architecture Diagram

![The complete system: playback is served through an audio CDN while a play tracker feeds royalty qualification logic deciding which plays actually count, and offline downloads are governed by a separately refreshable, time-limited license, all watched by monitoring](../images/design-spotify/1785230212467-314705791.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of royalty-qualifying stream counting, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating a genuine listen correctly counted, a rapid replay within the cooldown window correctly excluded, a later replay after the cooldown correctly counted as a new stream, a too-short skip never counted, and a different listener's play evaluated entirely independently.

**java**

```java
public class Main {
    public static void main(String[] args) {
        StreamCounter counter = new StreamCounter(30, 120); // 30s minimum duration, 120s anti-abuse cooldown

        // User U's first, genuine full listen of track T at time 0, 45 seconds long: qualifies, no prior play.
        System.out.println("U plays T at t=0 for 45s: " + counter.recordPlay("U", "T", 0, 45));

        // User U replays T at t=60 (only 60s after the last counted play) for 40s: meets duration, but within cooldown.
        System.out.println("U plays T at t=60 for 40s (too soon): " + counter.recordPlay("U", "T", 60, 40));

        // User U replays T at t=200 (200s after the last COUNTED play at t=0, past the 120s cooldown) for 35s: counted.
        System.out.println("U plays T at t=200 for 35s (cooldown passed): " + counter.recordPlay("U", "T", 200, 35));

        // User U skips T at t=250 after only 10 seconds: never counted, regardless of cooldown.
        System.out.println("U plays T at t=250 for 10s (too short): " + counter.recordPlay("U", "T", 250, 10));

        // A different user V plays the same track T at t=5 for 40s: evaluated entirely independently of U.
        System.out.println("V plays T at t=5 for 40s (different user): " + counter.recordPlay("V", "T", 5, 40));

        System.out.println("Total qualifying, billable streams: " + counter.qualifyingStreamCount());
    }
}

// Decides whether a completed listen counts as a billable, royalty-qualifying
// stream: it must meet a minimum listen duration, and must not be a rapid
// repeat of the same track by the same user within an anti-abuse cooldown window.
class StreamCounter {
    private final int minQualifyingSeconds;
    private final long cooldownSeconds;
    private final java.util.Map<String, Long> lastCountedPlayAt = new java.util.HashMap<>(); // "user:track" -> last counted play time
    private int qualifyingStreamCount = 0;

    StreamCounter(int minQualifyingSeconds, long cooldownSeconds) {
        this.minQualifyingSeconds = minQualifyingSeconds;
        this.cooldownSeconds = cooldownSeconds;
    }

    boolean recordPlay(String userId, String trackId, long startedAt, int listenDurationSeconds) {
        if (listenDurationSeconds < minQualifyingSeconds) {
            return false; // too short to ever qualify as a billable stream, regardless of cooldown
        }

        String key = userId + ":" + trackId;
        Long lastCounted = lastCountedPlayAt.get(key);
        if (lastCounted != null && (startedAt - lastCounted) < cooldownSeconds) {
            return false; // meets duration, but too soon after this same user's last counted play of this track
        }

        lastCountedPlayAt.put(key, startedAt); // record this as the new last counted play for this user and track
        qualifyingStreamCount++;
        return true;
    }

    int qualifyingStreamCount() {
        return qualifyingStreamCount;
    }
}
```

**python**

```python
class StreamCounter:
    # Decides whether a completed listen counts as a billable, royalty-qualifying
    # stream: it must meet a minimum listen duration, and must not be a rapid
    # repeat of the same track by the same user within an anti-abuse cooldown window.
    def __init__(self, min_qualifying_seconds, cooldown_seconds):
        self.min_qualifying_seconds = min_qualifying_seconds
        self.cooldown_seconds = cooldown_seconds
        self.last_counted_play_at = {}  # "user:track" -> last counted play time
        self.qualifying_stream_count_value = 0

    def record_play(self, user_id, track_id, started_at, listen_duration_seconds):
        if listen_duration_seconds < self.min_qualifying_seconds:
            return False  # too short to ever qualify as a billable stream, regardless of cooldown

        key = f"{user_id}:{track_id}"
        last_counted = self.last_counted_play_at.get(key)
        if last_counted is not None and (started_at - last_counted) < self.cooldown_seconds:
            return False  # meets duration, but too soon after this same user's last counted play of this track

        self.last_counted_play_at[key] = started_at  # record this as the new last counted play for this user and track
        self.qualifying_stream_count_value += 1
        return True

    def qualifying_stream_count(self):
        return self.qualifying_stream_count_value


def main():
    counter = StreamCounter(30, 120)  # 30s minimum duration, 120s anti-abuse cooldown

    # User U's first, genuine full listen of track T at time 0, 45 seconds long: qualifies, no prior play.
    print("U plays T at t=0 for 45s:", counter.record_play("U", "T", 0, 45))

    # User U replays T at t=60 (only 60s after the last counted play) for 40s: meets duration, but within cooldown.
    print("U plays T at t=60 for 40s (too soon):", counter.record_play("U", "T", 60, 40))

    # User U replays T at t=200 (200s after the last COUNTED play at t=0, past the 120s cooldown) for 35s: counted.
    print("U plays T at t=200 for 35s (cooldown passed):", counter.record_play("U", "T", 200, 35))

    # User U skips T at t=250 after only 10 seconds: never counted, regardless of cooldown.
    print("U plays T at t=250 for 10s (too short):", counter.record_play("U", "T", 250, 10))

    # A different user V plays the same track T at t=5 for 40s: evaluated entirely independently of U.
    print("V plays T at t=5 for 40s (different user):", counter.record_play("V", "T", 5, 40))

    print("Total qualifying, billable streams:", counter.qualifying_stream_count())


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

// Decides whether a completed listen counts as a billable, royalty-qualifying
// stream: it must meet a minimum listen duration, and must not be a rapid
// repeat of the same track by the same user within an anti-abuse cooldown window.
class StreamCounter {
public:
    StreamCounter(int minQualifyingSeconds, long cooldownSeconds)
        : minQualifyingSeconds(minQualifyingSeconds), cooldownSeconds(cooldownSeconds), qualifyingStreamCountValue(0) {}

    bool recordPlay(const string& userId, const string& trackId, long startedAt, int listenDurationSeconds) {
        if (listenDurationSeconds < minQualifyingSeconds) {
            return false; // too short to ever qualify as a billable stream, regardless of cooldown
        }

        string key = userId + ":" + trackId;
        auto it = lastCountedPlayAt.find(key);
        if (it != lastCountedPlayAt.end() && (startedAt - it->second) < cooldownSeconds) {
            return false; // meets duration, but too soon after this same user's last counted play of this track
        }

        lastCountedPlayAt[key] = startedAt; // record this as the new last counted play for this user and track
        qualifyingStreamCountValue++;
        return true;
    }

    int qualifyingStreamCount() {
        return qualifyingStreamCountValue;
    }

private:
    int minQualifyingSeconds;
    long cooldownSeconds;
    map<string, long> lastCountedPlayAt; // "user:track" -> last counted play time
    int qualifyingStreamCountValue;
};

int main() {
    StreamCounter counter(30, 120); // 30s minimum duration, 120s anti-abuse cooldown

    // User U's first, genuine full listen of track T at time 0, 45 seconds long: qualifies, no prior play.
    cout << "U plays T at t=0 for 45s: " << (counter.recordPlay("U", "T", 0, 45) ? "true" : "false") << endl;

    // User U replays T at t=60 (only 60s after the last counted play) for 40s: meets duration, but within cooldown.
    cout << "U plays T at t=60 for 40s (too soon): " << (counter.recordPlay("U", "T", 60, 40) ? "true" : "false") << endl;

    // User U replays T at t=200 (200s after the last COUNTED play at t=0, past the 120s cooldown) for 35s: counted.
    cout << "U plays T at t=200 for 35s (cooldown passed): " << (counter.recordPlay("U", "T", 200, 35) ? "true" : "false") << endl;

    // User U skips T at t=250 after only 10 seconds: never counted, regardless of cooldown.
    cout << "U plays T at t=250 for 10s (too short): " << (counter.recordPlay("U", "T", 250, 10) ? "true" : "false") << endl;

    // A different user V plays the same track T at t=5 for 40s: evaluated entirely independently of U.
    cout << "V plays T at t=5 for 40s (different user): " << (counter.recordPlay("V", "T", 5, 40) ? "true" : "false") << endl;

    cout << "Total qualifying, billable streams: " << counter.qualifyingStreamCount() << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: CDN-delivered playback feeding a play tracker and royalty qualification engine, with offline downloads governed by a separately refreshable, time-limited license.
- Capacity: tens of millions of tracks, millions of concurrent streams at peak, and audio's dramatically smaller file size compared to video.
- The core technique: royalty-qualifying stream counting, minimum listen duration plus an anti-abuse cooldown, worked through with a real, verified implementation in Java, Python, and C++.
- Database: a listener-partitioned, append-heavy play event and royalty ledger store, alongside a small, expiry-tracked offline license store.
- End-to-end workflows: a normal play-and-qualify flow and an offline license refresh flow, both traced as sequence diagrams.
- Consistency: immediate, responsive playback entirely independent of royalty accounting timing, with royalty counts reconciled over a full period rather than required to be instantly exact.
- Trade-offs: minimum duration plus per-user-per-track cooldown versus counting every play start versus requiring a full, complete listen, compared directly on fraud resistance and fairness for genuine listens.
