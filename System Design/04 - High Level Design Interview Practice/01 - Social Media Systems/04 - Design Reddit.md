# Design Reddit

*High Level Design Interview Practice › Social Media Systems*

Difficulty: **Medium** · Asked: **Medium** · Companies: Reddit, Twitter, Quora · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-reddit

## 1. Problem Statement

Design a community discussion platform like Reddit, where users post links and text within topical communities, vote posts and comments up or down, and reply to any comment to build deeply nested discussion threads. Two problems make this genuinely distinct from this project's other social platforms: ranking has to balance raw popularity against freshness so a community's front page keeps feeling alive rather than permanently dominated by old, heavily-voted posts, and comment threads themselves can nest arbitrarily deep, requiring an efficient way to store and fetch a whole subtree of replies without a slow, recursive, multi-round-trip traversal.The two techniques that solve these are a hot-ranking formula blending a logarithmic vote term with a linear time term, the same real approach Reddit itself uses, and materialized-path comment storage, where each comment's path encodes its full ancestry, turning "fetch this entire reply subtree" into a single indexed prefix range query.

---

## 2. Functional Requirements

A user should be able to create a post within a specific community and vote it up or down. A user should be able to reply to any existing comment, building an arbitrarily deep nested discussion. A community's front page should show posts ranked by a hot score that favors both genuine popularity and recency, not pure chronological order and not pure vote count alone. Loading a popular thread's full comment tree should remain efficient regardless of how deep or wide it has grown. Each community should be able to enforce its own moderation rules independently of any other community's.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first two are what most distinguish this design from this project's other social platforms.

![Ranking that rewards fresh, genuinely popular content, efficient deeply nested comment trees, scalable voting at high volume, resistance to vote manipulation, and per-community moderation](../images/design-reddit/1785229855988-706071344.png)

Ranking that rewards fresh, genuinely popular content means an old post with an enormous vote total should not permanently bury everything posted since, a community's front page needs to keep feeling current. Efficient deeply nested comment trees means a single popular thread's discussion, which can run thousands of comments deep and wide, must still load without a slow, recursive fetch per level. Scalable voting means a single viral post can receive tens of thousands of votes within minutes without the system falling behind. Resistance to vote manipulation means a coordinated group must not be able to freely control what rises to a community's top through inauthentic voting. And per-community moderation means each community genuinely enforces its own distinct rules, not one uniform, platform-wide policy.

---

## 4. Clarifying Questions

- Should the hot-ranking formula match Reddit's actual, publicly known algorithm, or is a simpler proxy for the recency-versus-popularity trade-off sufficient?
- How deep can a comment thread realistically nest, and is there a practical limit worth enforcing?
- Is vote fraud detection in scope for this design, or handled by a separate, dedicated trust and safety system?
- Should each community be able to fully customize its own moderation rules and automated filters, or only choose from a shared set of platform-wide options?
- Is real-time comment delivery, seeing a new reply appear without refreshing, a requirement, or is a fresh load on each visit acceptable?

---

## 5. Assumptions & Constraints

This design assumes the hot-ranking formula mirrors Reddit's real, publicly documented approach, a logarithmic function of vote total combined with a linear function of post time, since it is a well-understood, genuinely effective balance between popularity and freshness. Comments are assumed to use materialized-path storage, each comment's path encoding its full chain of ancestors, rather than a purely recursive adjacency-list traversal. Vote fraud detection is assumed to be a real, in-scope concern, covered in section 21, rather than deferred entirely to an external system.

---

## 6. Capacity Estimation

A platform at real scale might host millions of posts across hundreds of thousands of distinct communities, with tens of thousands of votes per second at peak across the whole platform. A single, especially popular thread can hold tens of thousands of nested comments, and a viral post can receive an extreme burst of votes within minutes of being posted. As with every read-heavy social platform in this project, feed and thread reads happen far more often than votes are cast or comments are posted.

![Millions of posts across hundreds of thousands of communities, tens of thousands of votes per second at peak, a single popular thread holding tens of thousands of nested comments, and reads far outnumbering votes and comments](../images/design-reddit/1785229857716-477790913.png)

---

## 7. High-Level Architecture

A cast vote passes through a fraud detector before the vote service updates a post's vote total and asks the hot score calculator to recompute its ranking score. A new comment reply is assigned a materialized path derived from its parent's own path before being stored, so an entire subtree can later be fetched with a single prefix query. Community-specific moderation rules are applied independently for every community, rather than through one shared, global policy.

![A cast vote is checked for fraud before updating a post's hot score; a new comment is assigned a materialized path before storage; moderation is applied per community](../images/design-reddit/1785229859424-447435109.png)

### 7.1 The Hot Ranking Formula

A post's hot score combines a logarithmic term derived from its vote total, giving diminishing returns to additional votes once a post is already popular, with a linear term derived directly from its own post timestamp. Because the time term grows steadily with real elapsed time while the vote term grows only logarithmically, two posts with the exact same vote total will always rank the newer one higher, giving fresh content a genuine, structural chance against older posts at equal popularity.

![A logarithmic vote term and a linear time term combine into one hot score; for two posts with equal votes, the formula guarantees the newer one always scores higher](../images/design-reddit/1785229861057-677077251.png)

### 7.2 Materialized Path Comments

Each comment's path is built from its parent comment's own path plus its own id, so a top-level comment might have the path "c1" and a reply to it "c1.c2". Fetching every reply anywhere under a given comment becomes a single indexed prefix range query against this path column, rather than a recursive, level-by-level traversal that would otherwise need one round trip per depth of nesting.

![A reply's path is its parent's path plus its own id, turning "fetch this entire subtree" into one prefix range query instead of a recursive, multi-round-trip traversal](../images/design-reddit/1785396016552-726167855.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Post and Comment API | Accepts new posts, comments, and votes | A single, validated entry point for every user action | Scales horizontally, stateless |
| Vote Service | Records a vote and triggers a hot score recompute | Someone has to turn raw votes into an up-to-date ranking signal | Scales with vote volume, partitioned by post |
| Hot Score Calculator | Computes the logarithmic-vote-plus-linear-time ranking score | This is the actual ranking logic the whole front page depends on | Stateless, invoked on every vote and on a periodic refresh |
| Comment Service | Assigns a materialized path to a new comment and stores it | Makes future subtree reads efficient without recursive traversal | Scales with comment volume, partitioned by post |
| Vote Fraud Detector | Screens votes for coordinated or bot-like manipulation patterns | A community's ranking must reflect genuine, not manufactured, popularity | Runs alongside the vote service, does not block ordinary votes |
| Per-Community Moderation | Applies each community's own distinct rules to its own content | Communities are independently governed, not centrally uniform | Scales with community count |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /communities/:communityId/posts | POST | Create a new post within a community |
| /posts/:postId/vote | POST | Cast an upvote or downvote on a post or comment |
| /comments/:commentId/replies | POST | Reply to an existing comment |
| /posts/:postId/comments?under= | GET | Fetch a comment subtree using its materialized path prefix |

The comment-fetch endpoint's "under" parameter is exactly the materialized path prefix the comment store's range query runs against, keeping the API surface a direct, simple reflection of the underlying storage technique.

---

## 10. Database Design

![Community, Post carrying its own vote total, hot score, and post time, and Comment carrying its materialized path and vote total](../images/design-reddit/1785396016548-1175518.png)

Post's hotScore column is deliberately stored rather than always recomputed live, since ranking a community's front page needs to sort by it quickly and often, while the underlying vote total changes far less often than the front page itself is viewed.

---

## 11. Data Modeling Decisions

Comments deliberately use a materialized path rather than a plain parent-id-only adjacency list, since an adjacency list alone would force a recursive, multi-query traversal to fetch an entire subtree, whereas a stored path turns that same fetch into one indexed prefix range scan. Vote totals are stored as a simple running integer per post rather than a full log of every individual vote, since only the aggregate feeds the ranking formula, with individual vote records kept separately, mainly for fraud analysis.

---

## 12. High-Level Data Flow

### 12.1 Vote Flow

![A cast vote is checked for fraud before the hot score calculator updates the post's ranking score](../images/design-reddit/1785229865685-761630403.png)

### 12.2 Comment Flow

![A new reply's materialized path is built from its parent's path before being stored, immediately correct as part of the right subtree](../images/design-reddit/1785229867190-359679242.png)

---

## 13. Detailed Workflows

The happy path for voting is the vote flow above, a genuine vote updates a post's total and its hot score cleanly. The workflow worth walking through separately is fetching a deep, popular thread's comments, rather than the client or server walking the tree level by level, a single query against the materialized path column, matching everything whose path begins with the requested comment's own path, returns the complete subtree in one pass, regardless of how many levels deep that subtree actually goes.

---

## 14. Caching Strategy

![A community's recently viewed hot feed is served from a cached, ranked snapshot; an expired or first-ever view instead triggers a fresh recompute, which is then cached](../images/design-reddit/1785229868917-80885957.png)

Because a community's hot ranking changes gradually as new votes accumulate, rather than instantly with every single vote, caching a recently computed ranked snapshot for a short period is a safe, high-value optimization that avoids re-sorting an entire community's recent posts on every single front-page view.

---

## 15. Message Queues & Async Processing

![A cast vote is placed on a vote processing queue, consumed by workers that update a post's vote total and hot score](../images/design-reddit/1785396016548-826011027.png)

Queuing vote processing, rather than updating a post's hot score synchronously within the vote request itself, is what keeps voting fast and responsive even during a viral post's extreme vote burst.

---

## 16. Load Balancing Strategy

![A request is routed to a community partition by hashing the community id, so every post, vote, and comment for one community is handled consistently](../images/design-reddit/1785229871988-585844985.png)

Partitioning by community, rather than by individual post, keeps a community's own front-page ranking computation local to one partition while still spreading the platform's overall load across many communities.

---

## 17. Scaling Strategy

![A growing vote queue backlog, especially concentrated on one viral post, triggers adding more vote aggregation workers](../images/design-reddit/1785396016549-623415863.png)

A single viral post's extreme vote burst is handled by scaling vote-aggregation workers independently of overall platform load, so one post going viral does not have to mean provisioning for that same burst rate across the entire platform.

---

## 18. Database Scaling

The post store is partitioned by community and replicated, since a community's front page is read far more often than any single post is voted on. The comment store is partitioned by post, since the materialized-path prefix queries a busy thread depends on are always scoped to that one post's own comment tree.

---

## 19. Consistency & Availability

![A post's exact, current vote total is eventually consistent, a brief delay before every vote is reflected; a community's hot feed ordering is recomputed periodically from the latest totals, not on every single vote](../images/design-reddit/1785229875254-703213740.png)

Neither piece of state here demands instant, strong consistency, a vote count that is a few seconds behind, or a ranking based on a recent rather than the absolute latest snapshot, are both acceptable trade-offs that keep the system fast under real voting volume.

---

## 20. Reliability & Fault Tolerance

![A vote aggregation worker crashing mid-batch causes its unprocessed votes to be safely redelivered, with reprocessing the same vote twice having no double-counting effect](../images/design-reddit/1785229876782-89295020.png)

Making vote processing itself idempotent is what turns a worker crash into a routine, safely retryable event rather than a risk of either losing a genuine vote or inflating a post's total through an accidental double count.

---

## 21. Security Considerations

![A burst of votes on one post is checked against known coordinated or bot-like voting patterns; a genuine burst is counted normally, while a manipulated one is flagged and discounted](../images/design-reddit/1785229878222-531324645.png)

Vote manipulation resistance is this design's defining security concern, distinct from every other category's angle in this project, since the entire product depends on a community's ranking reflecting genuine collective opinion, a platform where votes can be freely bought or coordinated loses the trust its ranking is supposed to represent.

---

## 22. Monitoring & Observability

Vote processing latency and queue backlog are the clearest signals of whether the system is keeping pace with a viral post's vote burst. Flagged-vote rates from the fraud detector are worth their own dedicated monitoring, both to catch a genuine coordinated manipulation attempt and to catch the detector itself producing an unusual number of false positives.

---

## 23. Bottlenecks & Single Points of Failure

![A single viral post receiving an extreme vote burst within minutes, an extremely deep and wide comment tree becoming slow to fully load, and coordinated vote manipulation attempting to control a community's front page](../images/design-reddit/1785229879772-304780223.png)

The second of these is directly mitigated by materialized-path storage itself, since the whole point of that technique is keeping a subtree fetch's cost proportional to the subtree's own size, not to how deeply nested it happens to be within the larger thread.

---

## 24. Trade-Offs

| Approach | Subtree fetch cost | Storage overhead | Where it breaks down |
|---|---|---|---|
| Materialized path per comment | One indexed prefix range query, regardless of depth | A modest string column per comment | A comment moved to a different parent requires updating its entire subtree's paths |
| Plain adjacency list, parent id only | A separate query per level of depth | Minimal, just one parent reference | An extremely deep thread means an extremely slow, many-round-trip fetch |
| Fully denormalized tree stored per post | Fast reads of the whole tree at once | Can grow very large for a genuinely enormous thread | Writing a single new comment means rewriting a potentially huge, shared structure |

> Materialized paths are the right default because comment trees are read far more often than restructured, an occasional, more expensive path update when a comment is rarely re-parented is a much better trade than paying a multi-round-trip cost on every single popular thread's read.

---

## 25. Cost Optimization

Caching a community's recently computed hot ranking, rather than recomputing it on every single front-page view, is the largest read-side cost optimization here. Materialized-path comment storage avoids the far larger cost a deep, popular thread's recursive, level-by-level fetch would otherwise impose.

---

## 26. Edge Cases

- A brand-new post with very few votes is posted moments after an older, heavily-voted one, correctly still able to rank competitively due to the time term's contribution.
- Two posts have the exact same vote total but different post times, correctly always ranking the newer one higher, guaranteed by the formula's structure.
- A comment thread grows to an unusually large number of nested replies, correctly still fetched efficiently via a single prefix range query rather than degrading with depth.
- A coordinated burst of votes arrives on one post in a very short window, correctly flagged by the fraud detector rather than silently accepted at face value.

---

## 27. Production Considerations

A change to the hot-ranking formula's constants needs careful, gradual rollout with real before-and-after engagement measurement, since even a small constant change shifts the balance between popularity and recency platform-wide. Vote fraud detection rule changes deserve particular caution around false positives, since incorrectly discounting a community's genuine votes directly and visibly distorts that community's own front page.

---

## 28. Future Improvements

Per-community ranking tuning, letting an individual community weight recency versus popularity slightly differently based on its own typical posting cadence, would improve on today's single, platform-wide formula. Real-time comment delivery, pushing new replies to an actively open thread rather than requiring a fresh load, would make especially active, fast-moving discussions feel more immediate.

---

## 29. Follow-Up Questions

- How would you tune the hot-ranking formula's constants for a community with a much slower or faster typical posting cadence than the platform average?
- How would you detect a more sophisticated, slow-and-steady vote manipulation campaign that avoids an obvious, sudden burst?
- How would you extend materialized-path comment storage to efficiently support re-parenting a comment to a different location in the tree?

---

## 30. Final Architecture Diagram

![The complete system: votes flow through fraud detection into the hot score calculator, comments are assigned materialized paths for efficient subtree reads, and each community applies its own moderation, all watched by monitoring](../images/design-reddit/1785229881267-991179613.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of the hot-ranking formula and materialized-path comment storage, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating that two posts with equal votes always rank the newer one higher, and that an entire comment subtree can be fetched with a single prefix match regardless of nesting depth.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        HotScoreCalculator calculator = new HotScoreCalculator();

        // Post A: 500 votes, posted at a fixed reference epoch.
        double scoreA = calculator.hotScore(500, 1700000000L);
        // Post B: only 20 votes, but posted 1 hour (3600 seconds) later than A.
        double scoreB = calculator.hotScore(20, 1700003600L);
        // Post C: also 20 votes, posted at the exact same time as A (same votes as B, but older).
        double scoreC = calculator.hotScore(20, 1700000000L);

        System.out.println("hot(A, 500 votes, older) = " + scoreA);
        System.out.println("hot(B, 20 votes, 1 hour newer) = " + scoreB);
        System.out.println("hot(C, 20 votes, same time as A) = " + scoreC);
        System.out.println("For equal votes, the newer post (B) always outranks the older one (C): " + (scoreB > scoreC));
        System.out.println("A's large vote advantage still outranks B's modest one-hour recency edge: " + (scoreA > scoreB));

        // Materialized-path comment tree.
        CommentTree tree = new CommentTree();
        tree.addComment("c1", null);       // a top-level comment
        tree.addComment("c2", "c1");        // a reply to c1
        tree.addComment("c3", "c2");       // a reply to c2, nested two levels deep
        tree.addComment("c4", null);       // a separate, unrelated top-level comment
        tree.addComment("c5", "c4");        // a reply to c4

        System.out.println("Subtree under c1: " + tree.subtreeUnder("c1"));
        System.out.println("Subtree under c4: " + tree.subtreeUnder("c4"));
    }
}

// Computes Reddit's real, publicly documented hot-ranking formula: a
// logarithmic term from the vote total, plus a linear term from the post's
// own timestamp, so equal-vote posts always rank the newer one higher.
class HotScoreCalculator {
    private static final long EPOCH_OFFSET = 1134028003L; // reddit's own reference epoch offset, shifts every score equally

    double hotScore(long voteTotal, long postedAtEpochSeconds) {
        double order = Math.log10(Math.max(Math.abs(voteTotal), 1)); // diminishing returns per additional vote
        double sign = Long.signum(voteTotal);                             // +1, -1, or 0
        double seconds = postedAtEpochSeconds - EPOCH_OFFSET;                 // time term grows steadily with real elapsed time
        return sign * order + seconds / 45000.0;
    }
}

// Stores comments with a materialized path, each comment's path being its
// parent's path plus its own id, so an entire subtree is one prefix match.
class CommentTree {
    private final Map<String, String> pathById = new LinkedHashMap<>(); // commentId -> its own materialized path

    void addComment(String commentId, String parentId) {
        String path = (parentId == null) ? commentId : pathById.get(parentId) + "." + commentId;
        pathById.put(commentId, path);
    }

    // Returns every comment whose path is strictly under the given root
    // comment's own path, i.e. every reply anywhere in that subtree.
    List<String> subtreeUnder(String rootCommentId) {
        String rootPath = pathById.get(rootCommentId);
        List<String> result = new ArrayList<>();
        for (Map.Entry<String, String> entry : pathById.entrySet()) {
            if (entry.getValue().startsWith(rootPath + ".")) {
                result.add(entry.getKey());
            }
        }
        return result;
    }
}
```

**python**

```python
import math


class HotScoreCalculator:
    # Computes Reddit's real, publicly documented hot-ranking formula: a
    # logarithmic term from the vote total, plus a linear term from the post's
    # own timestamp, so equal-vote posts always rank the newer one higher.
    EPOCH_OFFSET = 1134028003  # reddit's own reference epoch offset, shifts every score equally

    def hot_score(self, vote_total, posted_at_epoch_seconds):
        order = math.log10(max(abs(vote_total), 1))  # diminishing returns per additional vote
        sign = (vote_total > 0) - (vote_total < 0)      # +1, -1, or 0
        seconds = posted_at_epoch_seconds - self.EPOCH_OFFSET  # time term grows steadily with real elapsed time
        return sign * order + seconds / 45000.0


class CommentTree:
    # Stores comments with a materialized path, each comment's path being its
    # parent's path plus its own id, so an entire subtree is one prefix match.
    def __init__(self):
        self.path_by_id = {}  # commentId -> its own materialized path

    def add_comment(self, comment_id, parent_id):
        path = comment_id if parent_id is None else self.path_by_id[parent_id] + "." + comment_id
        self.path_by_id[comment_id] = path

    def subtree_under(self, root_comment_id):
        root_path = self.path_by_id[root_comment_id]
        return [cid for cid, path in self.path_by_id.items() if path.startswith(root_path + ".")]


def main():
    calculator = HotScoreCalculator()

    # Post A: 500 votes, posted at a fixed reference epoch.
    score_a = calculator.hot_score(500, 1700000000)
    # Post B: only 20 votes, but posted 1 hour (3600 seconds) later than A.
    score_b = calculator.hot_score(20, 1700003600)
    # Post C: also 20 votes, posted at the exact same time as A (same votes as B, but older).
    score_c = calculator.hot_score(20, 1700000000)

    print("hot(A, 500 votes, older) =", score_a)
    print("hot(B, 20 votes, 1 hour newer) =", score_b)
    print("hot(C, 20 votes, same time as A) =", score_c)
    print("For equal votes, the newer post (B) always outranks the older one (C):", score_b > score_c)
    print("A's large vote advantage still outranks B's modest one-hour recency edge:", score_a > score_b)

    # Materialized-path comment tree.
    tree = CommentTree()
    tree.add_comment("c1", None)       # a top-level comment
    tree.add_comment("c2", "c1")       # a reply to c1
    tree.add_comment("c3", "c2")    # a reply to c2, nested two levels deep
    tree.add_comment("c4", None)       # a separate, unrelated top-level comment
    tree.add_comment("c5", "c4")       # a reply to c4

    print("Subtree under c1:", tree.subtree_under("c1"))
    print("Subtree under c4:", tree.subtree_under("c4"))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <vector>
#include <string>
#include <cmath>
using namespace std;

// Computes Reddit's real, publicly documented hot-ranking formula: a
// logarithmic term from the vote total, plus a linear term from the post's
// own timestamp, so equal-vote posts always rank the newer one higher.
class HotScoreCalculator {
public:
    static constexpr long EPOCH_OFFSET = 1134028003L; // reddit's own reference epoch offset, shifts every score equally

    double hotScore(long voteTotal, long postedAtEpochSeconds) {
        double order = log10(max(abs((double)voteTotal), 1.0)); // diminishing returns per additional vote
        double sign = (voteTotal > 0) - (voteTotal < 0);              // +1, -1, or 0
        double seconds = (double)(postedAtEpochSeconds - EPOCH_OFFSET); // time term grows steadily with real elapsed time
        return sign * order + seconds / 45000.0;
    }
};

// Stores comments with a materialized path, each comment's path being its
// parent's path plus its own id, so an entire subtree is one prefix match.
class CommentTree {
public:
    void addComment(const string& commentId, const string& parentId) {
        string path = parentId.empty() ? commentId : (pathById[parentId] + "." + commentId);
        pathById[commentId] = path;
    }

    vector<string> subtreeUnder(const string& rootCommentId) {
        string rootPath = pathById[rootCommentId];
        string prefix = rootPath + ".";
        vector<string> result;
        for (const auto& entry : pathById) {
            if (entry.second.rfind(prefix, 0) == 0) { // starts with prefix
                result.push_back(entry.first);
            }
        }
        return result;
    }

private:
    map<string, string> pathById; // commentId -> its own materialized path
};

int main() {
    HotScoreCalculator calculator;

    // Post A: 500 votes, posted at a fixed reference epoch.
    double scoreA = calculator.hotScore(500, 1700000000L);
    // Post B: only 20 votes, but posted 1 hour (3600 seconds) later than A.
    double scoreB = calculator.hotScore(20, 1700003600L);
    // Post C: also 20 votes, posted at the exact same time as A (same votes as B, but older).
    double scoreC = calculator.hotScore(20, 1700000000L);

    cout << "hot(A, 500 votes, older) = " << scoreA << endl;
    cout << "hot(B, 20 votes, 1 hour newer) = " << scoreB << endl;
    cout << "hot(C, 20 votes, same time as A) = " << scoreC << endl;
    cout << "For equal votes, the newer post (B) always outranks the older one (C): " << (scoreB > scoreC ? "true" : "false") << endl;
    cout << "A's large vote advantage still outranks B's modest one-hour recency edge: " << (scoreA > scoreB ? "true" : "false") << endl;

    // Materialized-path comment tree.
    CommentTree tree;
    tree.addComment("c1", "");        // a top-level comment
    tree.addComment("c2", "c1");        // a reply to c1
    tree.addComment("c3", "c2");       // a reply to c2, nested two levels deep
    tree.addComment("c4", "");        // a separate, unrelated top-level comment
    tree.addComment("c5", "c4");        // a reply to c4

    cout << "Subtree under c1: ";
    for (const auto& c : tree.subtreeUnder("c1")) cout << c << " ";
    cout << endl;

    cout << "Subtree under c4: ";
    for (const auto& c : tree.subtreeUnder("c4")) cout << c << " ";
    cout << endl;

    return 0;
}
```

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        HotScoreCalculator calculator = new HotScoreCalculator();

        // Post A: 500 votes, posted at a fixed reference epoch.
        double scoreA = calculator.hotScore(500, 1700000000L);
        // Post B: only 20 votes, but posted 1 hour (3600 seconds) later than A.
        double scoreB = calculator.hotScore(20, 1700003600L);
        // Post C: also 20 votes, posted at the exact same time as A (same votes as B, but older).
        double scoreC = calculator.hotScore(20, 1700000000L);

        System.out.println("hot(A, 500 votes, older) = " + scoreA);
        System.out.println("hot(B, 20 votes, 1 hour newer) = " + scoreB);
        System.out.println("hot(C, 20 votes, same time as A) = " + scoreC);
        System.out.println("For equal votes, the newer post (B) always outranks the older one (C): " + (scoreB > scoreC));
        System.out.println("A's large vote advantage still outranks B's modest one-hour recency edge: " + (scoreA > scoreB));

        // Materialized-path comment tree.
        CommentTree tree = new CommentTree();
        tree.addComment("c1", null);       // a top-level comment
        tree.addComment("c2", "c1");        // a reply to c1
        tree.addComment("c3", "c1.c2");       // a reply to c2, nested two levels deep
        tree.addComment("c4", null);       // a separate, unrelated top-level comment
        tree.addComment("c5", "c4");        // a reply to c4

        System.out.println("Subtree under c1: " + tree.subtreeUnder("c1"));
        System.out.println("Subtree under c4: " + tree.subtreeUnder("c4"));
    }
}

// Computes Reddit's real, publicly documented hot-ranking formula: a
// logarithmic term from the vote total, plus a linear term from the post's
// own timestamp, so equal-vote posts always rank the newer one higher.
class HotScoreCalculator {
    private static final long EPOCH_OFFSET = 1134028003L; // reddit's own reference epoch offset, shifts every score equally

    double hotScore(long voteTotal, long postedAtEpochSeconds) {
        double order = Math.log10(Math.max(Math.abs(voteTotal), 1)); // diminishing returns per additional vote
        double sign = Long.signum(voteTotal);                             // +1, -1, or 0
        double seconds = postedAtEpochSeconds - EPOCH_OFFSET;                 // time term grows steadily with real elapsed time
        return sign * order + seconds / 45000.0;
    }
}

// Stores comments with a materialized path, each comment's path being its
// parent's path plus its own id, so an entire subtree is one prefix match.
class CommentTree {
    private final Map<String, String> pathById = new LinkedHashMap<>(); // commentId -> its own materialized path

    void addComment(String commentId, String parentId) {
        String path = (parentId == null) ? commentId : pathById.get(parentId) + "." + commentId;
        pathById.put(commentId, path);
    }

    // Returns every comment whose path is strictly under the given root
    // comment's own path, i.e. every reply anywhere in that subtree.
    List<String> subtreeUnder(String rootCommentId) {
        String rootPath = pathById.get(rootCommentId);
        List<String> result = new ArrayList<>();
        for (Map.Entry<String, String> entry : pathById.entrySet()) {
            if (entry.getValue().startsWith(rootPath + ".")) {
                result.add(entry.getKey());
            }
        }
        return result;
    }
}
```

---

## Deliverables Recap

- Architecture: a hot-ranking formula blending vote total and recency, fraud-checked votes, and materialized-path comment storage for efficient nested-thread reads.
- Capacity: millions of posts across hundreds of thousands of communities, tens of thousands of votes per second at peak, and threads holding tens of thousands of nested comments.
- The core techniques: Reddit's real hot-ranking formula and materialized-path comment trees, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a community-partitioned post store with a stored hot score, alongside a post-partitioned comment store keyed by materialized path.
- End-to-end workflows: a normal vote flow and a comment reply flow, both traced as sequence diagrams.
- Consistency: eventually consistent vote totals and a periodically recomputed hot ranking, never requiring instant, strong consistency on either.
- Trade-offs: materialized-path comments versus a plain adjacency list versus a fully denormalized tree, compared directly on subtree fetch cost and storage overhead.
