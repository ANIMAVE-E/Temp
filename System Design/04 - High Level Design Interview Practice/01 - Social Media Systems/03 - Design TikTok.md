# Design TikTok

*High Level Design Interview Practice › Social Media Systems*

Difficulty: **Hard** · Asked: **Medium** · Companies: ByteDance, Instagram, Snap · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-tiktok

## 1. Problem Statement

Design a short-video platform like TikTok, centered on a For You feed that shows an endless stream of short videos a viewer swipes through, one after another. Unlike the news feed problem earlier in this project, which showed posts from accounts a user explicitly follows, this feed's defining trait is that most of what a viewer sees comes from creators they have never followed at all, driven instead by a recommendation system inferring their interests from behavior, primarily how long they actually watch, rather than from a social graph.The technique that makes this both relevant and fast at massive scale is a two-stage retrieve-then-rank recommendation pipeline, a lightweight candidate generation stage narrows hundreds of millions of videos down to a few hundred plausible ones, and only then does a heavier ranking model spend real computation scoring that much smaller set.

---

## 2. Functional Requirements

A user should be able to upload a short video, which is processed and becomes eligible for recommendation once it clears content moderation. A viewer should be able to open a For You feed and continuously swipe through an endless stream of recommended videos. The system should learn from implicit signals, primarily watch time and completion, rather than requiring explicit likes to understand what a viewer is interested in. A video already shown to a viewer in their current session should not be shown to them again in that same session.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first is what most separates this design from every prior feed-style problem in this project.

![Discovery over the social graph, responsiveness to recent behavior, seamless and instant swiping, scalable recommendation at massive corpus size, and content safety before recommendation](../images/design-tiktok/1785207921329-741914104.png)

Discovery over the social graph means most of what a viewer sees genuinely has nothing to do with who they follow, unlike a social news feed. Responsiveness to recent behavior means what a viewer just watched should meaningfully influence what they see next, even within the same session, not only in some future visit. Seamless, instant swiping means moving to the next video must never feel like a visible loading pause, the client experience depends on it. Scalable recommendation at massive corpus size means scoring every single one of hundreds of millions of eligible videos for every individual feed request is simply not computationally feasible. And content safety before recommendation means a video must clear moderation before it is ever eligible to be shown to anyone at all.

---

## 4. Clarifying Questions

- Is video upload, transcoding, and CDN delivery itself in scope, or can this design assume that pipeline already exists, as covered elsewhere in this project's video-streaming designs?
- What implicit signals should drive recommendation, watch time and completion alone, or also replays, shares, and comments?
- Should session-level de-duplication be strict, never repeating a video in one sitting, or allowed to repeat after some cooldown period?
- Is a social following relationship a factor in ranking at all, or is this feed purely interest-driven with no social graph influence whatsoever?
- How quickly does content moderation need to clear a newly uploaded video before it becomes recommendation-eligible?

---

## 5. Assumptions & Constraints

This design assumes video transcoding, storage, and CDN delivery are handled by the same underlying pipeline this project's other video-streaming designs already cover, and focuses instead on what is genuinely new here, discovery-driven recommendation. Recommendation is assumed to be a two-stage retrieve-then-rank pipeline, a fast candidate generation stage followed by a heavier ranking stage, rather than scoring the full corpus directly. Session-level de-duplication is assumed to be strict, a video already shown in the current session is excluded from candidate generation for the remainder of that session.

---

## 6. Capacity Estimation

A platform at real scale might have hundreds of millions of eligible videos in its corpus at any given time, growing continuously as new uploads clear moderation. A single viewing session generates a continuous stream of feed requests as a user swipes through many videos in quick succession, each request needing to feel instantaneous. Candidate generation narrows that enormous corpus down to a few hundred plausible candidates before any heavier ranking computation runs at all, and watch events, generated on essentially every single video viewed, vastly outnumber explicit signals like likes or comments as the dominant source of interest information.

![Hundreds of millions of eligible videos in the corpus, continuous rapid-fire feed requests per session, candidate generation narrowing to a few hundred before heavy ranking, and watch events dominating as the primary interest signal](../images/design-tiktok/1785207924293-410337399.png)

---

## 7. High-Level Architecture

An uploaded video passes through content moderation before entering the transcoding pipeline and video storage, only becoming eligible for recommendation once cleared. A viewer's feed request goes through candidate generation, narrowing the eligible corpus down using lightweight signals, and a ranking model then scores that smaller candidate set by predicted watch time to produce the final ordered feed. Every watch event flows back through an implicit signal collector that updates the viewer's own interest profile, directly shaping future candidate generation.

![An uploaded video clears moderation before becoming recommendation-eligible; a feed request runs through candidate generation and ranking to produce an ordered feed, while watch events continuously update the viewer's interest profile](../images/design-tiktok/1785207928528-308084202.png)

### 7.1 Candidate Generation

Rather than scoring every eligible video in the corpus for every single feed request, candidate generation uses lightweight signals, a viewer's own interest tags and the watch history of similar viewers, to narrow hundreds of millions of videos down to a few hundred plausible candidates.

![An enormous corpus of eligible videos is narrowed by lightweight signals down to a few hundred plausibly relevant candidates, before any heavier ranking computation runs](../images/design-tiktok/1785207931861-340924077.png)

### 7.2 Ranking

Only the much smaller candidate set produced by candidate generation is passed to a heavier ranking model, which predicts each candidate's likely watch time and completion probability for this specific viewer, producing the final ordered feed for this specific request.

![A heavier ranking model predicts watch time and completion probability for each of a few hundred candidates, producing the final ordered feed](../images/design-tiktok/1785207935166-919633978.png)

### 7.3 Seamless Prefetching

While a viewer is still watching the current video, the client silently prefetches the next several videos in the already-ranked feed, so that whenever the viewer actually swipes, the next video is already locally ready to play instantly.

![The client prefetches the next several videos in the feed while the viewer is still watching the current one, so swiping never triggers a visible loading pause](../images/design-tiktok/1785207941165-730224374.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Upload Service | Accepts a new video upload and hands it to moderation and transcoding | A single, validated entry point for new content | Scales horizontally, stateless |
| Content Moderation | Screens every video before it can ever become recommendation-eligible | Nothing should be recommendable to anyone until it has actually been cleared | Scales with upload volume |
| Candidate Generation | Narrows the eligible corpus to a few hundred plausible candidates per request | Scoring the full corpus for every feed request is not computationally feasible | Scales with feed request volume, partitioned by viewer |
| Ranking Model | Scores and orders a request's candidate set by predicted watch time | This is where recommendation quality actually gets decided | Scales with feed request volume |
| Implicit Signal Collector | Ingests watch and completion events and updates viewer interest profiles | Watch behavior, not explicit likes, is the dominant, most reliable interest signal here | Scales with watch event volume |
| Video Storage and CDN | Holds transcoded video renditions and serves them at low latency | Serves the actual video bytes a ranked feed ultimately plays | Scales via CDN edge caching, shared with this project's other video designs |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /videos | POST | Upload a new video for moderation and processing |
| /feed/foryou | GET | Fetch the next batch of the current viewer's For You feed |
| /watch-events | POST | Report a watch or completion event for a video |

The feed endpoint deliberately returns a batch of already fully-ranked videos rather than a single one at a time, which is exactly what makes client-side prefetching of the next several videos possible without an extra round trip per swipe.

---

## 10. Database Design

![Video, tracking whether it has cleared moderation, WatchEvent recording how much of a video a user actually watched, and InterestProfile summarizing a user's current top interest tags](../images/design-tiktok/1785229329249-367952629.png)

InterestProfile is deliberately a small, continuously-updated summary rather than the full raw watch history, since candidate generation needs to read it on essentially every feed request and cannot afford to reprocess a viewer's entire history each time.

---

## 11. Data Modeling Decisions

Watch events are recorded at a fine enough granularity, watch fraction rather than only a binary watched-or-not flag, to distinguish a video someone watched for one second from one they watched to completion and replayed, a meaningfully different and far stronger interest signal. Video moderation status is modeled as a hard, boolean gate rather than a soft ranking penalty, since an unmoderated video must never be recommendable at all, regardless of any other signal about it.

---

## 12. High-Level Data Flow

### 12.1 For You Feed Flow

![A feed request runs through candidate generation and ranking to produce an ordered batch of videos ready for seamless swiping](../images/design-tiktok/1785229331557-591883991.png)

### 12.2 Implicit Signal Flow

![Watching a video to completion updates the viewer's interest profile, directly shaping future candidate generation](../images/design-tiktok/1785229333613-149884693.png)

---

## 13. Detailed Workflows

The happy path is the For You feed flow above, candidate generation narrows the corpus, ranking orders the result, and the client prefetches ahead for seamless swiping. The workflow worth walking through separately is how quickly behavior actually changes recommendations, a single strong signal, watching one video all the way through and rewatching it, updates the viewer's interest profile promptly enough that the very next batch of candidates already reflects it, which is exactly what makes this feed feel responsive within a single session rather than only improving slowly over days.

---

## 14. Caching Strategy

![A video segment already cached at a nearby CDN edge is served instantly; one that is not yet cached is fetched from origin storage once and cached at the edge for subsequent viewers](../images/design-tiktok/1785207975700-861765317.png)

This is the same CDN edge-caching pattern this project's other video-streaming designs already use, popular videos are watched by an enormous number of viewers, making edge caching a very high-value optimization here as well.

---

## 15. Message Queues & Async Processing

![A watch or completion event is placed on a signal ingestion queue, consumed by workers that update the viewer's interest profile, which candidate generation then reads from](../images/design-tiktok/1785207986266-485196790.png)

Queuing signal processing, rather than updating an interest profile synchronously within the watch-event request itself, keeps reporting a watch event fast regardless of how much downstream signal processing that event ultimately triggers.

---

## 16. Load Balancing Strategy

![A feed request is routed by hashing the viewer's user id, so a given viewer's recent session context is consistently handled by the same recommendation instance](../images/design-tiktok/1785207996357-523818735.png)

Routing consistently by viewer, rather than plain round-robin, lets a recommendation instance keep a viewer's current session's already-shown-video set close at hand without needing a separate lookup on every single request.

---

## 17. Scaling Strategy

![Rising candidate generation or ranking latency triggers adding more instances of whichever stage is falling behind](../images/design-tiktok/1785208034906-104314034.png)

Because candidate generation and ranking are two separate stages with very different computational costs, each can be scaled independently, adding more candidate-generation capacity as the corpus grows, and more ranking capacity as feed request volume grows, without over-provisioning either for the other's needs.

---

## 18. Database Scaling

Interest profiles are small, frequently read, and frequently updated, scaling as a user-partitioned, low-latency store. The video corpus and its moderation status scale as a much larger, read-heavy store that candidate generation continuously queries, growing steadily as new uploads clear moderation.

---

## 19. Consistency & Availability

![What the recommendation model currently believes about a viewer's interests is eventually consistent, updated shortly after a watch event; whether a video is actually eligible to be recommended at all is strongly required, never a soft or approximate gate](../images/design-tiktok/1785208046434-970692915.png)

This mirrors this project's recurring pattern of splitting a soft, best-effort signal, here a rapidly evolving interest profile, from a hard, non-negotiable gate, here content moderation clearance, that must never be bypassed no matter how strong any other signal about a video looks.

---

## 20. Reliability & Fault Tolerance

![If candidate generation is temporarily degraded, the feed falls back to a simpler, cached candidate set, such as currently trending videos, rather than showing an empty or broken feed](../images/design-tiktok/1785208055558-963130419.png)

This fallback is what keeps a viewer's experience gracefully degraded rather than broken when the more sophisticated recommendation path is unavailable, a reasonable, if less personalized, feed is always better than none at all.

---

## 21. Security Considerations

![A newly uploaded video that fails content moderation is never recommendable or publicly viewable at all; one that clears moderation enters the pool candidate generation can actually draw from](../images/design-tiktok/1785208066465-808047403.png)

Content moderation as a hard gate before recommendation eligibility is this design's defining security concern, distinct from every other category's angle in this project, since a recommendation system that can surface harmful content to a massive audience before anyone reviews it is a fundamentally different kind of risk than a technical vulnerability.

---

## 22. Monitoring & Observability

Candidate generation and ranking latency, tracked separately, are the clearest signals of whether the two-stage pipeline is keeping the feed feeling instant. Aggregate watch-completion rate across the platform is worth watching as a broad recommendation-quality signal, a meaningful drop often means something in the pipeline has genuinely regressed, not just ordinary day-to-day variance.

---

## 23. Bottlenecks & Single Points of Failure

![Candidate generation having to search an enormous, constantly growing video corpus, ranking model latency directly delaying every feed request, and a content moderation backlog delaying new videos' eligibility](../images/design-tiktok/1785208079685-378660813.png)

The first of these is directly mitigated by candidate generation's own design, using lightweight, precomputed signals specifically so that narrowing the corpus never means a full, live scan of every eligible video for every single request.

---

## 24. Trade-Offs

| Approach | Latency per feed request | Recommendation quality | Where it breaks down |
|---|---|---|---|
| Two-stage retrieve-then-rank | Low, ranking only ever scores a few hundred candidates | High, a heavier model can afford to run on the narrowed set | Candidate generation itself must not systematically exclude genuinely good videos |
| Score the entire corpus directly for every request | Extremely high, infeasible at real corpus size | Highest possible in theory | Computationally infeasible at hundreds of millions of videos |
| Follow-graph-based feed, like a traditional social feed | Low | Limited to accounts already followed | Misses the platform's entire discovery premise, most great content comes from unfollowed creators |

> The two-stage pipeline is the right default because it is the only approach that keeps both genuine recommendation quality and real-time feed latency achievable at once, at real corpus scale, a single-stage design is forced to sacrifice one or the other.

---

## 25. Cost Optimization

Candidate generation itself is the largest cost optimization in this design, converting an otherwise infeasible full-corpus scoring problem into a small, affordable ranking problem. CDN edge caching for popular videos, shared with this project's other video-streaming designs, avoids repeatedly serving the same, most-watched content from origin storage.

---

## 26. Edge Cases

- A brand-new viewer with no watch history yet opens their feed, correctly falling back to a reasonable, less-personalized candidate set such as trending videos.
- A video is later found to violate moderation policy after already being recommended to some viewers, correctly removed from eligibility immediately rather than continuing to be recommendable.
- A viewer rapidly swipes through many videos faster than they can meaningfully be watched, correctly still de-duplicated within the session even though little genuine signal was collected from them.
- Candidate generation temporarily returns too few candidates to fill a full feed batch, correctly supplemented by the fallback trending set rather than returning an incomplete feed.

---

## 27. Production Considerations

A change to the ranking model needs careful, gradual rollout with real before-and-after watch-time measurement, since a regression here directly affects what every viewer sees on every single swipe. Changes to content moderation rules need particularly careful, monitored rollout too, since either an overly permissive or an overly restrictive change has real, immediate consequences for what becomes recommendation-eligible platform-wide.

---

## 28. Future Improvements

Richer candidate generation signals, incorporating video content embeddings for genuine content-based similarity rather than only tag matching and collaborative signals, would likely surface more relevant candidates than today's simpler approach. Cross-session interest decay, gradually reducing the weight of an old interest signal that a viewer has clearly moved on from, would keep long-term recommendations feeling current rather than anchored to stale behavior.

---

## 29. Follow-Up Questions

- How would you design candidate generation to use content embeddings rather than only tag-based matching?
- How would you measure whether a change to the ranking model actually improved recommendation quality, not just watch time?
- How would you handle a viral video whose engagement briefly spikes so hard that ranking is heavily influenced by very recent, possibly not yet fully representative signals?

---

## 30. Final Architecture Diagram

![The complete system: an uploaded video clears moderation before entering the corpus, a feed request runs through candidate generation and ranking to produce an ordered feed, and watch events continuously update the viewer's interest profile, all watched by monitoring](../images/design-tiktok/1785396016789-136272180.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of two-stage candidate generation and ranking with session-level de-duplication, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating candidate generation correctly excluding an irrelevant high-scoring video, ranking correctly ordering the remaining candidates by predicted watch time, and a second feed request correctly excluding already-shown videos.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        List<Video> corpus = Arrays.asList(
            new Video("V1", Arrays.asList("dance", "music"), 0.8),
            new Video("V2", Arrays.asList("comedy"), 0.9),
            new Video("V3", Arrays.asList("dance"), 0.6),
            new Video("V4", Arrays.asList("cooking"), 0.95), // highest raw score, but not relevant to this viewer
            new Video("V5", Arrays.asList("music"), 0.7)
        );

        UserProfile user = new UserProfile("user-U", new HashSet<>(Arrays.asList("dance", "music")));
        RecommendationService recommender = new RecommendationService();

        // First feed request: expect V1 and V5 (highest scores among relevant candidates), never V4.
        List<Video> firstFeed = recommender.getForYouFeed(user, corpus, 2);
        System.out.println("First feed batch:");
        for (Video v : firstFeed) System.out.println("  " + v.videoId + " (score " + v.predictedCompletionScore + ")");

        // Second feed request in the same session: V1 and V5 already shown, so only V3 remains relevant.
        List<Video> secondFeed = recommender.getForYouFeed(user, corpus, 2);
        System.out.println("Second feed batch (should exclude already shown videos):");
        for (Video v : secondFeed) System.out.println("  " + v.videoId + " (score " + v.predictedCompletionScore + ")");
    }
}

// One video: its id, content tags, and a precomputed predicted completion
// score standing in for what a real ranking model would compute.
class Video {
    String videoId;
    List<String> tags;
    double predictedCompletionScore;

    Video(String videoId, List<String> tags, double predictedCompletionScore) {
        this.videoId = videoId;
        this.tags = tags;
        this.predictedCompletionScore = predictedCompletionScore;
    }
}

// A viewer's current interest tags and which videos have already been shown
// to them in this session, for de-duplication.
class UserProfile {
    String userId;
    Set<String> interestTags;
    Set<String> alreadyShownVideoIds = new HashSet<>();

    UserProfile(String userId, Set<String> interestTags) {
        this.userId = userId;
        this.interestTags = interestTags;
    }
}

// Implements the two-stage retrieve-then-rank pipeline: candidate generation
// narrows the corpus by relevance and session history, then ranking orders
// the much smaller candidate set by predicted completion score.
class RecommendationService {
    // Candidate generation: keep only videos matching at least one of this
    // viewer's interest tags, and not already shown this session. A video's
    // raw score is irrelevant at this stage; relevance is checked first.
    List<Video> candidateGenerate(UserProfile user, List<Video> corpus) {
        List<Video> candidates = new ArrayList<>();
        for (Video video : corpus) {
            if (user.alreadyShownVideoIds.contains(video.videoId)) continue; // session de-duplication
            boolean matchesInterest = false;
            for (String tag : video.tags) {
                if (user.interestTags.contains(tag)) { matchesInterest = true; break; }
            }
            if (matchesInterest) candidates.add(video);
        }
        return candidates;
    }

    // Ranking: order the (much smaller) candidate set by predicted completion score.
    List<Video> rank(List<Video> candidates) {
        List<Video> ranked = new ArrayList<>(candidates);
        ranked.sort((a, b) -> Double.compare(b.predictedCompletionScore, a.predictedCompletionScore));
        return ranked;
    }

    List<Video> getForYouFeed(UserProfile user, List<Video> corpus, int feedSize) {
        List<Video> candidates = candidateGenerate(user, corpus);
        List<Video> ranked = rank(candidates);
        List<Video> feed = ranked.size() > feedSize ? ranked.subList(0, feedSize) : ranked;
        for (Video video : feed) {
            user.alreadyShownVideoIds.add(video.videoId); // mark as shown for future session de-duplication
        }
        return feed;
    }
}
```

**python**

```python
class Video:
    # One video: its id, content tags, and a precomputed predicted completion
    # score standing in for what a real ranking model would compute.
    def __init__(self, video_id, tags, predicted_completion_score):
        self.video_id = video_id
        self.tags = tags
        self.predicted_completion_score = predicted_completion_score


class UserProfile:
    # A viewer's current interest tags and which videos have already been
    # shown to them in this session, for de-duplication.
    def __init__(self, user_id, interest_tags):
        self.user_id = user_id
        self.interest_tags = interest_tags
        self.already_shown_video_ids = set()


class RecommendationService:
    # Implements the two-stage retrieve-then-rank pipeline: candidate generation
    # narrows the corpus by relevance and session history, then ranking orders
    # the much smaller candidate set by predicted completion score.
    def candidate_generate(self, user, corpus):
        candidates = []
        for video in corpus:
            if video.video_id in user.already_shown_video_ids:
                continue  # session de-duplication
            if any(tag in user.interest_tags for tag in video.tags):
                candidates.append(video)
        return candidates

    def rank(self, candidates):
        return sorted(candidates, key=lambda v: v.predicted_completion_score, reverse=True)

    def get_for_you_feed(self, user, corpus, feed_size):
        candidates = self.candidate_generate(user, corpus)
        ranked = self.rank(candidates)
        feed = ranked[:feed_size]
        for video in feed:
            user.already_shown_video_ids.add(video.video_id)  # mark as shown for future session de-duplication
        return feed


def main():
    corpus = [
        Video("V1", ["dance", "music"], 0.8),
        Video("V2", ["comedy"], 0.9),
        Video("V3", ["dance"], 0.6),
        Video("V4", ["cooking"], 0.95),  # highest raw score, but not relevant to this viewer
        Video("V5", ["music"], 0.7),
    ]

    user = UserProfile("user-U", {"dance", "music"})
    recommender = RecommendationService()

    # First feed request: expect V1 and V5 (highest scores among relevant candidates), never V4.
    first_feed = recommender.get_for_you_feed(user, corpus, 2)
    print("First feed batch:")
    for v in first_feed:
        print(f"  {v.video_id} (score {v.predicted_completion_score})")

    # Second feed request in the same session: V1 and V5 already shown, so only V3 remains relevant.
    second_feed = recommender.get_for_you_feed(user, corpus, 2)
    print("Second feed batch (should exclude already shown videos):")
    for v in second_feed:
        print(f"  {v.video_id} (score {v.predicted_completion_score})")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <set>
#include <string>
#include <algorithm>
using namespace std;

// One video: its id, content tags, and a precomputed predicted completion
// score standing in for what a real ranking model would compute.
struct Video {
    string videoId;
    vector<string> tags;
    double predictedCompletionScore;
};

// A viewer's current interest tags and which videos have already been shown
// to them in this session, for de-duplication.
struct UserProfile {
    string userId;
    set<string> interestTags;
    set<string> alreadyShownVideoIds;
};

// Implements the two-stage retrieve-then-rank pipeline: candidate generation
// narrows the corpus by relevance and session history, then ranking orders
// the much smaller candidate set by predicted completion score.
class RecommendationService {
public:
    vector<Video> candidateGenerate(const UserProfile& user, const vector<Video>& corpus) {
        vector<Video> candidates;
        for (const auto& video : corpus) {
            if (user.alreadyShownVideoIds.count(video.videoId)) continue; // session de-duplication
            bool matchesInterest = false;
            for (const auto& tag : video.tags) {
                if (user.interestTags.count(tag)) { matchesInterest = true; break; }
            }
            if (matchesInterest) candidates.push_back(video);
        }
        return candidates;
    }

    vector<Video> rank(vector<Video> candidates) {
        sort(candidates.begin(), candidates.end(), [](const Video& a, const Video& b) {
            return a.predictedCompletionScore > b.predictedCompletionScore;
        });
        return candidates;
    }

    vector<Video> getForYouFeed(UserProfile& user, const vector<Video>& corpus, int feedSize) {
        vector<Video> candidates = candidateGenerate(user, corpus);
        vector<Video> ranked = rank(candidates);
        vector<Video> feed(ranked.begin(), ranked.begin() + min((size_t)feedSize, ranked.size()));
        for (const auto& video : feed) {
            user.alreadyShownVideoIds.insert(video.videoId); // mark as shown for future session de-duplication
        }
        return feed;
    }
};

int main() {
    vector<Video> corpus = {
        {"V1", {"dance", "music"}, 0.8},
        {"V2", {"comedy"}, 0.9},
        {"V3", {"dance"}, 0.6},
        {"V4", {"cooking"}, 0.95}, // highest raw score, but not relevant to this viewer
        {"V5", {"music"}, 0.7}
    };

    UserProfile user{"user-U", {"dance", "music"}, {}};
    RecommendationService recommender;

    // First feed request: expect V1 and V5 (highest scores among relevant candidates), never V4.
    vector<Video> firstFeed = recommender.getForYouFeed(user, corpus, 2);
    cout << "First feed batch:" << endl;
    for (const auto& v : firstFeed) cout << "  " << v.videoId << " (score " << v.predictedCompletionScore << ")" << endl;

    // Second feed request in the same session: V1 and V5 already shown, so only V3 remains relevant.
    vector<Video> secondFeed = recommender.getForYouFeed(user, corpus, 2);
    cout << "Second feed batch (should exclude already shown videos):" << endl;
    for (const auto& v : secondFeed) cout << "  " << v.videoId << " (score " << v.predictedCompletionScore << ")" << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: a two-stage recommendation pipeline, lightweight candidate generation followed by heavier ranking, feeding an ordered For You feed with client-side prefetching for seamless swiping.
- Capacity: hundreds of millions of eligible videos, continuous rapid-fire feed requests per session, and watch events dominating as the primary interest signal.
- The core techniques: two-stage retrieve-then-rank recommendation and session-level de-duplication, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a small, frequently-updated per-user interest profile alongside a much larger, read-heavy video corpus gated by moderation status.
- End-to-end workflows: a normal For You feed request and an implicit signal update flow, both traced as sequence diagrams.
- Consistency: an eventually consistent, rapidly evolving interest profile paired with a strongly enforced, non-negotiable content moderation gate.
- Trade-offs: two-stage retrieve-then-rank versus scoring the entire corpus directly versus a traditional follow-graph feed, compared directly on latency and recommendation quality.
