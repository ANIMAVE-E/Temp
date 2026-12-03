# Design Tinder

*High Level Design Interview Practice › Social Media Systems*

Difficulty: **Medium** · Asked: **Medium** · Companies: Match Group, Bumble · Full Access

Source: https://algorithmxlr8.io/hld-problems/design-tinder

## 1. Problem Statement

Design a location-based dating platform like Tinder, where a user swipes through a deck of nearby candidate profiles, and a connection, a match, only forms when both people independently swipe right on each other. Every social platform earlier in this project involved a one-way action, a follow, a like on a post, a comment, visible immediately to everyone. This one is built around the opposite: a one-sided like is never revealed to the other person at all, only a genuinely mutual, two-sided like ever becomes visible to anyone, and getting that guarantee right under real concurrency is the actual hard problem here.The technique that makes this both correct and comfortable is a conditional mutual-reveal pattern: every swipe is recorded privately, and a match is created, atomically, only at the exact moment a reverse like already exists, so neither person can ever learn about an unreciprocated interest in them.

---

## 2. Functional Requirements

A user should be shown a deck of nearby candidate profiles they have not yet judged. A user should be able to swipe left, pass, or right, like, on each candidate. A match should be created, and both users notified, only when each has independently swiped right on the other. A profile a user has already swiped on, in either direction, should never appear in their deck again.

---

## 3. Non-Functional Requirements

Five qualities matter here, and the first is the entire emotional premise the product is built on.

![True mutual opt-in, a fast, endless-seeming deck, never repeating an already-judged profile, relevant nearby candidates, and resistance to fake profiles](../images/design-tinder/1785229892681-101106775.png)

True mutual opt-in means a one-sided like must never be visible to the other person until they independently like back too, this is the single most important guarantee in the whole design. A fast, endless-seeming deck means the next candidate has to be ready to show instantly, swipe after swipe, with no visible pause. Never repeating an already-judged profile means once a user has swiped left or right on someone, that profile must never resurface for them again. Relevant, nearby candidates means the deck genuinely reflects the user's current location, not an arbitrary or stale one. And resistance to fake profiles means a bot or fabricated profile undermines the entire premise of matching with an actual, real person.

---

## 4. Clarifying Questions

- Is geospatial candidate discovery itself in scope in depth here, or can this design assume the same location-indexing approach used elsewhere in this project?
- Should a user be able to undo their most recent swipe, and how does that interact with the permanent no-repeat guarantee?
- Is there a daily swipe limit for free-tier users, and if so, how should it interact with an otherwise endless-seeming deck?
- How is a match, once created, expected to transition into a messaging conversation between the two users?
- What signals should profile verification rely on to catch fake or bot accounts before they ever enter anyone's deck?

---

## 5. Assumptions & Constraints

This design assumes geospatial candidate discovery reuses the same location-indexing approach this project's dedicated location-based designs use, and focuses instead on what is genuinely unique here, mutual opt-in matching. A swipe, once recorded in either direction, is assumed permanent and irreversible for the purposes of deck exclusion, an undo feature is treated as a separate, optional extension rather than the default behavior. Profile verification is assumed to run before a profile ever enters any deck at all, not as an afterthought applied only once a profile has already been shown.

---

## 6. Capacity Estimation

A platform at real scale might have tens of millions of active users, generating billions of swipes per day across the platform. Only a small fraction of right swipes ever become a mutual match, since a match genuinely requires both people to independently feel the same way. A long-time user's own permanent swipe history, the set of every profile they have ever judged, can grow into the thousands over time, and every single deck request has to exclude all of it efficiently.

![Tens of millions of active users, billions of swipes recorded per day, only a small fraction of right swipes becoming a mutual match, and a long-time user's permanent swipe history growing into the thousands](../images/design-tinder/1785229894288-333479964.png)

---

## 7. High-Level Architecture

A deck request goes to the deck service, which queries a geospatial candidate index for nearby, verified profiles and excludes anything in that user's own swipe history. Each swipe goes to the swipe service, which records it and, for a right swipe, asks the match service whether the other person has already swiped right in return; if so, a match is created atomically and a notifier alerts both users at once.

![A deck request pulls nearby, verified candidates excluding the user's own swipe history; each swipe is recorded, and a right swipe triggers a reverse-like check that atomically creates and notifies a mutual match](../images/design-tinder/1785229895840-34387382.png)

### 7.1 Mutual Opt-In Matching

When a user swipes right on someone, that action is recorded privately, the other person is never shown that they were liked. Only when the match service confirms the other person has already swiped right on this user too does a match get created, and only then are both people notified, together, at the same moment.

![A right swipe is stored privately and invisible to the other person; a match, and its notification to both people, is created only once a reverse like already exists](../images/design-tinder/1785229897407-65451420.png)

### 7.2 Geospatial Candidate Discovery

A user's current location is mapped into a geospatial index cell, and nearby candidates are pulled from that cell and its immediate neighbors, the same underlying geospatial indexing idea this project's dedicated location-based designs use elsewhere, applied here to profile discovery instead of a physical service.

![A user's location maps to a geospatial index cell, and nearby candidates are pulled from that cell and its immediate neighbors](../images/design-tinder/1785396016281-576120602.png)

### 7.3 Permanent Deck Exclusion

Unlike a short-form video feed's session-only de-duplication, a profile a user has ever swiped on, in either direction, is permanently excluded from their deck going forward, for as long as that user's account exists.

![A profile already judged, left or right, at any point in the past, is permanently excluded from that user's deck, never resurfacing again](../images/design-tinder/1785229900506-232377636.png)

---

## 8. Core Components

| Component | Responsibility | Why it exists | Scaling consideration |
|---|---|---|---|
| Deck Service | Builds a batch of nearby, unjudged, verified candidates for a user | The entry point for what a user actually sees to swipe through | Scales with active user count, partitioned by geography |
| Geospatial Candidate Index | Indexes profiles by location for efficient nearby lookups | Candidates must genuinely reflect a user's current location | Partitioned by geographic region |
| Swipe Service | Records every left or right swipe permanently | The permanent, authoritative record deck exclusion depends on | Scales with swipe volume, partitioned by swiping user |
| Match Service | Checks for a reverse like and atomically creates a match when found | This is where the mutual opt-in guarantee is actually enforced | Scales with right-swipe volume |
| Match Notifier | Alerts both users the moment a match is created | A match is meant to feel like a simultaneous, shared discovery | Scales with match volume |
| Profile Verification | Screens new profiles for authenticity before they enter any deck | A fake or bot profile undermines the entire product | Runs on new profile creation, not on the swipe hot path |

---

## 9. API Design

| Endpoint | Method | Purpose |
|---|---|---|
| /deck | GET | Fetch the next batch of nearby, unjudged candidate profiles |
| /swipes | POST | Record a left (pass) or right (like) swipe on a candidate |
| /matches | GET | Fetch the current user's list of mutual matches |

The swipe endpoint deliberately returns only whether a match was just created, never any information about whether the other person has swiped at all otherwise, since leaking that would directly violate the mutual opt-in guarantee.

---

## 10. Database Design

![User carrying their current location, Swipe recording every left or right judgment, and Match recording a confirmed mutual pair](../images/design-tinder/1785229902032-749839460.png)

Swipe is intentionally a private, one-directional record, only the swiper and the match service itself ever need to read it, and it is never exposed through any API to the person being swiped on until, and unless, a match actually forms.

---

## 11. Data Modeling Decisions

A user's swipe history is modeled as a permanent, append-only, per-user set rather than something that expires, since the no-repeat guarantee has to hold for the lifetime of the account, not just a session. A match is stored once, keyed by an unordered pair of user ids, rather than as two separate directional records, since a match is inherently a single, shared fact between two people, not two independent ones.

---

## 12. High-Level Data Flow

### 12.1 Swipe Flow, No Match Yet

![A right swipe is recorded, and since the other person has not yet swiped back, nothing becomes visible to either side](../images/design-tinder/1785229903451-937915856.png)

### 12.2 Match Flow

![A right swipe confirms a reverse like already exists, and a match is created and both users are notified together](../images/design-tinder/1785229905245-696814774.png)

---

## 13. Detailed Workflows

The happy path when there is no reciprocal like yet is the first swipe flow above, the swipe is recorded and nothing further happens visibly. The workflow worth walking through separately is the second half of a mutual match, when the second person's right swipe arrives, the match service finds the first person's earlier right swipe already on record, and creates the match right then, notifying both people at effectively the same moment, even though their two swipes may have happened hours or days apart.

---

## 14. Caching Strategy

![A user opening the app to a fresh, already-cached batch of unjudged candidates gets served instantly; an exhausted or first-ever batch triggers a new geospatial query, excluding already-judged profiles](../images/design-tinder/1785229906694-940320217.png)

Pre-building and caching a batch of several dozen candidates at once, rather than querying fresh for every single swipe, is what keeps swiping feel instant and endless rather than pausing to fetch the very next candidate one at a time.

---

## 15. Message Queues & Async Processing

![A newly created match is placed on a notification queue, consumed by workers that push a notification to both matched users simultaneously](../images/design-tinder/1785229908264-975975481.png)

Queuing match notifications keeps match creation itself fast, regardless of how notification delivery, push, email, or in-app, happens to perform at any given moment.

---

## 16. Load Balancing Strategy

![A deck request is routed by the user's current geospatial index cell, so candidates for one region are consistently served from the same geo partition](../images/design-tinder/1785396016550-260217793.png)

Partitioning by geography, rather than by user id, keeps a region's own candidate pool and its geospatial queries local to one partition, which matters far more here than an arbitrary, geography-blind partitioning scheme would.

---

## 17. Scaling Strategy

![Deck-build latency or swipe backlog falling behind, especially in one dense metro area, triggers adding more geo-partition capacity for that specific region](../images/design-tinder/1785396016551-798331797.png)

Because usage is naturally uneven across geography, a handful of dense metro areas generating far more swipe volume than sparser regions, scaling by geo-partition lets exactly the busiest regions get more capacity without over-provisioning quieter ones.

---

## 18. Database Scaling

The geospatial candidate index is partitioned by region and needs to stay reasonably fresh as users' locations update. Swipe history is partitioned by user and grows in a simple, append-only, permanent fashion, since deck exclusion always needs a fast, complete lookup against one user's own full history.

---

## 19. Consistency & Availability

![Whether a mutual match has actually been created is strongly consistent, exactly one match record regardless of how reciprocal swipes race; which nearby candidates appear in a deck is eventually consistent, a brief delay before a newly active nearby user shows up](../images/design-tinder/1785229912716-670635745.png)

Match creation cannot tolerate any ambiguity at all, either a match genuinely exists once or it does not, while deck freshness is comfortably allowed a small, ordinary delay, since a candidate appearing a few minutes late is a harmless, unnoticeable difference.

---

## 20. Reliability & Fault Tolerance

![Two users swiping right on each other at nearly the same instant is resolved by treating the reverse-like check and match creation as one atomic operation, so exactly one match record is ever created](../images/design-tinder/1785229914492-165120364.png)

Without this atomicity, two genuinely simultaneous right swipes could each independently observe no reverse like yet and neither side would ever create the match, or, worse, both sides could each create their own separate match record for the same pair, either outcome a real, visible bug in a feature the entire product depends on.

---

## 21. Security Considerations

![A newly created profile is checked for authenticity before it can ever enter any deck; a profile that fails is blocked and flagged for review rather than shown to real users](../images/design-tinder/1785229916118-49848384.png)

Fake profile resistance is this design's defining security concern, distinct from every other category's angle in this project, since a bot or fabricated profile does not just create noise, it directly deceives a real person into investing genuine emotional attention in something that was never real.

---

## 22. Monitoring & Observability

Deck-build latency, especially broken down by region, is the clearest signal of whether geospatial candidate discovery is keeping pace with usage in each area. Match creation rate versus right-swipe rate is worth watching too, a sudden, unexplained shift in that ratio can be an early signal of either a genuine behavior change or a profile-authenticity problem worth investigating.

---

## 23. Bottlenecks & Single Points of Failure

![An extremely dense metro area with far more candidates than an ordinary region, a user with an enormous permanent swipe history slowing deck exclusion checks, and a wave of fake profile creation attempting to flood the candidate pool](../images/design-tinder/1785229917665-960775951.png)

The second of these is mitigated the same way a large data structure is generally kept fast, an efficient, indexed exclusion check against a user's own swipe history rather than a linear scan, so even a very long-time user's deck build stays fast.

---

## 24. Trade-Offs

| Approach | Privacy of a one-sided like | Complexity | Where it breaks down |
|---|---|---|---|
| Mutual opt-in, private until reciprocated | Fully private, never revealed unless mutual | Requires an atomic reverse-like check on every right swipe | Requires careful handling of concurrent, near-simultaneous reciprocal swipes |
| Immediately visible likes, like a public social action | None, the other person sees it right away | Simpler, no reverse check needed | Creates real social pressure and awkwardness an unreciprocated like exposes |
| Anonymous browsing with no recorded likes at all | Total, nothing is ever stored | Simplest | No way to ever detect or create a genuine mutual match at all |

> Mutual opt-in matching is the right default because the product's entire emotional value proposition depends on a like feeling safe to give, a design that exposed one-sided interest, even occasionally, would undermine the very willingness to swipe honestly that makes the whole system work.

---

## 25. Cost Optimization

Pre-building and caching a full batch of candidates per deck request, rather than querying fresh on every single swipe, is the largest read-side cost optimization here. Geo-partitioning candidate discovery avoids ever running an expensive, platform-wide geospatial query when a user's realistic candidate pool is always naturally local to their own region.

---

## 26. Edge Cases

- Both users swipe right on each other within milliseconds of one another, correctly resulting in exactly one match record, never zero or two.
- A user travels to a new city and opens the app, correctly seeing a fresh deck reflecting their new location rather than their previous one.
- A user has swiped on nearly every available nearby profile, correctly seeing a smaller, honestly limited deck rather than a repeated profile.
- A fake profile slips past initial verification and is later confirmed inauthentic, correctly removed from every future deck and any of its unreciprocated likes discarded.

---

## 27. Production Considerations

A change to the match-creation logic needs particularly careful testing against concurrent, near-simultaneous swipes, not just the sequential happy path, since a bug here risks either silently missing a genuine match or, just as bad, creating duplicate ones. Changes to profile verification rules deserve caution around false positives, since incorrectly blocking a genuine user's profile is a direct, visible harm to a real person.

---

## 28. Future Improvements

A limited, time-boxed undo for a very recent swipe would address the common request to reverse an accidental pass, without weakening the permanent no-repeat guarantee for every other swipe. Smarter candidate ordering within a deck, weighing shared interests or mutual friends alongside pure geographic proximity, would likely improve match rates over today's geography-first approach.

---

## 29. Follow-Up Questions

- How would you support a limited, time-boxed undo for a recent swipe without breaking the permanent no-repeat guarantee?
- How would you extend deck ordering to weigh signals like shared interests, not just geographic proximity?
- How would you detect a coordinated wave of fake profile creation attempting to flood the candidate pool?

---

## 30. Final Architecture Diagram

![The complete system: a deck of nearby, verified, unjudged candidates is served for swiping, and a mutual right swipe atomically creates a match that notifies both users together, all watched by monitoring](../images/design-tinder/1785229919269-470379890.png)

---

## Complete Code Implementation

A real, self-contained, directly runnable implementation of mutual opt-in matching and permanent deck exclusion, in Java, Python, and C++, exactly as you would actually copy, compile and run it, demonstrating a one-sided right swipe producing no visible match, a genuine mutual match being created only once both sides have swiped right, and an already-judged profile correctly excluded from a future deck.

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        DatingService dating = new DatingService();

        // Alice swipes right on Bob. Bob has not swiped on Alice yet, so no match forms.
        System.out.println("Alice swipes right on Bob: " + dating.swipeRight("alice", "bob"));

        // Bob swipes right on Carol. Carol has not swiped on Bob yet, so no match forms.
        System.out.println("Bob swipes right on Carol: " + dating.swipeRight("bob", "carol"));

        // Bob swipes right on Alice. Alice already swiped right on Bob: a mutual match forms now.
        System.out.println("Bob swipes right on Alice: " + dating.swipeRight("bob", "alice"));

        // Carol swipes right on Bob. Bob already swiped right on Carol: a mutual match forms now too.
        System.out.println("Carol swipes right on Bob: " + dating.swipeRight("carol", "bob"));

        System.out.println("Total matches created: " + dating.matchCount());

        // Alice's deck should now exclude Bob, since she already swiped on him.
        List<String> aliceCandidates = Arrays.asList("bob", "dave", "erin");
        System.out.println("Alice's deck, excluding already-judged profiles: " + dating.buildDeck("alice", aliceCandidates));
    }
}

// Tracks one-way right swipes privately, creates a match only when both sides
// have swiped right on each other, and permanently excludes judged profiles
// (either direction) from a user's future deck.
class DatingService {
    private final Map<String, Set<String>> rightSwipesBySwiper = new HashMap<>(); // swiperId -> who they liked
    private final Map<String, Set<String>> everJudgedBySwiper = new HashMap<>();      // swiperId -> everyone they've swiped on, either direction
    private final Set<String> matchedPairKeys = new HashSet<>();                          // canonical "a|b" keys, a < b alphabetically

    // Returns "MATCH" if this reciprocates an existing right swipe from the
    // target, or "LIKED_NO_MATCH_YET" if the target has not swiped right on
    // this user yet.
    String swipeRight(String swiperId, String targetId) {
        everJudgedBySwiper.computeIfAbsent(swiperId, id -> new HashSet<>()).add(targetId);
        rightSwipesBySwiper.computeIfAbsent(swiperId, id -> new HashSet<>()).add(targetId);

        boolean targetAlreadyLikedSwiper = rightSwipesBySwiper
            .getOrDefault(targetId, Collections.emptySet())
            .contains(swiperId);

        if (targetAlreadyLikedSwiper) {
            matchedPairKeys.add(canonicalPairKey(swiperId, targetId)); // exactly one record, regardless of who swiped last
            return "MATCH";
        }
        return "LIKED_NO_MATCH_YET"; // never visible to the target until they swipe right too
    }

    void swipeLeft(String swiperId, String targetId) {
        everJudgedBySwiper.computeIfAbsent(swiperId, id -> new HashSet<>()).add(targetId); // still permanently excluded going forward
    }

    int matchCount() {
        return matchedPairKeys.size();
    }

    // Filters out any candidate this user has already judged, in either direction, ever.
    List<String> buildDeck(String userId, List<String> candidates) {
        Set<String> judged = everJudgedBySwiper.getOrDefault(userId, Collections.emptySet());
        List<String> deck = new ArrayList<>();
        for (String candidate : candidates) {
            if (!judged.contains(candidate)) deck.add(candidate);
        }
        return deck;
    }

    private String canonicalPairKey(String a, String b) {
        return (a.compareTo(b) < 0) ? (a + "|" + b) : (b + "|" + a); // order-independent, so both directions map to the same key
    }
}
```

**python**

```python
class DatingService:
    # Tracks one-way right swipes privately, creates a match only when both
    # sides have swiped right on each other, and permanently excludes judged
    # profiles (either direction) from a user's future deck.
    def __init__(self):
        self.right_swipes_by_swiper = {}  # swiperId -> set of who they liked
        self.ever_judged_by_swiper = {}   # swiperId -> everyone they've swiped on, either direction
        self.matched_pair_keys = set()    # canonical "a|b" keys, a < b alphabetically

    def swipe_right(self, swiper_id, target_id):
        self.ever_judged_by_swiper.setdefault(swiper_id, set()).add(target_id)
        self.right_swipes_by_swiper.setdefault(swiper_id, set()).add(target_id)

        target_already_liked_swiper = swiper_id in self.right_swipes_by_swiper.get(target_id, set())

        if target_already_liked_swiper:
            self.matched_pair_keys.add(self._canonical_pair_key(swiper_id, target_id))  # exactly one record, regardless of who swiped last
            return "MATCH"
        return "LIKED_NO_MATCH_YET"  # never visible to the target until they swipe right too

    def swipe_left(self, swiper_id, target_id):
        self.ever_judged_by_swiper.setdefault(swiper_id, set()).add(target_id)  # still permanently excluded going forward

    def match_count(self):
        return len(self.matched_pair_keys)

    def build_deck(self, user_id, candidates):
        judged = self.ever_judged_by_swiper.get(user_id, set())
        return [c for c in candidates if c not in judged]

    def _canonical_pair_key(self, a, b):
        return f"{a}|{b}" if a < b else f"{b}|{a}"  # order-independent, so both directions map to the same key


def main():
    dating = DatingService()

    # Alice swipes right on Bob. Bob has not swiped on Alice yet, so no match forms.
    print("Alice swipes right on Bob:", dating.swipe_right("alice", "bob"))

    # Bob swipes right on Carol. Carol has not swiped on Bob yet, so no match forms.
    print("Bob swipes right on Carol:", dating.swipe_right("bob", "carol"))

    # Bob swipes right on Alice. Alice already swiped right on Bob: a mutual match forms now.
    print("Bob swipes right on Alice:", dating.swipe_right("bob", "alice"))

    # Carol swipes right on Bob. Bob already swiped right on Carol: a mutual match forms now too.
    print("Carol swipes right on Bob:", dating.swipe_right("carol", "bob"))

    print("Total matches created:", dating.match_count())

    # Alice's deck should now exclude Bob, since she already swiped on him.
    alice_candidates = ["bob", "dave", "erin"]
    print("Alice's deck, excluding already-judged profiles:", dating.build_deck("alice", alice_candidates))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <set>
#include <vector>
#include <string>
using namespace std;

// Tracks one-way right swipes privately, creates a match only when both
// sides have swiped right on each other, and permanently excludes judged
// profiles (either direction) from a user's future deck.
class DatingService {
public:
    string swipeRight(const string& swiperId, const string& targetId) {
        everJudgedBySwiper[swiperId].insert(targetId);
        rightSwipesBySwiper[swiperId].insert(targetId);

        bool targetAlreadyLikedSwiper = rightSwipesBySwiper[targetId].count(swiperId) > 0;

        if (targetAlreadyLikedSwiper) {
            matchedPairKeys.insert(canonicalPairKey(swiperId, targetId)); // exactly one record, regardless of who swiped last
            return "MATCH";
        }
        return "LIKED_NO_MATCH_YET"; // never visible to the target until they swipe right too
    }

    void swipeLeft(const string& swiperId, const string& targetId) {
        everJudgedBySwiper[swiperId].insert(targetId); // still permanently excluded going forward
    }

    int matchCount() {
        return static_cast<int>(matchedPairKeys.size());
    }

    vector<string> buildDeck(const string& userId, const vector<string>& candidates) {
        const set<string>& judged = everJudgedBySwiper[userId];
        vector<string> deck;
        for (const auto& candidate : candidates) {
            if (judged.find(candidate) == judged.end()) deck.push_back(candidate);
        }
        return deck;
    }

private:
    map<string, set<string>> rightSwipesBySwiper; // swiperId -> set of who they liked
    map<string, set<string>> everJudgedBySwiper;     // swiperId -> everyone they've swiped on, either direction
    set<string> matchedPairKeys;                        // canonical "a|b" keys, a < b alphabetically

    string canonicalPairKey(const string& a, const string& b) {
        return (a < b) ? (a + "|" + b) : (b + "|" + a); // order-independent, so both directions map to the same key
    }
};

int main() {
    DatingService dating;

    // Alice swipes right on Bob. Bob has not swiped on Alice yet, so no match forms.
    cout << "Alice swipes right on Bob: " << dating.swipeRight("alice", "bob") << endl;

    // Bob swipes right on Carol. Carol has not swiped on Bob yet, so no match forms.
    cout << "Bob swipes right on Carol: " << dating.swipeRight("bob", "carol") << endl;

    // Bob swipes right on Alice. Alice already swiped right on Bob: a mutual match forms now.
    cout << "Bob swipes right on Alice: " << dating.swipeRight("bob", "alice") << endl;

    // Carol swipes right on Bob. Bob already swiped right on Carol: a mutual match forms now too.
    cout << "Carol swipes right on Bob: " << dating.swipeRight("carol", "bob") << endl;

    cout << "Total matches created: " << dating.matchCount() << endl;

    // Alice's deck should now exclude Bob, since she already swiped on him.
    vector<string> aliceCandidates = {"bob", "dave", "erin"};
    vector<string> deck = dating.buildDeck("alice", aliceCandidates);
    cout << "Alice's deck, excluding already-judged profiles: ";
    for (const auto& c : deck) cout << c << " ";
    cout << endl;

    return 0;
}
```

---

## Deliverables Recap

- Architecture: a geo-partitioned deck service excluding permanently-judged profiles, and a swipe service whose right swipes atomically create a mutual match only when reciprocated.
- Capacity: tens of millions of active users, billions of swipes per day, and only a small fraction of right swipes ever becoming a mutual match.
- The core techniques: conditional mutual-reveal matching and permanent deck exclusion, both worked through with a real, verified implementation in Java, Python, and C++.
- Database: a private, per-user swipe history alongside a pair-keyed match store recording only confirmed, mutual connections.
- End-to-end workflows: a one-sided swipe with no visible match yet, and a reciprocal swipe that creates and announces a match, both traced as sequence diagrams.
- Consistency: a strongly consistent, atomic match-creation guarantee paired with an eventually consistent, geographically local candidate deck.
- Trade-offs: private mutual opt-in versus immediately visible likes versus fully anonymous, unstored browsing, compared directly on privacy and whether a genuine match can ever be detected at all.
