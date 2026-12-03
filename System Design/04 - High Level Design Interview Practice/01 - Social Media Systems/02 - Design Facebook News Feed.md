# Design Facebook News Feed

*High Level Design Interview Practice › Social Media Systems*

Difficulty: **Hard** · Asked: **High** · Companies: Meta, LinkedIn, Twitter · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-facebook-news-feed

## 1. Problem Statement

Design a news feed system, the system that shows each user a ranked stream of posts from the people and pages they follow, updated continuously as new posts arrive. The two problems that make this genuinely hard are not obviously related at first glance: how do you make reading a feed fast when a user might follow thousands of accounts, and how do you keep publishing a post fast when an account might have millions of followers, without either problem quietly making the other one worse.The technique that resolves both problems at once is a hybrid fan-out strategy, pushing a post to followers immediately for ordinary accounts, but pulling a celebrity account's posts on demand instead, combined with a ranking score that blends recency, engagement, and personal affinity rather than showing posts in pure chronological order.

---

## 2. Functional Requirements

A user should be able to publish a post visible to their followers. A user should be able to view a ranked feed made up of posts from everyone they follow. New posts should appear in followers' feeds within a reasonably short time of being published. Feed ranking should take into account more than just recency, weighing engagement and the viewer's own history of interacting with a given author. A post from an account that has blocked or restricted a given viewer should never appear in that viewer's feed.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first two are in direct tension with each other for exactly the accounts with the most followers.

![Scalable fan-out, fast feed reads, relevance over pure chronology, reasonable freshness, and feed privacy](../images/design-facebook-news-feed/1785229820748-616681843.png)

Scalable fan-out means publishing a single post can never mean writing to millions of follower feeds synchronously and instantly. Fast feed reads mean opening a feed cannot mean live-merging thousands of followed accounts' posts on every single request. Relevance over pure chronology means the single most recent post is not always the one most worth showing a viewer first. Reasonable freshness means a new post should reach followers' feeds within seconds, not requiring an exact, real-time guarantee. And feed privacy means a blocked or restricted relationship must be respected absolutely, a post must never leak into a feed it was never meant to reach, regardless of how well it would otherwise rank.

---

## 4. Clarifying Questions

- What follower count should be treated as the threshold for an account to be handled as a celebrity rather than an ordinary user?
- What signals should feed ranking take into account beyond recency, engagement, personal affinity, or something richer like content type preferences?
- Should the feed support real-time updates while a user is actively viewing it, or is a fresh load on each open sufficient?
- Is post editing or deletion in scope, and how should an already-fanned-out post be affected by either?
- Are blocking and content restrictions the only privacy concern, or is there also a broader visibility setting, such as friends-only versus public?

---

## 5. Assumptions & Constraints

This design assumes a hybrid fan-out strategy is the right default, fan-out-on-write for accounts under a configured follower-count threshold, and fan-out-on-read for accounts above it, revisited as a trade-off in section 24. Feed ranking is assumed to blend recency, engagement, and a per-viewer affinity signal into a single score, rather than either pure chronological order or a black-box model. Blocking and content restrictions are assumed to be a hard filter applied before ranking, never something ranking itself can override.

---

## 6. Capacity Estimation

A platform at real scale might have billions of users, the overwhelming majority of them with a modest follower count, alongside a comparatively tiny fraction of celebrity or page accounts with millions of followers each. Across the whole platform, hundreds of thousands of new posts might be published per second at peak, while feed reads happen far more often than posts are published, easily two orders of magnitude more frequently, which is exactly why fast reads matter as much as they do.

![Billions of users with mostly modest follower counts, a tiny fraction of celebrity accounts with millions of followers, hundreds of thousands of posts per second at peak, and feed reads outnumbering posts by roughly two orders of magnitude](../images/design-facebook-news-feed/1785229822305-433225558.png)

---

## 7. High-Level Architecture

A new post goes to the post service, which checks the author's follower count against a celebrity threshold. Below it, fan-out workers push the post directly into every follower's own precomputed feed cache; above it, the post is simply stored, to be pulled directly at read time instead. When a viewer opens their feed, the feed read service combines their precomputed feed cache with posts pulled live from any celebrity accounts they follow, and a ranking service orders the combined result before it is returned.

![A post either fans out to every follower's precomputed feed cache, for an ordinary account, or is stored for later pull, for a celebrity account; a feed read merges both sources and ranks the result](../images/design-facebook-news-feed/1785396016545-401802473.png)

### 7.1 Fan-Out On Write

For an ordinary account, a new post is pushed directly into every one of its followers' own precomputed feed caches the moment it is published, so that follower's future feed reads are simply fast cache reads, with no live computation needed at read time at all.

![An ordinary user's new post is pushed into every follower's own precomputed feed cache, making that follower's future feed reads simple, fast cache reads](../images/design-facebook-news-feed/1785396016787-392469328.png)

### 7.2 Fan-Out On Read

For a celebrity account, pushing a new post to millions of followers' caches all at once would be prohibitively expensive. Instead, the post is simply stored once, and pulled directly by any follower who actually opens their feed, spreading the real cost across genuine reads rather than paying it all upfront on every single post.

![A celebrity account's post is never pushed to millions of follower caches; it is stored once and pulled directly by whichever followers actually open their feed](../images/design-facebook-news-feed/1785396016550-57120779.png)

### 7.3 Ranking, Not Just Chronology

A candidate post's final ranking score blends how recently it was posted, how much engagement it has already received, and how often this specific viewer interacts with this specific author, so a slightly older but highly engaging or personally relevant post can reasonably outrank a very recent but otherwise unremarkable one.

![A post's ranking score blends recency, existing engagement, and the viewer's own affinity with that specific author into a single value](../images/design-facebook-news-feed/1785229829457-406617311.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Post Service | Accepts a new post and decides its fan-out strategy | The celebrity-threshold decision has to happen exactly once, right at publish time | Scales horizontally, stateless |
| Fan-Out Workers | Push an ordinary account's new post into every follower's feed cache | This is where fan-out-on-write actually happens, asynchronously | Scales with post volume and follower counts |
| Precomputed Feed Cache | Holds each user's already-assembled feed from ordinary followed accounts | Makes an ordinary feed read a fast cache lookup instead of a live computation | Partitioned by user id |
| Post Store | Durably holds every post, read directly at feed time for celebrity accounts | The source of truth a celebrity's posts are pulled from on demand | Partitioned by author id |
| Feed Read Service | Merges a viewer's precomputed cache with any followed celebrities' pulled posts | Someone has to combine both fan-out strategies into one coherent feed | Scales with read volume |
| Ranking Service | Scores and orders the combined candidate posts for a feed read | Relevance, not pure chronology, is the actual product goal | Stateless, scales with read volume |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /posts | POST | Publish a new post |
| /feed | GET | Fetch the current user's ranked feed |
| /users/:userId/follow | POST | Follow another user or page |

The feed endpoint deliberately hides the underlying push-versus-pull split entirely, a client simply asks for a ranked feed and receives one, regardless of which fan-out strategy produced each individual post in it.

---

## 10. Database Design

![User, Post, Follow recording each following relationship, and FeedCacheEntry, the precomputed, per-user record of a ranked candidate post](../images/design-facebook-news-feed/1785229831052-790429396.png)

FeedCacheEntry's own rankScore column is deliberately stored rather than recomputed on every read, since a post's recency and engagement components change slowly enough that a periodically refreshed stored score is an acceptable, much cheaper approximation of a fully live recomputation.

---

## 11. Data Modeling Decisions

The celebrity-threshold decision is evaluated once, at publish time, using the author's follower count at that exact moment, rather than being re-evaluated on every single fan-out or read, since a borderline account crossing the threshold mid-fan-out would otherwise create a genuinely ambiguous, half-pushed state. A user's affinity with a given author is maintained as its own lightweight, slowly-updated signal, rather than recomputed from raw interaction history on every single feed read.

---

## 12. High-Level Data Flow

### 12.1 Publish Flow

![A new post is checked against the celebrity threshold, and, if below it, fanned out to every follower's own feed cache](../images/design-facebook-news-feed/1785229832554-505755799.png)

### 12.2 Feed Read Flow

![A feed read combines already-pushed posts from the precomputed cache with posts pulled live from any followed celebrities, then ranks the combined result](../images/design-facebook-news-feed/1785229834135-952330318.png)

---

## 13. Detailed Workflows

The happy path for publishing is the publish flow above, an ordinary post fanned out cleanly to every follower's cache. The workflow worth walking through separately is a feed read for a user who follows both ordinary accounts and a celebrity, the feed read service does not treat these uniformly, it reads the precomputed cache for the ordinary side and separately, live, pulls from the celebrity's own post store, only merging and ranking the two result sets together at the very end, exactly the point where the hybrid strategy's two halves rejoin into one product experience.

---

## 14. Caching Strategy

![A returning user's already-ready precomputed feed cache is read directly and merged with any followed celebrities' posts; a brand-new user instead gets an initial feed built from scratch before ongoing maintenance begins](../images/design-facebook-news-feed/1785229835619-480388645.png)

The precomputed feed cache is not a traditional cache invalidated on a TTL at all, it is a continuously-maintained materialized view, kept current by the fan-out workers themselves rather than expiring and being rebuilt from source on each read.

---

## 15. Message Queues & Async Processing

![A new ordinary post is placed on a fan-out queue, consumed by a worker pool that writes one entry per follower into their precomputed feed cache](../images/design-facebook-news-feed/1785396016280-172123932.png)

Queuing fan-out work, rather than pushing to every follower synchronously within the publish request itself, is what keeps publishing fast regardless of how many followers an account happens to have, right up to the celebrity threshold.

---

## 16. Load Balancing Strategy

![A feed read or fan-out write is routed to a feed-cache partition by hashing the affected user id, so every operation on one user's cache is always handled consistently](../images/design-facebook-news-feed/1785229838667-320024193.png)

This keeps each user's own feed cache strictly local to one partition, letting fan-out writes and feed reads for that specific user proceed without needing any cross-partition coordination.

---

## 17. Scaling Strategy

![A growing fan-out backlog or rising feed-read latency triggers adding more fan-out workers or feed-cache partitions](../images/design-facebook-news-feed/1785396016785-284526192.png)

Because the celebrity threshold already caps how much fan-out work any single post can generate, scaling out fan-out workers and feed-cache partitions keeps pace with total platform growth without any single post ever becoming a uniquely enormous burst of work.

---

## 18. Database Scaling

The precomputed feed cache is partitioned by user id and sized for the overwhelming majority of ordinary accounts' feeds. The post store, read directly for celebrity pull-based feeds, is partitioned by author id and replicated, since it directly serves live reads for exactly the accounts with the largest audiences.

---

## 19. Consistency & Availability

![How quickly a new post reaches a follower's feed is eventually consistent, a small, ordinary propagation delay; a post's exact ranking score is best-effort, a heuristic signal blend rather than a single provably correct value](../images/design-facebook-news-feed/1785229841634-262341589.png)

Neither piece of state here demands strong, exact consistency, a feed that is a few seconds behind the very latest post, or a ranking that reasonable people could rank slightly differently, are both acceptable in a way that a genuinely lost post or a privacy leak never would be.

---

## 20. Reliability & Fault Tolerance

![A fan-out worker crashing partway through pushing one post to many followers safely resumes on the followers not yet reached, with a duplicate push to an already-reached follower being harmless rather than a real data-integrity problem](../images/design-facebook-news-feed/1785229843332-885268337.png)

Making the fan-out write itself idempotent, pushing the same post twice to the same follower's cache has no different effect than pushing it once, is what turns a worker crash mid-fan-out into a routine, safely-retryable event rather than a risk of an inconsistent, partially-delivered post.

---

## 21. Security Considerations

![A candidate post from an author who has blocked or restricted the viewer is excluded from that viewer's feed entirely, regardless of how well it would otherwise have ranked](../images/design-facebook-news-feed/1785229845098-178675359.png)

Feed privacy is enforced as a hard filter applied before ranking ever runs, not as a low-scoring signal ranking could theoretically be overridden by, since a leaked post from a blocking relationship is a genuine trust and safety failure, not merely a relevance miss.

---

## 22. Monitoring & Observability

Fan-out queue depth and time-to-appear-in-feed are the clearest signals of whether ordinary post delivery is keeping pace with publishing volume. For celebrity accounts, feed-read latency specifically for viewers who follow one is worth its own dedicated monitoring, since that is exactly where the fan-out-on-read cost actually surfaces.

---

## 23. Bottlenecks & Single Points of Failure

![A borderline account sitting right at the fan-out threshold, fan-out queue backlog during unusually high posting volume, and ranking computation cost growing with the number of candidate posts merged per feed read](../images/design-facebook-news-feed/1785229846780-546501192.png)

The first of these is mitigated by choosing the celebrity threshold with real headroom, an account should not flip back and forth across the boundary from ordinary, everyday follower-count fluctuation, which would otherwise create a confusing, inconsistent fan-out history for that one account.

---

## 24. Trade-Offs

| Approach | Publish cost | Feed read cost | Where it breaks down |
|---|---|---|---|
| Fan-out-on-write for everyone | Explodes for celebrity accounts with millions of followers | Very fast, always a cache read | A single celebrity post can mean millions of synchronous writes |
| Fan-out-on-read for everyone | Always cheap, just storing the post | Explodes for a user following many accounts, merging live every time | Feed reads, which happen far more often than posts, become the bottleneck instead |
| Hybrid: write for ordinary accounts, read for celebrities | Bounded, capped by the celebrity threshold | Fast for ordinary follows, a small live pull only for celebrities followed | Requires choosing and maintaining a sensible celebrity threshold |

> The hybrid approach is the right default because it refuses to let either extreme, an all-push or an all-pull design, take on a cost that scales with the platform's most extreme accounts, instead bounding each account's own worst case by which side of the threshold it falls on.

---

## 25. Cost Optimization

The celebrity threshold itself is the largest cost optimization in this design, converting what would otherwise be an unbounded, viral-post-driven fan-out cost into a bounded, predictable one. Storing a post's ranking score rather than recomputing it from scratch on every single feed read avoids repeating the same, slowly-changing computation far more often than its underlying signals actually change.

---

## 26. Edge Cases

- An account's follower count crosses the celebrity threshold between two of its own posts, correctly handled by evaluating the threshold fresh at each individual post's own publish time.
- A user follows an account that later blocks them, correctly resulting in that account's posts disappearing from the user's feed going forward, regardless of anything already cached.
- A fan-out worker crashes and retries a post's delivery to a follower who already received it, correctly resulting in no visible duplicate in that follower's feed.
- A brand-new user with no existing feed cache opens their feed for the first time, correctly receiving a freshly built initial feed rather than an error or an empty result.

---

## 27. Production Considerations

A change to the ranking formula's weighting needs careful, gradual rollout with real before-and-after engagement measurement, since a regression here is invisible to any simple health check yet directly affects what every single user sees on every visit. Adjusting the celebrity threshold itself needs particular care, since it can suddenly change the fan-out strategy for accounts sitting near the old boundary, and should be rolled out with monitoring for a fan-out cost spike.

---

## 28. Future Improvements

A learned ranking model, trained on real engagement outcomes rather than a fixed, hand-tuned weighted formula, would likely improve relevance further than today's simpler blend. Real-time feed updates while a user is actively viewing their feed, rather than only on a fresh load, would make especially time-sensitive content, such as breaking news, feel more immediate.

---

## 29. Follow-Up Questions

- How would you choose and periodically re-tune the celebrity follower-count threshold as the platform grows?
- How would you extend feed ranking from a fixed, hand-weighted formula to a learned, data-driven model?
- How would you handle a post being edited or deleted after it has already been fanned out to millions of feed caches?

---

## 30. Final Architecture Diagram

![The complete system: an ordinary post fans out to precomputed feed caches while a celebrity post is stored for later pull, and a feed read merges both sources through a ranking service before returning the result, all watched by monitoring](../images/design-facebook-news-feed/1785229848966-426842307.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of hybrid fan-out and ranked feed merging, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating an ordinary author's post correctly pushed into a follower's precomputed cache, a celebrity's post correctly withheld from that same push, and a final feed correctly ranking the celebrity's highly-engaging post above the ordinary post despite lower personal affinity.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        FeedService feedService = new FeedService(1000); // celebrity threshold: 1000 followers

        Author authorA = new Author("author-A", 5, Arrays.asList("user-U", "user-2", "user-3", "user-4", "user-5"));
        Author authorB = new Author("author-B", 2000000, Collections.emptyList()); // celebrity, no push list needed

        // Scores are precomputed here for clarity, representing recency, engagement, and affinity for viewer U.
        Post postFromA = new Post("P1", "author-A", scoreFor(90, 10, 80)); // ordinary post, high affinity with U
        Post postFromB = new Post("P2", "author-B", scoreFor(95, 90, 10)); // celebrity post, high engagement, low affinity with U

        feedService.publish(authorA, postFromA); // fan-out-on-write: pushed to all 5 followers, including U
        feedService.publish(authorB, postFromB); // fan-out-on-read: NOT pushed anywhere, just stored

        List<String> cachedIds = new ArrayList<>();
        for (Post post : feedService.precomputedCacheFor("user-U")) cachedIds.add(post.postId);
        System.out.println("U's precomputed cache after A's post: " + cachedIds);
        System.out.println("U's precomputed cache does NOT contain celebrity B's post: " + !feedService.precomputedCacheFor("user-U").contains(postFromB));

        List<Post> feed = feedService.getFeed("user-U", Collections.singletonList("author-B"));
        System.out.println("U's final ranked feed:");
        for (Post post : feed) {
            System.out.println("  " + post.postId + " (score " + post.score + ")");
        }
    }

    // recency, engagement, and affinity are each on a 0-100 scale; weights reflect
    // that engagement matters twice as much as recency, and affinity slightly more.
    static double scoreFor(double recency, double engagement, double affinity) {
        return recency * 1.0 + engagement * 2.0 + affinity * 1.5;
    }
}

// One published post, with a precomputed ranking score for this demo's viewer.
class Post {
    String postId;
    String authorId;
    double score;

    Post(String postId, String authorId, double score) {
        this.postId = postId;
        this.authorId = authorId;
        this.score = score;
    }
}

// An author account: its id, follower count (which decides its fan-out
// strategy), and the explicit list of its followers (only needed for
// ordinary, fan-out-on-write accounts).
class Author {
    String authorId;
    int followerCount;
    List<String> followerIds;

    Author(String authorId, int followerCount, List<String> followerIds) {
        this.authorId = authorId;
        this.followerCount = followerCount;
        this.followerIds = followerIds;
    }
}

// Implements hybrid fan-out: pushes an ordinary account's post directly into
// every follower's precomputed cache, but stores a celebrity account's post
// for pull-based reading instead, then merges and ranks both at read time.
class FeedService {
    private final int celebrityThreshold;
    private final Map<String, List<Post>> precomputedFeed = new HashMap<>(); // followerId -> pushed posts
    private final Map<String, List<Post>> celebrityPosts = new HashMap<>();     // authorId -> that celebrity's own posts

    FeedService(int celebrityThreshold) {
        this.celebrityThreshold = celebrityThreshold;
    }

    void publish(Author author, Post post) {
        if (author.followerCount <= celebrityThreshold) {
            // Fan-out-on-write: push this post into every follower's own precomputed cache now.
            for (String followerId : author.followerIds) {
                precomputedFeed.computeIfAbsent(followerId, id -> new ArrayList<>()).add(post);
            }
        } else {
            // Fan-out-on-read: never pushed; stored once for any follower to pull later.
            celebrityPosts.computeIfAbsent(author.authorId, id -> new ArrayList<>()).add(post);
        }
    }

    List<Post> precomputedCacheFor(String userId) {
        return precomputedFeed.getOrDefault(userId, Collections.emptyList());
    }

    // Merges a user's precomputed cache with posts pulled live from any
    // followed celebrity accounts, then ranks the combined result by score.
    List<Post> getFeed(String userId, List<String> followedCelebrityAuthorIds) {
        List<Post> feed = new ArrayList<>(precomputedCacheFor(userId));
        for (String celebrityId : followedCelebrityAuthorIds) {
            feed.addAll(celebrityPosts.getOrDefault(celebrityId, Collections.emptyList())); // pull at read time
        }
        feed.sort((a, b) -> Double.compare(b.score, a.score)); // rank by score, highest first
        return feed;
    }
}
```

**python**

```python
class Post:
    # One published post, with a precomputed ranking score for this demo's viewer.
    def __init__(self, post_id, author_id, score):
        self.post_id = post_id
        self.author_id = author_id
        self.score = score


class Author:
    # An author account: its id, follower count (which decides its fan-out
    # strategy), and the explicit list of its followers (only needed for
    # ordinary, fan-out-on-write accounts).
    def __init__(self, author_id, follower_count, follower_ids):
        self.author_id = author_id
        self.follower_count = follower_count
        self.follower_ids = follower_ids


class FeedService:
    # Implements hybrid fan-out: pushes an ordinary account's post directly into
    # every follower's precomputed cache, but stores a celebrity account's post
    # for pull-based reading instead, then merges and ranks both at read time.
    def __init__(self, celebrity_threshold):
        self.celebrity_threshold = celebrity_threshold
        self.precomputed_feed = {}  # followerId -> list of pushed posts
        self.celebrity_posts = {}   # authorId -> that celebrity's own posts

    def publish(self, author, post):
        if author.follower_count <= self.celebrity_threshold:
            # Fan-out-on-write: push this post into every follower's own precomputed cache now.
            for follower_id in author.follower_ids:
                self.precomputed_feed.setdefault(follower_id, []).append(post)
        else:
            # Fan-out-on-read: never pushed; stored once for any follower to pull later.
            self.celebrity_posts.setdefault(author.author_id, []).append(post)

    def precomputed_cache_for(self, user_id):
        return self.precomputed_feed.get(user_id, [])

    def get_feed(self, user_id, followed_celebrity_author_ids):
        feed = list(self.precomputed_cache_for(user_id))
        for celebrity_id in followed_celebrity_author_ids:
            feed.extend(self.celebrity_posts.get(celebrity_id, []))  # pull at read time
        feed.sort(key=lambda post: post.score, reverse=True)  # rank by score, highest first
        return feed


def score_for(recency, engagement, affinity):
    # recency, engagement, and affinity are each on a 0-100 scale; weights reflect
    # that engagement matters twice as much as recency, and affinity slightly more.
    return recency * 1.0 + engagement * 2.0 + affinity * 1.5


def main():
    feed_service = FeedService(1000)  # celebrity threshold: 1000 followers

    author_a = Author("author-A", 5, ["user-U", "user-2", "user-3", "user-4", "user-5"])
    author_b = Author("author-B", 2000000, [])  # celebrity, no push list needed

    # Scores are precomputed here for clarity, representing recency, engagement, and affinity for viewer U.
    post_from_a = Post("P1", "author-A", score_for(90, 10, 80))  # ordinary post, high affinity with U
    post_from_b = Post("P2", "author-B", score_for(95, 90, 10))  # celebrity post, high engagement, low affinity with U

    feed_service.publish(author_a, post_from_a)  # fan-out-on-write: pushed to all 5 followers, including U
    feed_service.publish(author_b, post_from_b)  # fan-out-on-read: NOT pushed anywhere, just stored

    cache_ids = [post.post_id for post in feed_service.precomputed_cache_for("user-U")]
    print("U's precomputed cache after A's post:", cache_ids)
    print("U's precomputed cache does NOT contain celebrity B's post:", post_from_b not in feed_service.precomputed_cache_for("user-U"))

    feed = feed_service.get_feed("user-U", ["author-B"])
    print("U's final ranked feed:")
    for post in feed:
        print(f"  {post.post_id} (score {post.score})")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <vector>
#include <string>
#include <algorithm>
using namespace std;

// One published post, with a precomputed ranking score for this demo's viewer.
struct Post {
    string postId;
    string authorId;
    double score;
};

// An author account: its id, follower count (which decides its fan-out
// strategy), and the explicit list of its followers (only needed for
// ordinary, fan-out-on-write accounts).
struct Author {
    string authorId;
    int followerCount;
    vector<string> followerIds;
};

// Implements hybrid fan-out: pushes an ordinary account's post directly into
// every follower's precomputed cache, but stores a celebrity account's post
// for pull-based reading instead, then merges and ranks both at read time.
class FeedService {
public:
    FeedService(int celebrityThreshold) : celebrityThreshold(celebrityThreshold) {}

    void publish(const Author& author, const Post& post) {
        if (author.followerCount <= celebrityThreshold) {
            // Fan-out-on-write: push this post into every follower's own precomputed cache now.
            for (const string& followerId : author.followerIds) {
                precomputedFeed[followerId].push_back(post);
            }
        } else {
            // Fan-out-on-read: never pushed; stored once for any follower to pull later.
            celebrityPosts[author.authorId].push_back(post);
        }
    }

    vector<Post> precomputedCacheFor(const string& userId) {
        auto it = precomputedFeed.find(userId);
        return (it != precomputedFeed.end()) ? it->second : vector<Post>();
    }

    vector<Post> getFeed(const string& userId, const vector<string>& followedCelebrityAuthorIds) {
        vector<Post> feed = precomputedCacheFor(userId);
        for (const string& celebrityId : followedCelebrityAuthorIds) {
            auto it = celebrityPosts.find(celebrityId);
            if (it != celebrityPosts.end()) {
                feed.insert(feed.end(), it->second.begin(), it->second.end()); // pull at read time
            }
        }
        sort(feed.begin(), feed.end(), [](const Post& a, const Post& b) { return a.score > b.score; }); // highest first
        return feed;
    }

private:
    int celebrityThreshold;
    map<string, vector<Post>> precomputedFeed; // followerId -> pushed posts
    map<string, vector<Post>> celebrityPosts;    // authorId -> that celebrity's own posts
};

// recency, engagement, and affinity are each on a 0-100 scale; weights reflect
// that engagement matters twice as much as recency, and affinity slightly more.
double scoreFor(double recency, double engagement, double affinity) {
    return recency * 1.0 + engagement * 2.0 + affinity * 1.5;
}

int main() {
    FeedService feedService(1000); // celebrity threshold: 1000 followers

    Author authorA{"author-A", 5, {"user-U", "user-2", "user-3", "user-4", "user-5"}};
    Author authorB{"author-B", 2000000, {}}; // celebrity, no push list needed

    // Scores are precomputed here for clarity, representing recency, engagement, and affinity for viewer U.
    Post postFromA{"P1", "author-A", scoreFor(90, 10, 80)}; // ordinary post, high affinity with U
    Post postFromB{"P2", "author-B", scoreFor(95, 90, 10)}; // celebrity post, high engagement, low affinity with U

    feedService.publish(authorA, postFromA); // fan-out-on-write: pushed to all 5 followers, including U
    feedService.publish(authorB, postFromB); // fan-out-on-read: NOT pushed anywhere, just stored

    vector<Post> cache = feedService.precomputedCacheFor("user-U");
    cout << "U's precomputed cache after A's post: ";
    for (const auto& post : cache) cout << post.postId << " ";
    cout << endl;

    bool hasB = false;
    for (const auto& post : cache) if (post.postId == postFromB.postId) hasB = true;
    cout << "U's precomputed cache does NOT contain celebrity B's post: " << (!hasB ? "true" : "false") << endl;

    vector<Post> feed = feedService.getFeed("user-U", {"author-B"});
    cout << "U's final ranked feed:" << endl;
    for (const auto& post : feed) {
        cout << "  " << post.postId << " (score " << post.score << ")" << endl;
    }

    return 0;
}
```

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        FeedService feedService = new FeedService(1000); // celebrity threshold: 1000 followers

        Author authorA = new Author("author-A", 5, Arrays.asList("user-U", "user-2", "user-3", "user-4", "user-5"));
        Author authorB = new Author("author-B", 2000000, Collections.emptyList()); // celebrity, no push list needed

        // Scores are precomputed here for clarity, representing recency, engagement, and affinity for viewer U.
        Post postFromA = new Post("P1", "author-A", scoreFor(90, 10, 80)); // ordinary post, high affinity with U
        Post postFromB = new Post("P2", "author-B", scoreFor(95, 90, 10)); // celebrity post, high engagement, low affinity with U

        feedService.publish(authorA, postFromA); // fan-out-on-write: pushed to all 5 followers, including U
        feedService.publish(authorB, postFromB); // fan-out-on-read: NOT pushed anywhere, just stored

        System.out.println("U's precomputed cache after A's post: " + feedService.precomputedCacheFor("user-U"));
        System.out.println("U's precomputed cache does NOT contain celebrity B's post: " + !feedService.precomputedCacheFor("user-U").contains(postFromB));

        List<Post> feed = feedService.getFeed("user-U", Collections.singletonList("author-B"));
        System.out.println("U's final ranked feed:");
        for (Post post : feed) {
            System.out.println("  " + post.postId + " (score " + post.score + ")");
        }
    }

    // recency, engagement, and affinity are each on a 0-100 scale; weights reflect
    // that engagement matters twice as much as recency, and affinity slightly more.
    static double scoreFor(double recency, double engagement, double affinity) {
        return recency * 1.0 + engagement * 2.0 + affinity * 1.5;
    }
}

// One published post, with a precomputed ranking score for this demo's viewer.
class Post {
    String postId;
    String authorId;
    double score;

    Post(String postId, String authorId, double score) {
        this.postId = postId;
        this.authorId = authorId;
        this.score = score;
    }
}

// An author account: its id, follower count (which decides its fan-out
// strategy), and the explicit list of its followers (only needed for
// ordinary, fan-out-on-write accounts).
class Author {
    String authorId;
    int followerCount;
    List<String> followerIds;

    Author(String authorId, int followerCount, List<String> followerIds) {
        this.authorId = authorId;
        this.followerCount = followerCount;
        this.followerIds = followerIds;
    }
}

// Implements hybrid fan-out: pushes an ordinary account's post directly into
// every follower's precomputed cache, but stores a celebrity account's post
// for pull-based reading instead, then merges and ranks both at read time.
class FeedService {
    private final int celebrityThreshold;
    private final Map<String, List<Post>> precomputedFeed = new HashMap<>(); // followerId -> pushed posts
    private final Map<String, List<Post>> celebrityPosts = new HashMap<>();     // authorId -> that celebrity's own posts

    FeedService(int celebrityThreshold) {
        this.celebrityThreshold = celebrityThreshold;
    }

    void publish(Author author, Post post) {
        if (author.followerCount <= celebrityThreshold) {
            // Fan-out-on-write: push this post into every follower's own precomputed cache now.
            for (String followerId : author.followerIds) {
                precomputedFeed.computeIfAbsent(followerId, id -> new ArrayList<>()).add(post);
            }
        } else {
            // Fan-out-on-read: never pushed; stored once for any follower to pull later.
            celebrityPosts.computeIfAbsent(author.authorId, id -> new ArrayList<>()).add(post);
        }
    }

    List<Post> precomputedCacheFor(String userId) {
        return precomputedFeed.getOrDefault(userId, Collections.emptyList());
    }

    // Merges a user's precomputed cache with posts pulled live from any
    // followed celebrity accounts, then ranks the combined result by score.
    List<Post> getFeed(String userId, List<String> followedCelebrityAuthorIds) {
        List<Post> feed = new ArrayList<>(precomputedCacheFor(userId));
        for (String celebrityId : followedCelebrityAuthorIds) {
            feed.addAll(celebrityPosts.getOrDefault(celebrityId, Collections.emptyList())); // pull at read time
        }
        feed.sort((a, b) -> Double.compare(b.score, a.score)); // rank by score, highest first
        return feed;
    }
}
```

---

## Deliverables Recap

- Architecture: hybrid fan-out, push-on-write for ordinary accounts and pull-on-read for celebrity accounts, merged and ranked at feed-read time.
- Capacity: billions of users with mostly modest follower counts, a tiny fraction of celebrity accounts, and feed reads outnumbering posts by roughly two orders of magnitude.
- The core techniques: hybrid push/pull fan-out and a multi-signal ranking score blending recency, engagement, and affinity, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a user-partitioned precomputed feed cache alongside an author-partitioned post store read directly for celebrity accounts.
- End-to-end workflows: a normal publish-and-fan-out flow and a feed read merging both fan-out strategies, both traced as sequence diagrams.
- Consistency: eventually consistent feed freshness paired with a best-effort, heuristic ranking score, with a hard, non-negotiable privacy filter applied before either.
- Trade-offs: fan-out-on-write for everyone versus fan-out-on-read for everyone versus the hybrid approach, compared directly on publish cost and feed-read cost.
