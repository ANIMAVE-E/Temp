# Social Networking Service

*Low Level Design Interview Practice › Social & Content Platforms*

Difficulty: **N/A** · Asked: **High** · Companies: Meta, Twitter, Snap · Full Access

Source: https://algorithmxlr8.io/lld-problems/social-networking-service

## Content

## 1. Problem Statement

Design the core of a **social networking service** (Twitter/Instagram-style) built on a **directed follow graph**: any user can follow another without needing approval, unless the target has **blocked** them. Blocking a user immediately severs any existing follow relationship between the pair in either direction. A user's feed aggregates posts from everyone they follow, ranked not by raw recency but by an **engagement-weighted score that decays over time**, so a highly-engaged older post can still outrank a barely-engaged newer one.- **Actors:** User (follows, unfollows, blocks, posts, views a feed), SocialNetworkService (the core orchestrator).
- **Scope:** a directed follow/block graph, post authoring, and engagement-weighted feed ranking.

This differs from the LinkedIn design (symmetric connections requiring mutual acceptance, pure-recency feed ranking) by using an asymmetric one-way follow model with no approval step, a block mechanic that actively tears down existing edges, and a feed score that blends engagement with time decay instead of sorting by timestamp alone.

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Follow:** a user follows another directly, with no approval required, unless the target has blocked them.
- **Unfollow:** a user removes an existing follow relationship.
- **Block:** a user blocks another; this immediately removes any existing follow between the pair in either direction and prevents the blocked user from following them again.
- **Posting:** a user authors posts, each accumulating likes and comments over time.
- **Feed generation:** aggregate posts from everyone a user follows, ranked by an engagement-weighted, time-decayed score.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/social-networking-service/1784910308583-4490101.png)

- **Scalability:** supporting many users, follows, and posts must not require touching existing follow logic.
- **Extensibility:** a different scoring formula should plug in without rewriting the service.
- **Maintainability:** scoring, notification, and post creation are isolated in their own classes.
- **Performance:** feed generation is bounded by the number of accounts followed and their post counts.
- **Thread safety:** a follow and a block on the same pair submitted concurrently must resolve to a single consistent outcome.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Does following require approval (like LinkedIn connections), or is it always immediate (like Twitter follows)?
- Should blocking also hide the blocked user's past interactions (likes, comments) on the blocker's posts, or only affect the follow graph?
- Is engagement limited to likes and comments, or should shares/reposts factor into the score as well?
- Should the feed include reposts from followed accounts, or only their original posts?
- Should a blocked user be prevented from viewing the blocker's public posts entirely, or only from following them?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- Following is a directed, one-way relationship requiring no approval, unlike a mutual-acceptance connection model.
- **Blocking is a one-way action that actively tears down any existing follow edge between the pair**, in either direction, at the moment the block is applied.
- Engagement score considers only likes and comments (comments weighted twice as heavily as likes); reposts and shares are noted as a future extension.
- Time decay is modeled as a simple inverse-linear function of elapsed time for clarity; a production system would likely tune a more sophisticated decay curve.

---

## 6. Core Entities

The design centers on **two core entities**:

![](../images/social-networking-service/1784910310570-123517761.png)

- **User:** a member with a set of accounts they follow and a set of accounts they have blocked.
- **Post:** content authored by a user, carrying a timestamp, a like count, and a comment count.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/social-networking-service/1784910313290-677336896.png)

- **User to User (follows)** is many-to-many and directed (asymmetric).
- **User to User (blocks)** is many-to-many and directed.
- **User to Post** is one-to-many.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/social-networking-service/1784910328396-294490562.png)

---

## 9. Design Patterns Used

Three patterns keep scoring, notification, and post creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Feed Scoring)

**Why needed:** how a post is scored for feed ranking (engagement-weighted with decay today, perhaps machine-learning-driven relevance tomorrow) is a policy decision that changes independently of how follows and posts are stored.

![](../images/social-networking-service/1784910314954-806487976.png)

**Why it is the best fit:** a new scoring formula is a new strategy implementation, with zero changes to SocialNetworkService. **What it solves:** it isolates a frequently-tuned ranking algorithm from stable orchestration logic.

### 9.2 Observer Pattern (Notifications)

**Why needed:** follows, rejections, unfollows, and blocks are all events a real social platform would want to react to (push notifications, analytics).

![](../images/social-networking-service/1784910316690-942670890.png)

**Why it is the best fit:** SocialNetworkService does not need to know who is listening. **What it solves:** it decouples the core follow/block workflow from side effects.

### 9.3 Factory Pattern (Post Creation)

**Why needed:** post id generation should not be scattered across calling code.

![](../images/social-networking-service/1784910318653-678895303.png)

**Why it is the best fit:** every post is created through one consistent path. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **User:** attributes userId, name, following, blockedUsers; responsibility: represent a member and their own relationship sets.
- **Post:** attributes postId, authorId, content, timestamp, likeCount, commentCount; responsibility: represent one piece of authored content and its engagement.
- **PostFactory:** method createPost(authorId, content, timestamp); responsibility: generate sequential post ids.
- **SocialNetworkService:** the orchestrator; responsibility: manage follow and block state, score and rank feeds, and notify observers.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/social-networking-service/1784910320422-745300875.png)

- **PostScoringStrategy:** score(post, currentTime): returns a numeric ranking score for one post at a given point in time.
- **SocialObserver:** onUserFollowed / onFollowRejected / onUserUnfollowed / onUserBlocked: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **successful follow**, a **block that severs an existing follow**, and an **engagement-weighted feed ranking**.

### 12.1 Follow Succeeds

![](../images/social-networking-service/1784910335089-500627459.png)

### 12.2 Block Severs an Existing Follow

![](../images/social-networking-service/1784910336926-687933145.png)

### 12.3 Engagement-Weighted Feed Ranking

![](../images/social-networking-service/1784910338460-393304983.png)

---

## 13. Important Workflows

The **end-to-end workflows**, alongside their rejection branches, look like this:

![](../images/social-networking-service/1784910322433-540332866.png)

- **Follow path:** follow → not blocked and not already following → directed edge added.
- **Follow rejection paths:** follow → target has blocked the requester → rejected, or → already following → rejected.
- **Block path:** block → add to blocked set → remove any existing follow edge between the pair in either direction.
- **Feed path:** generate feed → gather posts from everyone followed → score each by engagement with time decay → sort descending.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **follow(followerId, followeeId):** adds a directed follow edge, or throws if blocked or already following.
- **unfollow(followerId, followeeId):** removes an existing follow edge.
- **blockUser(blockerId, blockedId):** adds to the blocker's blocked set and removes any existing follow between the pair.
- **generateFeed(userId, currentTime):** returns posts from followed accounts, ranked by the configured scoring strategy.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/social-networking-service/1784910324435-887609225.png)

- **FollowNotAllowedException:** the target user has blocked the requester.
- **AlreadyFollowingException:** the requester already follows the target.
- **InvalidUserException:** an unknown user id passed to any operation.

---

## 16. Concurrency Considerations

The **critical race** is a follow and a block on the same pair of users submitted at nearly the same moment.

![](../images/social-networking-service/1784910326413-288814321.png)

Synchronizing both operations on the target user's record ensures the follow-check and the block-and-remove step each happen **atomically**, so the system never ends up in a state where a blocked user is still following the blocker.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new scoring formula (machine-learning relevance, shares-weighted) is a new PostScoringStrategy implementation.
- A new notification channel (push, email digest) is a new SocialObserver implementation.
- Adding reposts to the feed candidate set is a small change to what generateFeed gathers, not a structural change.
- Mutual friend suggestions can reuse the follow graph in a manner similar to LinkedIn's BFS-based degree calculation.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** User tracks its own relationship sets, PostScoringStrategy computes scores, SocialObserver reacts to events, each for one reason to change.
- **Open/Closed:** new scoring or notification behavior extends via new classes, not edits to SocialNetworkService.
- **Liskov Substitution:** any PostScoringStrategy or SocialObserver implementation can replace another without breaking the service.
- **Interface Segregation:** SocialObserver exposes only the four lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** SocialNetworkService depends on the PostScoringStrategy and SocialObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- Blocking a user who was never following you is a no-op on the follow graph, just adds to the blocked set.
- A user attempting to follow themselves should be rejected, even though nothing in the block check would otherwise catch it.
- generateFeed for a user following zero accounts returns an empty list, not an error.
- A post with zero likes and zero comments still receives a positive-but-low score from time decay alone if the decay function does not floor at zero.

---

## 20. Complexity Analysis

- **follow / unfollow / blockUser:** O(1) average-case set operations.
- **generateFeed:** O(following count times their average post count) to gather candidates, plus O(n log n) to sort by score.
- **Space:** O(users plus follow edges plus posts) held in memory.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/social-networking-service/1784910340369-443687277.png)

- Follow and Block are both directed join tables on User, distinct from each other.
- An index on Post(authorId, timestamp) speeds up gathering candidate posts for a feed.

---

## 22. Improvements & Follow-Up Questions

- Add reposts and shares as additional engagement signals in the scoring formula.
- Support hiding a blocked user's ability to view the blocker's public posts entirely, not just their ability to follow.
- Precompute and incrementally update feed scores rather than recomputing on every read.
- In a distributed deployment, fan out new posts to followers' feed caches at write time (fan-out-on-write) for very high-follower accounts, rather than computing feeds live at read time for every request.

---

## Complete Code Implementation

User, Post and PostFactory:

**java**

```java
public class Main {
    public static void main(String[] args) {
        PostFactory factory = new PostFactory();
        User alice = new User("Alice", "Alice");
        alice.getFollowing().add("Bob");
        alice.getBlockedUsers().add("Mallory");
        System.out.println("User " + alice.getUserId() + " (" + alice.getName() + ")");
        System.out.println("Following " + alice.getFollowing().size() + ", blocked " + alice.getBlockedUsers().size());

        Post first = factory.createPost("Bob", "Post1", 0, 10, 2);
        Post second = factory.createPost("Bob", "Post2", 5, 1, 0);
        printPost(first);
        printPost(second);
    }

    static void printPost(Post post) {
        System.out.println(post.getPostId() + " by " + post.getAuthorId() + ": " + post.getContent()
                + " at t=" + post.getTimestamp() + ", likes " + post.getLikeCount() + ", comments " + post.getCommentCount());
    }
}

// A member of the network with their own follow and block relationships.
class User {
    private final String userId;                                        // unique id
    private final String name;                                           // display name
    private final java.util.Set<String> following = new java.util.HashSet<>();     // accounts this user follows
    private final java.util.Set<String> blockedUsers = new java.util.HashSet<>();   // accounts this user has blocked

    public User(String userId, String name) {
        this.userId = userId; // store id
        this.name = name;      // store name
    }

    public String getUserId() { return userId; }                          // id getter
    public String getName() { return name; }                               // name getter
    public java.util.Set<String> getFollowing() { return following; }       // following getter
    public java.util.Set<String> getBlockedUsers() { return blockedUsers; }  // blocked getter
}

// A piece of content authored by a user, with engagement counters.
class Post {
    private final String postId;    // unique id
    private final String authorId;   // who wrote it
    private final String content;     // post body
    private final int timestamp;       // when it was posted
    private int likeCount;              // accumulated likes
    private int commentCount;            // accumulated comments

    public Post(String postId, String authorId, String content, int timestamp, int likeCount, int commentCount) {
        this.postId = postId;         // store id
        this.authorId = authorId;      // store author
        this.content = content;         // store content
        this.timestamp = timestamp;      // store timestamp
        this.likeCount = likeCount;       // store starting likes
        this.commentCount = commentCount;  // store starting comments
    }

    public String getPostId() { return postId; }             // id getter
    public String getAuthorId() { return authorId; }           // author getter
    public String getContent() { return content; }              // content getter
    public int getTimestamp() { return timestamp; }               // timestamp getter
    public int getLikeCount() { return likeCount; }                 // like getter
    public int getCommentCount() { return commentCount; }             // comment getter
}

// Creates posts with sequential ids.
class PostFactory {
    private int counter = 0; // running id counter across all posts created

    public Post createPost(String authorId, String content, int timestamp, int likeCount, int commentCount) {
        counter++;                                                                       // bump id counter
        return new Post("POST-" + counter, authorId, content, timestamp, likeCount, commentCount); // e.g. POST-1
    }
}

```

**python**

```python
# A member of the network with their own follow and block relationships.
class User:
    def __init__(self, user_id, name):
        self.user_id = user_id  # unique id
        self.name = name          # display name
        self.following = set()     # accounts this user follows
        self.blocked_users = set()  # accounts this user has blocked

# A piece of content authored by a user, with engagement counters.
class Post:
    def __init__(self, post_id, author_id, content, timestamp, like_count, comment_count):
        self.post_id = post_id        # unique id
        self.author_id = author_id      # who wrote it
        self.content = content            # post body
        self.timestamp = timestamp          # when it was posted
        self.like_count = like_count          # accumulated likes
        self.comment_count = comment_count      # accumulated comments

# Creates posts with sequential ids.
class PostFactory:
    def __init__(self):
        self.counter = 0  # running id counter across all posts created

    def create_post(self, author_id, content, timestamp, like_count, comment_count):
        self.counter += 1  # bump id counter
        return Post(f"POST-{self.counter}", author_id, content, timestamp, like_count, comment_count)  # e.g. POST-1

def print_post(post):
    print(f"{post.post_id} by {post.author_id}: {post.content} at t={post.timestamp}, likes {post.like_count}, comments {post.comment_count}")

def main():
    factory = PostFactory()
    alice = User("Alice", "Alice")
    alice.following.add("Bob")
    alice.blocked_users.add("Mallory")
    print(f"User {alice.user_id} ({alice.name})")
    print(f"Following {len(alice.following)}, blocked {len(alice.blocked_users)}")

    first = factory.create_post("Bob", "Post1", 0, 10, 2)
    second = factory.create_post("Bob", "Post2", 5, 1, 0)
    print_post(first)
    print_post(second)

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <set>
using namespace std;

// A member of the network with their own follow and block relationships.
class User {
public:
    string userId;            // unique id
    string name;                // display name
    set<string> following;       // accounts this user follows
    set<string> blockedUsers;     // accounts this user has blocked

    User() {}
    User(string id, string n) : userId(id), name(n) {}
    // constructor stores id and name; following and blockedUsers start empty
};

// A piece of content authored by a user, with engagement counters.
class Post {
public:
    string postId;      // unique id
    string authorId;      // who wrote it
    string content;        // post body
    int timestamp;           // when it was posted
    int likeCount;             // accumulated likes
    int commentCount;            // accumulated comments

    Post() {}
    Post(string id, string author, string c, int ts, int likes, int comments)
        : postId(id), authorId(author), content(c), timestamp(ts), likeCount(likes), commentCount(comments) {}
    // constructor stores id, author, content, timestamp, and engagement counts
};

// Creates posts with sequential ids.
class PostFactory {
    int counter = 0; // running id counter across all posts created

public:
    Post createPost(string authorId, string content, int timestamp, int likeCount, int commentCount) {
        counter++;                                                                              // bump id counter
        return Post("POST-" + to_string(counter), authorId, content, timestamp, likeCount, commentCount); // e.g. POST-1
    }
};

void printPost(const Post& post) {
    cout << post.postId << " by " << post.authorId << ": " << post.content
         << " at t=" << post.timestamp << ", likes " << post.likeCount << ", comments " << post.commentCount << endl;
}

int main() {
    PostFactory factory;
    User alice("Alice", "Alice");
    alice.following.insert("Bob");
    alice.blockedUsers.insert("Mallory");
    cout << "User " << alice.userId << " (" << alice.name << ")" << endl;
    cout << "Following " << alice.following.size() << ", blocked " << alice.blockedUsers.size() << endl;

    Post first = factory.createPost("Bob", "Post1", 0, 10, 2);
    Post second = factory.createPost("Bob", "Post2", 5, 1, 0);
    printPost(first);
    printPost(second);
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        PostFactory factory = new PostFactory();
        User alice = new User("Alice", "Alice");
        alice.Following.Add("Bob");
        alice.BlockedUsers.Add("Mallory");
        Console.WriteLine("User " + alice.UserId + " (" + alice.Name + ")");
        Console.WriteLine("Following " + alice.Following.Count + ", blocked " + alice.BlockedUsers.Count);

        Post first = factory.CreatePost("Bob", "Post1", 0, 10, 2);
        Post second = factory.CreatePost("Bob", "Post2", 5, 1, 0);
        PrintPost(first);
        PrintPost(second);
    }

    static void PrintPost(Post post)
    {
        Console.WriteLine(post.PostId + " by " + post.AuthorId + ": " + post.Content
            + " at t=" + post.Timestamp + ", likes " + post.LikeCount + ", comments " + post.CommentCount);
    }
}

class User
{
    private readonly string userId;
    private readonly string name;
    private readonly HashSet<string> following = new HashSet<string>();
    private readonly HashSet<string> blockedUsers = new HashSet<string>();

    public User(string userId, string name)
    {
        this.userId = userId;
        this.name = name;
    }

    public string UserId { get { return userId; } }
    public string Name { get { return name; } }
    public HashSet<string> Following { get { return following; } }
    public HashSet<string> BlockedUsers { get { return blockedUsers; } }
}

class Post
{
    private readonly string postId;
    private readonly string authorId;
    private readonly string content;
    private readonly int timestamp;
    private int likeCount;
    private int commentCount;

    public Post(string postId, string authorId, string content, int timestamp, int likeCount, int commentCount)
    {
        this.postId = postId;
        this.authorId = authorId;
        this.content = content;
        this.timestamp = timestamp;
        this.likeCount = likeCount;
        this.commentCount = commentCount;
    }

    public string PostId { get { return postId; } }
    public string AuthorId { get { return authorId; } }
    public string Content { get { return content; } }
    public int Timestamp { get { return timestamp; } }
    public int LikeCount { get { return likeCount; } }
    public int CommentCount { get { return commentCount; } }
}

class PostFactory
{
    private int counter = 0;

    public Post CreatePost(string authorId, string content, int timestamp, int likeCount, int commentCount)
    {
        counter++;
        return new Post("POST-" + counter, authorId, content, timestamp, likeCount, commentCount);
    }
}

```

**go**

```go
package main

import "fmt"

type User struct {
	userID       string
	name         string
	following    map[string]bool
	blockedUsers map[string]bool
}

func NewUser(userID, name string) *User {
	return &User{userID: userID, name: name, following: make(map[string]bool), blockedUsers: make(map[string]bool)}
}

func (u *User) UserID() string                { return u.userID }
func (u *User) Name() string                  { return u.name }
func (u *User) Following() map[string]bool    { return u.following }
func (u *User) BlockedUsers() map[string]bool { return u.blockedUsers }

type Post struct {
	postID       string
	authorID     string
	content      string
	timestamp    int
	likeCount    int
	commentCount int
}

func NewPost(postID, authorID, content string, timestamp, likeCount, commentCount int) *Post {
	return &Post{postID: postID, authorID: authorID, content: content, timestamp: timestamp, likeCount: likeCount, commentCount: commentCount}
}

func (p *Post) PostID() string    { return p.postID }
func (p *Post) AuthorID() string  { return p.authorID }
func (p *Post) Content() string   { return p.content }
func (p *Post) Timestamp() int    { return p.timestamp }
func (p *Post) LikeCount() int    { return p.likeCount }
func (p *Post) CommentCount() int { return p.commentCount }

type PostFactory struct {
	counter int
}

func (f *PostFactory) CreatePost(authorID, content string, timestamp, likeCount, commentCount int) *Post {
	f.counter++
	return NewPost(fmt.Sprintf("POST-%d", f.counter), authorID, content, timestamp, likeCount, commentCount)
}

func printPost(post *Post) {
	fmt.Printf("%s by %s: %s at t=%d, likes %d, comments %d\n", post.PostID(), post.AuthorID(), post.Content(),
		post.Timestamp(), post.LikeCount(), post.CommentCount())
}

func main() {
	factory := &PostFactory{}
	alice := NewUser("Alice", "Alice")
	alice.Following()["Bob"] = true
	alice.BlockedUsers()["Mallory"] = true
	fmt.Printf("User %s (%s)\n", alice.UserID(), alice.Name())
	fmt.Printf("Following %d, blocked %d\n", len(alice.Following()), len(alice.BlockedUsers()))

	first := factory.CreatePost("Bob", "Post1", 0, 10, 2)
	second := factory.CreatePost("Bob", "Post2", 5, 1, 0)
	printPost(first)
	printPost(second)
}

```

PostScoringStrategy, EngagementDecayScoringStrategy, SocialObserver and ConsoleSocialObserver:

**java**

```java
public class Main {
    public static void main(String[] args) {
        PostScoringStrategy strategy = new EngagementDecayScoringStrategy();
        Post older = new Post("POST-1", "Bob", "Post1", 0, 10, 2);
        Post newer = new Post("POST-2", "Bob", "Post2", 5, 1, 0);
        System.out.println("Score of " + older.getContent() + " at t=10: " + String.format("%.2f", strategy.score(older, 10)));
        System.out.println("Score of " + newer.getContent() + " at t=10: " + String.format("%.2f", strategy.score(newer, 10)));

        SocialObserver observer = new ConsoleSocialObserver();
        observer.onUserFollowed("Alice", "Bob");
        observer.onFollowRejected("Alice", "Carol", "Blocked by target user");
        observer.onUserUnfollowed("Alice", "Bob");
        observer.onUserBlocked("Carol", "Alice");
    }
}

// Strategy interface: how a post is scored for feed ranking.
interface PostScoringStrategy {
    double score(Post post, int currentTime);
}

// Combines engagement (likes plus double-weighted comments) with a time-decay factor.
class EngagementDecayScoringStrategy implements PostScoringStrategy {
    @Override
    public double score(Post post, int currentTime) {
        double engagement = post.getLikeCount() + 2.0 * post.getCommentCount(); // comments count double
        int hoursAgo = Math.max(0, currentTime-post.getTimestamp());              // elapsed time, never negative
        return engagement / (1.0 + hoursAgo); // decays as the post ages, but never divides by zero
    }
}

// Observer interface: reacts to social lifecycle events.
interface SocialObserver {
    void onUserFollowed(String followerId, String followeeId);                    // follow succeeded
    void onFollowRejected(String followerId, String followeeId, String reason);     // follow blocked or duplicate
    void onUserUnfollowed(String followerId, String followeeId);                     // follow removed voluntarily
    void onUserBlocked(String blockerId, String blockedId);                           // block applied
}

// Simple observer that prints events to the console.
class ConsoleSocialObserver implements SocialObserver {
    @Override
    public void onUserFollowed(String followerId, String followeeId) {
        System.out.println(followerId + " followed " + followeeId);
    }

    @Override
    public void onFollowRejected(String followerId, String followeeId, String reason) {
        System.out.println("Follow rejected: " + followerId + " to " + followeeId + ": " + reason);
    }

    @Override
    public void onUserUnfollowed(String followerId, String followeeId) {
        System.out.println(followerId + " unfollowed " + followeeId);
    }

    @Override
    public void onUserBlocked(String blockerId, String blockedId) {
        System.out.println(blockerId + " blocked " + blockedId);
    }
}

class Post {
    private final String postId;
    private final String authorId;
    private final String content;
    private final int timestamp;
    private int likeCount;
    private int commentCount;

    public Post(String postId, String authorId, String content, int timestamp, int likeCount, int commentCount) {
        this.postId = postId;
        this.authorId = authorId;
        this.content = content;
        this.timestamp = timestamp;
        this.likeCount = likeCount;
        this.commentCount = commentCount;
    }

    public String getPostId() { return postId; }
    public String getAuthorId() { return authorId; }
    public String getContent() { return content; }
    public int getTimestamp() { return timestamp; }
    public int getLikeCount() { return likeCount; }
    public int getCommentCount() { return commentCount; }
}

```

**python**

```python
class Post:
    def __init__(self, post_id, author_id, content, timestamp, like_count, comment_count):
        self.post_id = post_id
        self.author_id = author_id
        self.content = content
        self.timestamp = timestamp
        self.like_count = like_count
        self.comment_count = comment_count

# Strategy interface: how a post is scored for feed ranking.
class PostScoringStrategy:
    def score(self, post, current_time):
        raise NotImplementedError

# Combines engagement (likes plus double-weighted comments) with a time-decay factor.
class EngagementDecayScoringStrategy(PostScoringStrategy):
    def score(self, post, current_time):
        engagement = post.like_count + 2.0 * post.comment_count  # comments count double
        hours_ago = max(0, current_time-post.timestamp)             # elapsed time, never negative
        return engagement / (1.0 + hours_ago)  # decays as the post ages, but never divides by zero

# Observer interface: reacts to social lifecycle events.
class SocialObserver:
    def on_user_followed(self, follower_id, followee_id): raise NotImplementedError
    def on_follow_rejected(self, follower_id, followee_id, reason): raise NotImplementedError
    def on_user_unfollowed(self, follower_id, followee_id): raise NotImplementedError
    def on_user_blocked(self, blocker_id, blocked_id): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleSocialObserver(SocialObserver):
    def on_user_followed(self, follower_id, followee_id):
        print(f"{follower_id} followed {followee_id}")

    def on_follow_rejected(self, follower_id, followee_id, reason):
        print(f"Follow rejected: {follower_id} to {followee_id}: {reason}")

    def on_user_unfollowed(self, follower_id, followee_id):
        print(f"{follower_id} unfollowed {followee_id}")

    def on_user_blocked(self, blocker_id, blocked_id):
        print(f"{blocker_id} blocked {blocked_id}")

def main():
    strategy = EngagementDecayScoringStrategy()
    older = Post("POST-1", "Bob", "Post1", 0, 10, 2)
    newer = Post("POST-2", "Bob", "Post2", 5, 1, 0)
    print(f"Score of {older.content} at t=10: {strategy.score(older, 10):.2f}")
    print(f"Score of {newer.content} at t=10: {strategy.score(newer, 10):.2f}")

    observer = ConsoleSocialObserver()
    observer.on_user_followed("Alice", "Bob")
    observer.on_follow_rejected("Alice", "Carol", "Blocked by target user")
    observer.on_user_unfollowed("Alice", "Bob")
    observer.on_user_blocked("Carol", "Alice")

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <iostream>
#include <iomanip>
#include <algorithm>
using namespace std;

class Post {
public:
    string postId;
    string authorId;
    string content;
    int timestamp;
    int likeCount;
    int commentCount;

    Post() {}
    Post(string id, string author, string c, int ts, int likes, int comments)
        : postId(id), authorId(author), content(c), timestamp(ts), likeCount(likes), commentCount(comments) {}
};

// Strategy interface: how a post is scored for feed ranking.
class PostScoringStrategy {
public:
    virtual double score(const Post& post, int currentTime) = 0;
    virtual ~PostScoringStrategy() {}
};

// Combines engagement (likes plus double-weighted comments) with a time-decay factor.
class EngagementDecayScoringStrategy : public PostScoringStrategy {
public:
    double score(const Post& post, int currentTime) override {
        double engagement = post.likeCount + 2.0 * post.commentCount; // comments count double
        int hoursAgo = max(0, currentTime-post.timestamp);              // elapsed time, never negative
        return engagement / (1.0 + hoursAgo); // decays as the post ages, but never divides by zero
    }
};

// Observer interface: reacts to social lifecycle events.
class SocialObserver {
public:
    virtual void onUserFollowed(const string& followerId, const string& followeeId) = 0;
    virtual void onFollowRejected(const string& followerId, const string& followeeId, const string& reason) = 0;
    virtual void onUserUnfollowed(const string& followerId, const string& followeeId) = 0;
    virtual void onUserBlocked(const string& blockerId, const string& blockedId) = 0;
    virtual ~SocialObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleSocialObserver : public SocialObserver {
public:
    void onUserFollowed(const string& followerId, const string& followeeId) override {
        cout << followerId << " followed " << followeeId << endl;
    }
    void onFollowRejected(const string& followerId, const string& followeeId, const string& reason) override {
        cout << "Follow rejected: " << followerId << " to " << followeeId << ": " << reason << endl;
    }
    void onUserUnfollowed(const string& followerId, const string& followeeId) override {
        cout << followerId << " unfollowed " << followeeId << endl;
    }
    void onUserBlocked(const string& blockerId, const string& blockedId) override {
        cout << blockerId << " blocked " << blockedId << endl;
    }
};

int main() {
    EngagementDecayScoringStrategy decay;
    PostScoringStrategy& strategy = decay;
    Post older("POST-1", "Bob", "Post1", 0, 10, 2);
    Post newer("POST-2", "Bob", "Post2", 5, 1, 0);
    cout << fixed << setprecision(2);
    cout << "Score of " << older.content << " at t=10: " << strategy.score(older, 10) << endl;
    cout << "Score of " << newer.content << " at t=10: " << strategy.score(newer, 10) << endl;

    ConsoleSocialObserver console;
    SocialObserver& observer = console;
    observer.onUserFollowed("Alice", "Bob");
    observer.onFollowRejected("Alice", "Carol", "Blocked by target user");
    observer.onUserUnfollowed("Alice", "Bob");
    observer.onUserBlocked("Carol", "Alice");
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    static void Main(string[] args)
    {
        PostScoringStrategy strategy = new EngagementDecayScoringStrategy();
        Post older = new Post("POST-1", "Bob", "Post1", 0, 10, 2);
        Post newer = new Post("POST-2", "Bob", "Post2", 5, 1, 0);
        Console.WriteLine("Score of " + older.Content + " at t=10: " + strategy.Score(older, 10).ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("Score of " + newer.Content + " at t=10: " + strategy.Score(newer, 10).ToString("F2", CultureInfo.InvariantCulture));

        SocialObserver observer = new ConsoleSocialObserver();
        observer.OnUserFollowed("Alice", "Bob");
        observer.OnFollowRejected("Alice", "Carol", "Blocked by target user");
        observer.OnUserUnfollowed("Alice", "Bob");
        observer.OnUserBlocked("Carol", "Alice");
    }
}

interface PostScoringStrategy
{
    double Score(Post post, int currentTime);
}

class EngagementDecayScoringStrategy : PostScoringStrategy
{
    public double Score(Post post, int currentTime)
    {
        double engagement = post.LikeCount + 2.0 * post.CommentCount;
        int hoursAgo = Math.Max(0, currentTime - post.Timestamp);
        return engagement / (1.0 + hoursAgo);
    }
}

interface SocialObserver
{
    void OnUserFollowed(string followerId, string followeeId);
    void OnFollowRejected(string followerId, string followeeId, string reason);
    void OnUserUnfollowed(string followerId, string followeeId);
    void OnUserBlocked(string blockerId, string blockedId);
}

class ConsoleSocialObserver : SocialObserver
{
    public void OnUserFollowed(string followerId, string followeeId)
    {
        Console.WriteLine(followerId + " followed " + followeeId);
    }

    public void OnFollowRejected(string followerId, string followeeId, string reason)
    {
        Console.WriteLine("Follow rejected: " + followerId + " to " + followeeId + ": " + reason);
    }

    public void OnUserUnfollowed(string followerId, string followeeId)
    {
        Console.WriteLine(followerId + " unfollowed " + followeeId);
    }

    public void OnUserBlocked(string blockerId, string blockedId)
    {
        Console.WriteLine(blockerId + " blocked " + blockedId);
    }
}

class Post
{
    private readonly string postId;
    private readonly string authorId;
    private readonly string content;
    private readonly int timestamp;
    private int likeCount;
    private int commentCount;

    public Post(string postId, string authorId, string content, int timestamp, int likeCount, int commentCount)
    {
        this.postId = postId;
        this.authorId = authorId;
        this.content = content;
        this.timestamp = timestamp;
        this.likeCount = likeCount;
        this.commentCount = commentCount;
    }

    public string PostId { get { return postId; } }
    public string AuthorId { get { return authorId; } }
    public string Content { get { return content; } }
    public int Timestamp { get { return timestamp; } }
    public int LikeCount { get { return likeCount; } }
    public int CommentCount { get { return commentCount; } }
}

```

**go**

```go
package main

import "fmt"

type PostScoringStrategy interface {
	Score(post *Post, currentTime int) float64
}

type EngagementDecayScoringStrategy struct{}

func (s *EngagementDecayScoringStrategy) Score(post *Post, currentTime int) float64 {
	engagement := float64(post.LikeCount()) + 2.0*float64(post.CommentCount())
	hoursAgo := maxInt(0, currentTime-post.Timestamp())
	return engagement / (1.0 + float64(hoursAgo))
}

func maxInt(a, b int) int {
	if a > b {
		return a
	}
	return b
}

type SocialObserver interface {
	OnUserFollowed(followerID, followeeID string)
	OnFollowRejected(followerID, followeeID, reason string)
	OnUserUnfollowed(followerID, followeeID string)
	OnUserBlocked(blockerID, blockedID string)
}

type ConsoleSocialObserver struct{}

func (o *ConsoleSocialObserver) OnUserFollowed(followerID, followeeID string) {
	fmt.Println(followerID + " followed " + followeeID)
}

func (o *ConsoleSocialObserver) OnFollowRejected(followerID, followeeID, reason string) {
	fmt.Println("Follow rejected: " + followerID + " to " + followeeID + ": " + reason)
}

func (o *ConsoleSocialObserver) OnUserUnfollowed(followerID, followeeID string) {
	fmt.Println(followerID + " unfollowed " + followeeID)
}

func (o *ConsoleSocialObserver) OnUserBlocked(blockerID, blockedID string) {
	fmt.Println(blockerID + " blocked " + blockedID)
}

type Post struct {
	postID       string
	authorID     string
	content      string
	timestamp    int
	likeCount    int
	commentCount int
}

func NewPost(postID, authorID, content string, timestamp, likeCount, commentCount int) *Post {
	return &Post{postID: postID, authorID: authorID, content: content, timestamp: timestamp, likeCount: likeCount, commentCount: commentCount}
}

func (p *Post) PostID() string    { return p.postID }
func (p *Post) AuthorID() string  { return p.authorID }
func (p *Post) Content() string   { return p.content }
func (p *Post) Timestamp() int    { return p.timestamp }
func (p *Post) LikeCount() int    { return p.likeCount }
func (p *Post) CommentCount() int { return p.commentCount }

func main() {
	var strategy PostScoringStrategy = &EngagementDecayScoringStrategy{}
	older := NewPost("POST-1", "Bob", "Post1", 0, 10, 2)
	newer := NewPost("POST-2", "Bob", "Post2", 5, 1, 0)
	fmt.Printf("Score of %s at t=10: %.2f\n", older.Content(), strategy.Score(older, 10))
	fmt.Printf("Score of %s at t=10: %.2f\n", newer.Content(), strategy.Score(newer, 10))

	var observer SocialObserver = &ConsoleSocialObserver{}
	observer.OnUserFollowed("Alice", "Bob")
	observer.OnFollowRejected("Alice", "Carol", "Blocked by target user")
	observer.OnUserUnfollowed("Alice", "Bob")
	observer.OnUserBlocked("Carol", "Alice")
}

```

SocialNetworkService, including follow, unfollow, block, and feed generation:

**java**

```java
public class Main {
    public static void main(String[] args) {
        SocialNetworkService service = new SocialNetworkService(new EngagementDecayScoringStrategy());
        service.addObserver(new ConsoleSocialObserver());
        service.addUser(new User("Alice", "Alice"));
        service.addUser(new User("Bob", "Bob"));
        service.addUser(new User("Carol", "Carol"));

        service.follow("Alice", "Bob");
        service.follow("Alice", "Carol");
        try {
            service.follow("Alice", "Bob");
        } catch (AlreadyFollowingException e) {
            System.out.println("Caught: " + e.getMessage());
        }

        service.follow("Bob", "Alice");
        service.blockUser("Alice", "Bob");
        try {
            service.follow("Bob", "Alice");
        } catch (FollowNotAllowedException e) {
            System.out.println("Caught: " + e.getMessage());
        }

        service.addPost(new Post("POST-1", "Carol", "Morning run", 8, 3, 1));
        service.addPost(new Post("POST-2", "Carol", "Old thread", 0, 20, 5));
        for (Post post : service.generateFeed("Alice", 10)) {
            System.out.println("Feed item: " + post.getContent());
        }

        service.unfollow("Alice", "Carol");
        System.out.println("Feed size after unfollow: " + service.generateFeed("Alice", 10).size());
    }
}

// Custom exceptions for the realistic failure modes.
class FollowNotAllowedException extends RuntimeException {
    public FollowNotAllowedException(String msg) { super(msg); }
}
class AlreadyFollowingException extends RuntimeException {
    public AlreadyFollowingException(String msg) { super(msg); }
}
class InvalidUserException extends RuntimeException {
    public InvalidUserException(String msg) { super(msg); }
}

// The core orchestrator tying every piece together.
class SocialNetworkService {
    private final java.util.Map<String, User> users = new java.util.HashMap<>();          // userId -> User
    private final java.util.Map<String, java.util.List<Post>> posts = new java.util.HashMap<>(); // authorId -> their posts
    private final PostScoringStrategy scoringStrategy; // pluggable ranking policy
    private final java.util.List<SocialObserver> observers = new java.util.ArrayList<>(); // listeners

    public SocialNetworkService(PostScoringStrategy scoringStrategy) {
        this.scoringStrategy = scoringStrategy; // store chosen policy
    }

    public void addUser(User user) { users.put(user.getUserId(), user); posts.put(user.getUserId(), new java.util.ArrayList<>()); } // register a user
    public void addObserver(SocialObserver observer) { observers.add(observer); } // register a listener
    public void addPost(Post post) { posts.get(post.getAuthorId()).add(post); }     // record a post

    // Follows a user, rejecting if blocked or already following.
    public synchronized void follow(String followerId, String followeeId) {
        User followee = users.get(followeeId);                                       // look up target
        if (followee.getBlockedUsers().contains(followerId)) {                          // target has blocked the requester
            for (SocialObserver obs : observers) obs.onFollowRejected(followerId, followeeId, "Blocked by target user"); // notify
            throw new FollowNotAllowedException(followeeId + " has blocked " + followerId);
        }
        User follower = users.get(followerId);                                          // look up requester
        if (follower.getFollowing().contains(followeeId)) {                               // already following
            for (SocialObserver obs : observers) obs.onFollowRejected(followerId, followeeId, "Already following"); // notify
            throw new AlreadyFollowingException(followerId + " already follows " + followeeId);
        }
        follower.getFollowing().add(followeeId);                                           // add the directed edge
        for (SocialObserver obs : observers) obs.onUserFollowed(followerId, followeeId);    // notify
    }

    // Removes an existing follow relationship.
    public synchronized void unfollow(String followerId, String followeeId) {
        users.get(followerId).getFollowing().remove(followeeId);            // drop the edge if present
        for (SocialObserver obs : observers) obs.onUserUnfollowed(followerId, followeeId); // notify
    }

    // Blocks a user, severing any existing follow edge between the pair in either direction.
    public synchronized void blockUser(String blockerId, String blockedId) {
        users.get(blockerId).getBlockedUsers().add(blockedId);                 // record the block
        users.get(blockedId).getFollowing().remove(blockerId);                   // blocked user no longer follows the blocker
        users.get(blockerId).getFollowing().remove(blockedId);                    // blocker no longer follows the blocked user either
        for (SocialObserver obs : observers) obs.onUserBlocked(blockerId, blockedId); // notify
    }

    // Gathers posts from everyone followed, scores them, and returns them sorted descending.
    public java.util.List<Post> generateFeed(String userId, int currentTime) {
        java.util.List<Post> candidates = new java.util.ArrayList<>();          // gathered posts
        for (String followedId : users.get(userId).getFollowing()) {             // scan every followed account
            candidates.addAll(posts.get(followedId));                              // include all their posts
        }
        candidates.sort((a, b) -> Double.compare(                                  // sort descending by score
                scoringStrategy.score(b, currentTime), scoringStrategy.score(a, currentTime)));
        return candidates; // ranked feed
    }
}

class User {
    private final String userId;
    private final String name;
    private final java.util.Set<String> following = new java.util.HashSet<>();
    private final java.util.Set<String> blockedUsers = new java.util.HashSet<>();

    public User(String userId, String name) {
        this.userId = userId;
        this.name = name;
    }

    public String getUserId() { return userId; }
    public String getName() { return name; }
    public java.util.Set<String> getFollowing() { return following; }
    public java.util.Set<String> getBlockedUsers() { return blockedUsers; }
}

class Post {
    private final String postId;
    private final String authorId;
    private final String content;
    private final int timestamp;
    private int likeCount;
    private int commentCount;

    public Post(String postId, String authorId, String content, int timestamp, int likeCount, int commentCount) {
        this.postId = postId;
        this.authorId = authorId;
        this.content = content;
        this.timestamp = timestamp;
        this.likeCount = likeCount;
        this.commentCount = commentCount;
    }

    public String getPostId() { return postId; }
    public String getAuthorId() { return authorId; }
    public String getContent() { return content; }
    public int getTimestamp() { return timestamp; }
    public int getLikeCount() { return likeCount; }
    public int getCommentCount() { return commentCount; }
}

interface PostScoringStrategy {
    double score(Post post, int currentTime);
}

class EngagementDecayScoringStrategy implements PostScoringStrategy {
    @Override
    public double score(Post post, int currentTime) {
        double engagement = post.getLikeCount() + 2.0 * post.getCommentCount();
        int hoursAgo = Math.max(0, currentTime-post.getTimestamp());
        return engagement / (1.0 + hoursAgo);
    }
}

interface SocialObserver {
    void onUserFollowed(String followerId, String followeeId);
    void onFollowRejected(String followerId, String followeeId, String reason);
    void onUserUnfollowed(String followerId, String followeeId);
    void onUserBlocked(String blockerId, String blockedId);
}

class ConsoleSocialObserver implements SocialObserver {
    @Override
    public void onUserFollowed(String followerId, String followeeId) {
        System.out.println(followerId + " followed " + followeeId);
    }

    @Override
    public void onFollowRejected(String followerId, String followeeId, String reason) {
        System.out.println("Follow rejected: " + followerId + " to " + followeeId + ": " + reason);
    }

    @Override
    public void onUserUnfollowed(String followerId, String followeeId) {
        System.out.println(followerId + " unfollowed " + followeeId);
    }

    @Override
    public void onUserBlocked(String blockerId, String blockedId) {
        System.out.println(blockerId + " blocked " + blockedId);
    }
}

```

**python**

```python
class User:
    def __init__(self, user_id, name):
        self.user_id = user_id
        self.name = name
        self.following = set()
        self.blocked_users = set()

class Post:
    def __init__(self, post_id, author_id, content, timestamp, like_count, comment_count):
        self.post_id = post_id
        self.author_id = author_id
        self.content = content
        self.timestamp = timestamp
        self.like_count = like_count
        self.comment_count = comment_count

class EngagementDecayScoringStrategy:
    def score(self, post, current_time):
        engagement = post.like_count + 2.0 * post.comment_count
        hours_ago = max(0, current_time-post.timestamp)
        return engagement / (1.0 + hours_ago)

class ConsoleSocialObserver:
    def on_user_followed(self, follower_id, followee_id):
        print(f"{follower_id} followed {followee_id}")

    def on_follow_rejected(self, follower_id, followee_id, reason):
        print(f"Follow rejected: {follower_id} to {followee_id}: {reason}")

    def on_user_unfollowed(self, follower_id, followee_id):
        print(f"{follower_id} unfollowed {followee_id}")

    def on_user_blocked(self, blocker_id, blocked_id):
        print(f"{blocker_id} blocked {blocked_id}")

# Custom exceptions for the realistic failure modes.
class FollowNotAllowedException(Exception): pass
class AlreadyFollowingException(Exception): pass
class InvalidUserException(Exception): pass

# The core orchestrator tying every piece together.
class SocialNetworkService:
    def __init__(self, scoring_strategy):
        self.users = {}             # userId -> User
        self.posts = {}             # authorId -> their posts
        self.scoring_strategy = scoring_strategy  # pluggable ranking policy
        self.observers = []          # listeners

    def add_user(self, user):
        self.users[user.user_id] = user  # register a user
        self.posts[user.user_id] = []      # init their post list

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def add_post(self, post):
        self.posts[post.author_id].append(post)  # record a post

    def follow(self, follower_id, followee_id):
        followee = self.users[followee_id]  # look up target
        if follower_id in followee.blocked_users:  # target has blocked the requester
            for obs in self.observers:
                obs.on_follow_rejected(follower_id, followee_id, "Blocked by target user")  # notify
            raise FollowNotAllowedException(f"{followee_id} has blocked {follower_id}")
        follower = self.users[follower_id]  # look up requester
        if followee_id in follower.following:  # already following
            for obs in self.observers:
                obs.on_follow_rejected(follower_id, followee_id, "Already following")  # notify
            raise AlreadyFollowingException(f"{follower_id} already follows {followee_id}")
        follower.following.add(followee_id)  # add the directed edge
        for obs in self.observers:
            obs.on_user_followed(follower_id, followee_id)  # notify

    def unfollow(self, follower_id, followee_id):
        self.users[follower_id].following.discard(followee_id)  # drop the edge if present
        for obs in self.observers:
            obs.on_user_unfollowed(follower_id, followee_id)  # notify

    def block_user(self, blocker_id, blocked_id):
        self.users[blocker_id].blocked_users.add(blocked_id)         # record the block
        self.users[blocked_id].following.discard(blocker_id)           # blocked user no longer follows the blocker
        self.users[blocker_id].following.discard(blocked_id)             # blocker no longer follows the blocked user either
        for obs in self.observers:
            obs.on_user_blocked(blocker_id, blocked_id)  # notify

    def generate_feed(self, user_id, current_time):
        candidates = []  # gathered posts
        for followed_id in self.users[user_id].following:  # scan every followed account
            candidates.extend(self.posts[followed_id])          # include all their posts
        candidates.sort(key=lambda post: self.scoring_strategy.score(post, current_time), reverse=True)  # sort descending by score
        return candidates  # ranked feed

def main():
    service = SocialNetworkService(EngagementDecayScoringStrategy())
    service.add_observer(ConsoleSocialObserver())
    service.add_user(User("Alice", "Alice"))
    service.add_user(User("Bob", "Bob"))
    service.add_user(User("Carol", "Carol"))

    service.follow("Alice", "Bob")
    service.follow("Alice", "Carol")
    try:
        service.follow("Alice", "Bob")
    except AlreadyFollowingException as e:
        print(f"Caught: {e}")

    service.follow("Bob", "Alice")
    service.block_user("Alice", "Bob")
    try:
        service.follow("Bob", "Alice")
    except FollowNotAllowedException as e:
        print(f"Caught: {e}")

    service.add_post(Post("POST-1", "Carol", "Morning run", 8, 3, 1))
    service.add_post(Post("POST-2", "Carol", "Old thread", 0, 20, 5))
    for post in service.generate_feed("Alice", 10):
        print(f"Feed item: {post.content}")

    service.unfollow("Alice", "Carol")
    print(f"Feed size after unfollow: {len(service.generate_feed('Alice', 10))}")

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <set>
#include <memory>
#include <algorithm>
#include <stdexcept>
using namespace std;

class User {
public:
    string userId;
    string name;
    set<string> following;
    set<string> blockedUsers;

    User() {}
    User(string id, string n) : userId(id), name(n) {}
};

class Post {
public:
    string postId;
    string authorId;
    string content;
    int timestamp;
    int likeCount;
    int commentCount;

    Post() {}
    Post(string id, string author, string c, int ts, int likes, int comments)
        : postId(id), authorId(author), content(c), timestamp(ts), likeCount(likes), commentCount(comments) {}
};

class PostScoringStrategy {
public:
    virtual double score(const Post& post, int currentTime) = 0;
    virtual ~PostScoringStrategy() {}
};

class EngagementDecayScoringStrategy : public PostScoringStrategy {
public:
    double score(const Post& post, int currentTime) override {
        double engagement = post.likeCount + 2.0 * post.commentCount;
        int hoursAgo = max(0, currentTime-post.timestamp);
        return engagement / (1.0 + hoursAgo);
    }
};

class SocialObserver {
public:
    virtual void onUserFollowed(const string& followerId, const string& followeeId) = 0;
    virtual void onFollowRejected(const string& followerId, const string& followeeId, const string& reason) = 0;
    virtual void onUserUnfollowed(const string& followerId, const string& followeeId) = 0;
    virtual void onUserBlocked(const string& blockerId, const string& blockedId) = 0;
    virtual ~SocialObserver() {}
};

class ConsoleSocialObserver : public SocialObserver {
public:
    void onUserFollowed(const string& followerId, const string& followeeId) override {
        cout << followerId << " followed " << followeeId << endl;
    }
    void onFollowRejected(const string& followerId, const string& followeeId, const string& reason) override {
        cout << "Follow rejected: " << followerId << " to " << followeeId << ": " << reason << endl;
    }
    void onUserUnfollowed(const string& followerId, const string& followeeId) override {
        cout << followerId << " unfollowed " << followeeId << endl;
    }
    void onUserBlocked(const string& blockerId, const string& blockedId) override {
        cout << blockerId << " blocked " << blockedId << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class FollowNotAllowedException : public runtime_error {
public: FollowNotAllowedException(const string& msg) : runtime_error(msg) {}
};
class AlreadyFollowingException : public runtime_error {
public: AlreadyFollowingException(const string& msg) : runtime_error(msg) {}
};
class InvalidUserException : public runtime_error {
public: InvalidUserException(const string& msg) : runtime_error(msg) {}
};

// The core orchestrator tying every piece together.
class SocialNetworkService {
    map<string, User> users;                        // userId -> User
    map<string, vector<Post>> posts;                // authorId -> their posts
    shared_ptr<PostScoringStrategy> scoringStrategy; // pluggable ranking policy
    vector<shared_ptr<SocialObserver>> observers;     // listeners

public:
    SocialNetworkService(shared_ptr<PostScoringStrategy> strategy) : scoringStrategy(strategy) {}

    void addUser(User user) { users.insert({user.userId, user}); posts[user.userId] = {}; } // register a user
    void addObserver(shared_ptr<SocialObserver> observer) { observers.push_back(observer); } // register a listener
    void addPost(Post post) { posts[post.authorId].push_back(post); } // record a post

    void follow(string followerId, string followeeId) {
        User& followee = users.at(followeeId);                                 // look up target
        if (followee.blockedUsers.count(followerId)) {                            // target has blocked the requester
            for (auto& obs : observers) obs->onFollowRejected(followerId, followeeId, "Blocked by target user"); // notify
            throw FollowNotAllowedException(followeeId + " has blocked " + followerId);
        }
        User& follower = users.at(followerId);                                    // look up requester
        if (follower.following.count(followeeId)) {                                 // already following
            for (auto& obs : observers) obs->onFollowRejected(followerId, followeeId, "Already following"); // notify
            throw AlreadyFollowingException(followerId + " already follows " + followeeId);
        }
        follower.following.insert(followeeId);                                       // add the directed edge
        for (auto& obs : observers) obs->onUserFollowed(followerId, followeeId);       // notify
    }

    void unfollow(string followerId, string followeeId) {
        users.at(followerId).following.erase(followeeId);                     // drop the edge if present
        for (auto& obs : observers) obs->onUserUnfollowed(followerId, followeeId); // notify
    }

    void blockUser(string blockerId, string blockedId) {
        users.at(blockerId).blockedUsers.insert(blockedId);                    // record the block
        users.at(blockedId).following.erase(blockerId);                         // blocked user no longer follows the blocker
        users.at(blockerId).following.erase(blockedId);                          // blocker no longer follows the blocked user either
        for (auto& obs : observers) obs->onUserBlocked(blockerId, blockedId);      // notify
    }

    vector<Post> generateFeed(string userId, int currentTime) {
        vector<Post> candidates;                                              // gathered posts
        for (auto& followedId : users.at(userId).following) {                    // scan every followed account
            for (auto& post : posts[followedId]) candidates.push_back(post);        // include all their posts
        }
        std::sort(candidates.begin(), candidates.end(), [&](const Post& a, const Post& b) { // sort descending by score
            return scoringStrategy->score(a, currentTime) > scoringStrategy->score(b, currentTime);
        });
        return candidates; // ranked feed
    }
};

int main() {
    SocialNetworkService service(make_shared<EngagementDecayScoringStrategy>());
    service.addObserver(make_shared<ConsoleSocialObserver>());
    service.addUser(User("Alice", "Alice"));
    service.addUser(User("Bob", "Bob"));
    service.addUser(User("Carol", "Carol"));

    service.follow("Alice", "Bob");
    service.follow("Alice", "Carol");
    try {
        service.follow("Alice", "Bob");
    } catch (AlreadyFollowingException& e) {
        cout << "Caught: " << e.what() << endl;
    }

    service.follow("Bob", "Alice");
    service.blockUser("Alice", "Bob");
    try {
        service.follow("Bob", "Alice");
    } catch (FollowNotAllowedException& e) {
        cout << "Caught: " << e.what() << endl;
    }

    service.addPost(Post("POST-1", "Carol", "Morning run", 8, 3, 1));
    service.addPost(Post("POST-2", "Carol", "Old thread", 0, 20, 5));
    for (auto& post : service.generateFeed("Alice", 10)) {
        cout << "Feed item: " << post.content << endl;
    }

    service.unfollow("Alice", "Carol");
    cout << "Feed size after unfollow: " << service.generateFeed("Alice", 10).size() << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        SocialNetworkService service = new SocialNetworkService(new EngagementDecayScoringStrategy());
        service.AddObserver(new ConsoleSocialObserver());
        service.AddUser(new User("Alice", "Alice"));
        service.AddUser(new User("Bob", "Bob"));
        service.AddUser(new User("Carol", "Carol"));

        service.Follow("Alice", "Bob");
        service.Follow("Alice", "Carol");
        try
        {
            service.Follow("Alice", "Bob");
        }
        catch (AlreadyFollowingException e)
        {
            Console.WriteLine("Caught: " + e.Message);
        }

        service.Follow("Bob", "Alice");
        service.BlockUser("Alice", "Bob");
        try
        {
            service.Follow("Bob", "Alice");
        }
        catch (FollowNotAllowedException e)
        {
            Console.WriteLine("Caught: " + e.Message);
        }

        service.AddPost(new Post("POST-1", "Carol", "Morning run", 8, 3, 1));
        service.AddPost(new Post("POST-2", "Carol", "Old thread", 0, 20, 5));
        foreach (Post post in service.GenerateFeed("Alice", 10))
        {
            Console.WriteLine("Feed item: " + post.Content);
        }

        service.Unfollow("Alice", "Carol");
        Console.WriteLine("Feed size after unfollow: " + service.GenerateFeed("Alice", 10).Count);
    }
}

class User
{
    private readonly string userId;
    private readonly string name;
    private readonly HashSet<string> following = new HashSet<string>();
    private readonly HashSet<string> blockedUsers = new HashSet<string>();

    public User(string userId, string name)
    {
        this.userId = userId;
        this.name = name;
    }

    public string UserId { get { return userId; } }
    public string Name { get { return name; } }
    public HashSet<string> Following { get { return following; } }
    public HashSet<string> BlockedUsers { get { return blockedUsers; } }
}

class Post
{
    private readonly string postId;
    private readonly string authorId;
    private readonly string content;
    private readonly int timestamp;
    private int likeCount;
    private int commentCount;

    public Post(string postId, string authorId, string content, int timestamp, int likeCount, int commentCount)
    {
        this.postId = postId;
        this.authorId = authorId;
        this.content = content;
        this.timestamp = timestamp;
        this.likeCount = likeCount;
        this.commentCount = commentCount;
    }

    public string PostId { get { return postId; } }
    public string AuthorId { get { return authorId; } }
    public string Content { get { return content; } }
    public int Timestamp { get { return timestamp; } }
    public int LikeCount { get { return likeCount; } }
    public int CommentCount { get { return commentCount; } }
}

interface PostScoringStrategy
{
    double Score(Post post, int currentTime);
}

class EngagementDecayScoringStrategy : PostScoringStrategy
{
    public double Score(Post post, int currentTime)
    {
        double engagement = post.LikeCount + 2.0 * post.CommentCount;
        int hoursAgo = Math.Max(0, currentTime - post.Timestamp);
        return engagement / (1.0 + hoursAgo);
    }
}

interface SocialObserver
{
    void OnUserFollowed(string followerId, string followeeId);
    void OnFollowRejected(string followerId, string followeeId, string reason);
    void OnUserUnfollowed(string followerId, string followeeId);
    void OnUserBlocked(string blockerId, string blockedId);
}

class ConsoleSocialObserver : SocialObserver
{
    public void OnUserFollowed(string followerId, string followeeId)
    {
        Console.WriteLine(followerId + " followed " + followeeId);
    }

    public void OnFollowRejected(string followerId, string followeeId, string reason)
    {
        Console.WriteLine("Follow rejected: " + followerId + " to " + followeeId + ": " + reason);
    }

    public void OnUserUnfollowed(string followerId, string followeeId)
    {
        Console.WriteLine(followerId + " unfollowed " + followeeId);
    }

    public void OnUserBlocked(string blockerId, string blockedId)
    {
        Console.WriteLine(blockerId + " blocked " + blockedId);
    }
}

class FollowNotAllowedException : Exception
{
    public FollowNotAllowedException(string msg) : base(msg) { }
}

class AlreadyFollowingException : Exception
{
    public AlreadyFollowingException(string msg) : base(msg) { }
}

class InvalidUserException : Exception
{
    public InvalidUserException(string msg) : base(msg) { }
}

class SocialNetworkService
{
    private readonly Dictionary<string, User> users = new Dictionary<string, User>();
    private readonly Dictionary<string, List<Post>> posts = new Dictionary<string, List<Post>>();
    private readonly PostScoringStrategy scoringStrategy;
    private readonly List<SocialObserver> observers = new List<SocialObserver>();
    private readonly object sync = new object();

    public SocialNetworkService(PostScoringStrategy scoringStrategy)
    {
        this.scoringStrategy = scoringStrategy;
    }

    public void AddUser(User user) { users[user.UserId] = user; posts[user.UserId] = new List<Post>(); }
    public void AddObserver(SocialObserver observer) { observers.Add(observer); }
    public void AddPost(Post post) { posts[post.AuthorId].Add(post); }

    public void Follow(string followerId, string followeeId)
    {
        lock (sync)
        {
            User followee = users[followeeId];
            if (followee.BlockedUsers.Contains(followerId))
            {
                foreach (SocialObserver obs in observers) obs.OnFollowRejected(followerId, followeeId, "Blocked by target user");
                throw new FollowNotAllowedException(followeeId + " has blocked " + followerId);
            }
            User follower = users[followerId];
            if (follower.Following.Contains(followeeId))
            {
                foreach (SocialObserver obs in observers) obs.OnFollowRejected(followerId, followeeId, "Already following");
                throw new AlreadyFollowingException(followerId + " already follows " + followeeId);
            }
            follower.Following.Add(followeeId);
            foreach (SocialObserver obs in observers) obs.OnUserFollowed(followerId, followeeId);
        }
    }

    public void Unfollow(string followerId, string followeeId)
    {
        lock (sync)
        {
            users[followerId].Following.Remove(followeeId);
            foreach (SocialObserver obs in observers) obs.OnUserUnfollowed(followerId, followeeId);
        }
    }

    public void BlockUser(string blockerId, string blockedId)
    {
        lock (sync)
        {
            users[blockerId].BlockedUsers.Add(blockedId);
            users[blockedId].Following.Remove(blockerId);
            users[blockerId].Following.Remove(blockedId);
            foreach (SocialObserver obs in observers) obs.OnUserBlocked(blockerId, blockedId);
        }
    }

    public List<Post> GenerateFeed(string userId, int currentTime)
    {
        List<Post> candidates = new List<Post>();
        foreach (string followedId in users[userId].Following)
        {
            candidates.AddRange(posts[followedId]);
        }
        candidates.Sort((a, b) => scoringStrategy.Score(b, currentTime).CompareTo(scoringStrategy.Score(a, currentTime)));
        return candidates;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"sync"
)

type User struct {
	userID       string
	name         string
	following    map[string]bool
	blockedUsers map[string]bool
}

func NewUser(userID, name string) *User {
	return &User{userID: userID, name: name, following: make(map[string]bool), blockedUsers: make(map[string]bool)}
}

func (u *User) UserID() string                { return u.userID }
func (u *User) Name() string                  { return u.name }
func (u *User) Following() map[string]bool    { return u.following }
func (u *User) BlockedUsers() map[string]bool { return u.blockedUsers }

type Post struct {
	postID       string
	authorID     string
	content      string
	timestamp    int
	likeCount    int
	commentCount int
}

func NewPost(postID, authorID, content string, timestamp, likeCount, commentCount int) *Post {
	return &Post{postID: postID, authorID: authorID, content: content, timestamp: timestamp, likeCount: likeCount, commentCount: commentCount}
}

func (p *Post) PostID() string    { return p.postID }
func (p *Post) AuthorID() string  { return p.authorID }
func (p *Post) Content() string   { return p.content }
func (p *Post) Timestamp() int    { return p.timestamp }
func (p *Post) LikeCount() int    { return p.likeCount }
func (p *Post) CommentCount() int { return p.commentCount }

type PostScoringStrategy interface {
	Score(post *Post, currentTime int) float64
}

type EngagementDecayScoringStrategy struct{}

func (s *EngagementDecayScoringStrategy) Score(post *Post, currentTime int) float64 {
	engagement := float64(post.LikeCount()) + 2.0*float64(post.CommentCount())
	hoursAgo := maxInt(0, currentTime-post.Timestamp())
	return engagement / (1.0 + float64(hoursAgo))
}

func maxInt(a, b int) int {
	if a > b {
		return a
	}
	return b
}

type SocialObserver interface {
	OnUserFollowed(followerID, followeeID string)
	OnFollowRejected(followerID, followeeID, reason string)
	OnUserUnfollowed(followerID, followeeID string)
	OnUserBlocked(blockerID, blockedID string)
}

type ConsoleSocialObserver struct{}

func (o *ConsoleSocialObserver) OnUserFollowed(followerID, followeeID string) {
	fmt.Println(followerID + " followed " + followeeID)
}

func (o *ConsoleSocialObserver) OnFollowRejected(followerID, followeeID, reason string) {
	fmt.Println("Follow rejected: " + followerID + " to " + followeeID + ": " + reason)
}

func (o *ConsoleSocialObserver) OnUserUnfollowed(followerID, followeeID string) {
	fmt.Println(followerID + " unfollowed " + followeeID)
}

func (o *ConsoleSocialObserver) OnUserBlocked(blockerID, blockedID string) {
	fmt.Println(blockerID + " blocked " + blockedID)
}

type FollowNotAllowedException struct {
	msg string
}

func (e *FollowNotAllowedException) Error() string { return e.msg }

type AlreadyFollowingException struct {
	msg string
}

func (e *AlreadyFollowingException) Error() string { return e.msg }

type InvalidUserException struct {
	msg string
}

func (e *InvalidUserException) Error() string { return e.msg }

type SocialNetworkService struct {
	mu              sync.Mutex
	users           map[string]*User
	posts           map[string][]*Post
	scoringStrategy PostScoringStrategy
	observers       []SocialObserver
}

func NewSocialNetworkService(scoringStrategy PostScoringStrategy) *SocialNetworkService {
	return &SocialNetworkService{
		users:           make(map[string]*User),
		posts:           make(map[string][]*Post),
		scoringStrategy: scoringStrategy,
	}
}

func (s *SocialNetworkService) AddUser(user *User) {
	s.users[user.UserID()] = user
	s.posts[user.UserID()] = []*Post{}
}

func (s *SocialNetworkService) AddObserver(observer SocialObserver) {
	s.observers = append(s.observers, observer)
}

func (s *SocialNetworkService) AddPost(post *Post) {
	s.posts[post.AuthorID()] = append(s.posts[post.AuthorID()], post)
}

func (s *SocialNetworkService) Follow(followerID, followeeID string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	followee := s.users[followeeID]
	if followee.BlockedUsers()[followerID] {
		for _, obs := range s.observers {
			obs.OnFollowRejected(followerID, followeeID, "Blocked by target user")
		}
		return &FollowNotAllowedException{msg: followeeID + " has blocked " + followerID}
	}
	follower := s.users[followerID]
	if follower.Following()[followeeID] {
		for _, obs := range s.observers {
			obs.OnFollowRejected(followerID, followeeID, "Already following")
		}
		return &AlreadyFollowingException{msg: followerID + " already follows " + followeeID}
	}
	follower.Following()[followeeID] = true
	for _, obs := range s.observers {
		obs.OnUserFollowed(followerID, followeeID)
	}
	return nil
}

func (s *SocialNetworkService) Unfollow(followerID, followeeID string) {
	s.mu.Lock()
	defer s.mu.Unlock()
	delete(s.users[followerID].Following(), followeeID)
	for _, obs := range s.observers {
		obs.OnUserUnfollowed(followerID, followeeID)
	}
}

func (s *SocialNetworkService) BlockUser(blockerID, blockedID string) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.users[blockerID].BlockedUsers()[blockedID] = true
	delete(s.users[blockedID].Following(), blockerID)
	delete(s.users[blockerID].Following(), blockedID)
	for _, obs := range s.observers {
		obs.OnUserBlocked(blockerID, blockedID)
	}
}

func (s *SocialNetworkService) GenerateFeed(userID string, currentTime int) []*Post {
	followedIDs := make([]string, 0)
	for followedID := range s.users[userID].Following() {
		followedIDs = append(followedIDs, followedID)
	}
	sort.Strings(followedIDs)
	candidates := make([]*Post, 0)
	for _, followedID := range followedIDs {
		candidates = append(candidates, s.posts[followedID]...)
	}
	sort.SliceStable(candidates, func(i, j int) bool {
		return s.scoringStrategy.Score(candidates[i], currentTime) > s.scoringStrategy.Score(candidates[j], currentTime)
	})
	return candidates
}

func main() {
	service := NewSocialNetworkService(&EngagementDecayScoringStrategy{})
	service.AddObserver(&ConsoleSocialObserver{})
	service.AddUser(NewUser("Alice", "Alice"))
	service.AddUser(NewUser("Bob", "Bob"))
	service.AddUser(NewUser("Carol", "Carol"))

	service.Follow("Alice", "Bob")
	service.Follow("Alice", "Carol")
	if err := service.Follow("Alice", "Bob"); err != nil {
		if e, ok := err.(*AlreadyFollowingException); ok {
			fmt.Println("Caught: " + e.Error())
		}
	}

	service.Follow("Bob", "Alice")
	service.BlockUser("Alice", "Bob")
	if err := service.Follow("Bob", "Alice"); err != nil {
		if e, ok := err.(*FollowNotAllowedException); ok {
			fmt.Println("Caught: " + e.Error())
		}
	}

	service.AddPost(NewPost("POST-1", "Carol", "Morning run", 8, 3, 1))
	service.AddPost(NewPost("POST-2", "Carol", "Old thread", 0, 20, 5))
	for _, post := range service.GenerateFeed("Alice", 10) {
		fmt.Println("Feed item: " + post.Content())
	}

	service.Unfollow("Alice", "Carol")
	fmt.Printf("Feed size after unfollow: %d\n", len(service.GenerateFeed("Alice", 10)))
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating a successful follow, a block that severs an existing follow, and an engagement-weighted feed where an older, high-engagement post outranks a newer, low-engagement one:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        SocialNetworkService service = new SocialNetworkService(new EngagementDecayScoringStrategy());
        service.addObserver(new ConsoleSocialObserver());
        PostFactory factory = new PostFactory();

        service.addUser(new User("Alice", "Alice"));
        service.addUser(new User("Bob", "Bob"));
        service.addUser(new User("Carol", "Carol"));

        service.follow("Alice", "Bob");
        service.follow("Alice", "Carol");

        service.blockUser("Carol", "Alice");

        try {
            service.follow("Alice", "Carol");
        } catch (FollowNotAllowedException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        service.addPost(factory.createPost("Bob", "Post1", 0, 10, 2));
        service.addPost(factory.createPost("Bob", "Post2", 5, 1, 0));

        List<Post> feed = service.generateFeed("Alice", 10);
        for (Post post : feed) {
            System.out.println("Feed item: " + post.getContent());
        }
    }
}

class User {
    private final String userId;
    private final String name;
    private final Set<String> following = new HashSet<>();
    private final Set<String> blockedUsers = new HashSet<>();

    public User(String userId, String name) {
        this.userId = userId;
        this.name = name;
    }

    public String getUserId() { return userId; }
    public String getName() { return name; }
    public Set<String> getFollowing() { return following; }
    public Set<String> getBlockedUsers() { return blockedUsers; }
}

class Post {
    private final String postId;
    private final String authorId;
    private final String content;
    private final int timestamp;
    private int likeCount;
    private int commentCount;

    public Post(String postId, String authorId, String content, int timestamp, int likeCount, int commentCount) {
        this.postId = postId;
        this.authorId = authorId;
        this.content = content;
        this.timestamp = timestamp;
        this.likeCount = likeCount;
        this.commentCount = commentCount;
    }

    public String getPostId() { return postId; }
    public String getAuthorId() { return authorId; }
    public String getContent() { return content; }
    public int getTimestamp() { return timestamp; }
    public int getLikeCount() { return likeCount; }
    public int getCommentCount() { return commentCount; }
}

class PostFactory {
    private int counter = 0;

    public Post createPost(String authorId, String content, int timestamp, int likeCount, int commentCount) {
        counter++;
        return new Post("POST-" + counter, authorId, content, timestamp, likeCount, commentCount);
    }
}

interface PostScoringStrategy {
    double score(Post post, int currentTime);
}

class EngagementDecayScoringStrategy implements PostScoringStrategy {
    @Override
    public double score(Post post, int currentTime) {
        double engagement = post.getLikeCount() + 2.0 * post.getCommentCount();
        int hoursAgo = Math.max(0, currentTime-post.getTimestamp());
        return engagement / (1.0 + hoursAgo);
    }
}

interface SocialObserver {
    void onUserFollowed(String followerId, String followeeId);
    void onFollowRejected(String followerId, String followeeId, String reason);
    void onUserUnfollowed(String followerId, String followeeId);
    void onUserBlocked(String blockerId, String blockedId);
}

class ConsoleSocialObserver implements SocialObserver {
    @Override
    public void onUserFollowed(String followerId, String followeeId) {
        System.out.println(followerId + " followed " + followeeId);
    }

    @Override
    public void onFollowRejected(String followerId, String followeeId, String reason) {
        System.out.println("Follow rejected: " + followerId + " to " + followeeId + ": " + reason);
    }

    @Override
    public void onUserUnfollowed(String followerId, String followeeId) {
        System.out.println(followerId + " unfollowed " + followeeId);
    }

    @Override
    public void onUserBlocked(String blockerId, String blockedId) {
        System.out.println(blockerId + " blocked " + blockedId);
    }
}

class FollowNotAllowedException extends RuntimeException {
    public FollowNotAllowedException(String msg) { super(msg); }
}
class AlreadyFollowingException extends RuntimeException {
    public AlreadyFollowingException(String msg) { super(msg); }
}
class InvalidUserException extends RuntimeException {
    public InvalidUserException(String msg) { super(msg); }
}

class SocialNetworkService {
    private final Map<String, User> users = new HashMap<>();
    private final Map<String, List<Post>> posts = new HashMap<>();
    private final PostScoringStrategy scoringStrategy;
    private final List<SocialObserver> observers = new ArrayList<>();

    public SocialNetworkService(PostScoringStrategy scoringStrategy) {
        this.scoringStrategy = scoringStrategy;
    }

    public void addUser(User user) { users.put(user.getUserId(), user); posts.put(user.getUserId(), new ArrayList<>()); }
    public void addObserver(SocialObserver observer) { observers.add(observer); }
    public void addPost(Post post) { posts.get(post.getAuthorId()).add(post); }

    public synchronized void follow(String followerId, String followeeId) {
        User followee = users.get(followeeId);
        if (followee.getBlockedUsers().contains(followerId)) {
            for (SocialObserver obs : observers) obs.onFollowRejected(followerId, followeeId, "Blocked by target user");
            throw new FollowNotAllowedException(followeeId + " has blocked " + followerId);
        }
        User follower = users.get(followerId);
        if (follower.getFollowing().contains(followeeId)) {
            for (SocialObserver obs : observers) obs.onFollowRejected(followerId, followeeId, "Already following");
            throw new AlreadyFollowingException(followerId + " already follows " + followeeId);
        }
        follower.getFollowing().add(followeeId);
        for (SocialObserver obs : observers) obs.onUserFollowed(followerId, followeeId);
    }

    public synchronized void unfollow(String followerId, String followeeId) {
        users.get(followerId).getFollowing().remove(followeeId);
        for (SocialObserver obs : observers) obs.onUserUnfollowed(followerId, followeeId);
    }

    public synchronized void blockUser(String blockerId, String blockedId) {
        users.get(blockerId).getBlockedUsers().add(blockedId);
        users.get(blockedId).getFollowing().remove(blockerId);
        users.get(blockerId).getFollowing().remove(blockedId);
        for (SocialObserver obs : observers) obs.onUserBlocked(blockerId, blockedId);
    }

    public List<Post> generateFeed(String userId, int currentTime) {
        List<Post> candidates = new ArrayList<>();
        for (String followedId : users.get(userId).getFollowing()) {
            candidates.addAll(posts.get(followedId));
        }
        candidates.sort((a, b) -> Double.compare(
                scoringStrategy.score(b, currentTime), scoringStrategy.score(a, currentTime)));
        return candidates;
    }
}

```

**python**

```python
class User:
    def __init__(self, user_id, name):
        self.user_id = user_id
        self.name = name
        self.following = set()
        self.blocked_users = set()

class Post:
    def __init__(self, post_id, author_id, content, timestamp, like_count, comment_count):
        self.post_id = post_id
        self.author_id = author_id
        self.content = content
        self.timestamp = timestamp
        self.like_count = like_count
        self.comment_count = comment_count

class PostFactory:
    def __init__(self):
        self.counter = 0

    def create_post(self, author_id, content, timestamp, like_count, comment_count):
        self.counter += 1
        return Post(f"POST-{self.counter}", author_id, content, timestamp, like_count, comment_count)

class PostScoringStrategy:
    def score(self, post, current_time):
        raise NotImplementedError

class EngagementDecayScoringStrategy(PostScoringStrategy):
    def score(self, post, current_time):
        engagement = post.like_count + 2.0 * post.comment_count
        hours_ago = max(0, current_time-post.timestamp)
        return engagement / (1.0 + hours_ago)

class SocialObserver:
    def on_user_followed(self, follower_id, followee_id): raise NotImplementedError
    def on_follow_rejected(self, follower_id, followee_id, reason): raise NotImplementedError
    def on_user_unfollowed(self, follower_id, followee_id): raise NotImplementedError
    def on_user_blocked(self, blocker_id, blocked_id): raise NotImplementedError

class ConsoleSocialObserver(SocialObserver):
    def on_user_followed(self, follower_id, followee_id):
        print(f"{follower_id} followed {followee_id}")

    def on_follow_rejected(self, follower_id, followee_id, reason):
        print(f"Follow rejected: {follower_id} to {followee_id}: {reason}")

    def on_user_unfollowed(self, follower_id, followee_id):
        print(f"{follower_id} unfollowed {followee_id}")

    def on_user_blocked(self, blocker_id, blocked_id):
        print(f"{blocker_id} blocked {blocked_id}")

class FollowNotAllowedException(Exception): pass
class AlreadyFollowingException(Exception): pass
class InvalidUserException(Exception): pass

class SocialNetworkService:
    def __init__(self, scoring_strategy):
        self.users = {}
        self.posts = {}
        self.scoring_strategy = scoring_strategy
        self.observers = []

    def add_user(self, user):
        self.users[user.user_id] = user
        self.posts[user.user_id] = []

    def add_observer(self, observer):
        self.observers.append(observer)

    def add_post(self, post):
        self.posts[post.author_id].append(post)

    def follow(self, follower_id, followee_id):
        followee = self.users[followee_id]
        if follower_id in followee.blocked_users:
            for obs in self.observers:
                obs.on_follow_rejected(follower_id, followee_id, "Blocked by target user")
            raise FollowNotAllowedException(f"{followee_id} has blocked {follower_id}")
        follower = self.users[follower_id]
        if followee_id in follower.following:
            for obs in self.observers:
                obs.on_follow_rejected(follower_id, followee_id, "Already following")
            raise AlreadyFollowingException(f"{follower_id} already follows {followee_id}")
        follower.following.add(followee_id)
        for obs in self.observers:
            obs.on_user_followed(follower_id, followee_id)

    def unfollow(self, follower_id, followee_id):
        self.users[follower_id].following.discard(followee_id)
        for obs in self.observers:
            obs.on_user_unfollowed(follower_id, followee_id)

    def block_user(self, blocker_id, blocked_id):
        self.users[blocker_id].blocked_users.add(blocked_id)
        self.users[blocked_id].following.discard(blocker_id)
        self.users[blocker_id].following.discard(blocked_id)
        for obs in self.observers:
            obs.on_user_blocked(blocker_id, blocked_id)

    def generate_feed(self, user_id, current_time):
        candidates = []
        for followed_id in self.users[user_id].following:
            candidates.extend(self.posts[followed_id])
        candidates.sort(key=lambda post: self.scoring_strategy.score(post, current_time), reverse=True)
        return candidates

def main():
    service = SocialNetworkService(EngagementDecayScoringStrategy())
    service.add_observer(ConsoleSocialObserver())
    factory = PostFactory()

    service.add_user(User("Alice", "Alice"))
    service.add_user(User("Bob", "Bob"))
    service.add_user(User("Carol", "Carol"))

    service.follow("Alice", "Bob")
    service.follow("Alice", "Carol")

    service.block_user("Carol", "Alice")

    try:
        service.follow("Alice", "Carol")
    except FollowNotAllowedException as e:
        print(f"Caught expected: {e}")

    service.add_post(factory.create_post("Bob", "Post1", 0, 10, 2))
    service.add_post(factory.create_post("Bob", "Post2", 5, 1, 0))

    feed = service.generate_feed("Alice", 10)
    for post in feed:
        print(f"Feed item: {post.content}")

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <set>
#include <memory>
#include <algorithm>
#include <stdexcept>
using namespace std;

class User {
public:
    string userId;
    string name;
    set<string> following;
    set<string> blockedUsers;

    User() {}
    User(string id, string n) : userId(id), name(n) {}
};

class Post {
public:
    string postId;
    string authorId;
    string content;
    int timestamp;
    int likeCount;
    int commentCount;

    Post() {}
    Post(string id, string author, string c, int ts, int likes, int comments)
        : postId(id), authorId(author), content(c), timestamp(ts), likeCount(likes), commentCount(comments) {}
};

class PostFactory {
    int counter = 0;

public:
    Post createPost(string authorId, string content, int timestamp, int likeCount, int commentCount) {
        counter++;
        return Post("POST-" + to_string(counter), authorId, content, timestamp, likeCount, commentCount);
    }
};

class PostScoringStrategy {
public:
    virtual double score(const Post& post, int currentTime) = 0;
    virtual ~PostScoringStrategy() {}
};

class EngagementDecayScoringStrategy : public PostScoringStrategy {
public:
    double score(const Post& post, int currentTime) override {
        double engagement = post.likeCount + 2.0 * post.commentCount;
        int hoursAgo = max(0, currentTime-post.timestamp);
        return engagement / (1.0 + hoursAgo);
    }
};

class SocialObserver {
public:
    virtual void onUserFollowed(const string& followerId, const string& followeeId) = 0;
    virtual void onFollowRejected(const string& followerId, const string& followeeId, const string& reason) = 0;
    virtual void onUserUnfollowed(const string& followerId, const string& followeeId) = 0;
    virtual void onUserBlocked(const string& blockerId, const string& blockedId) = 0;
    virtual ~SocialObserver() {}
};

class ConsoleSocialObserver : public SocialObserver {
public:
    void onUserFollowed(const string& followerId, const string& followeeId) override {
        cout << followerId << " followed " << followeeId << endl;
    }
    void onFollowRejected(const string& followerId, const string& followeeId, const string& reason) override {
        cout << "Follow rejected: " << followerId << " to " << followeeId << ": " << reason << endl;
    }
    void onUserUnfollowed(const string& followerId, const string& followeeId) override {
        cout << followerId << " unfollowed " << followeeId << endl;
    }
    void onUserBlocked(const string& blockerId, const string& blockedId) override {
        cout << blockerId << " blocked " << blockedId << endl;
    }
};

class FollowNotAllowedException : public runtime_error {
public: FollowNotAllowedException(const string& msg) : runtime_error(msg) {}
};
class AlreadyFollowingException : public runtime_error {
public: AlreadyFollowingException(const string& msg) : runtime_error(msg) {}
};
class InvalidUserException : public runtime_error {
public: InvalidUserException(const string& msg) : runtime_error(msg) {}
};

class SocialNetworkService {
    map<string, User> users;
    map<string, vector<Post>> posts;
    shared_ptr<PostScoringStrategy> scoringStrategy;
    vector<shared_ptr<SocialObserver>> observers;

public:
    SocialNetworkService(shared_ptr<PostScoringStrategy> strategy) : scoringStrategy(strategy) {}

    void addUser(User user) { users.insert({user.userId, user}); posts[user.userId] = {}; }
    void addObserver(shared_ptr<SocialObserver> observer) { observers.push_back(observer); }
    void addPost(Post post) { posts[post.authorId].push_back(post); }

    void follow(string followerId, string followeeId) {
        User& followee = users.at(followeeId);
        if (followee.blockedUsers.count(followerId)) {
            for (auto& obs : observers) obs->onFollowRejected(followerId, followeeId, "Blocked by target user");
            throw FollowNotAllowedException(followeeId + " has blocked " + followerId);
        }
        User& follower = users.at(followerId);
        if (follower.following.count(followeeId)) {
            for (auto& obs : observers) obs->onFollowRejected(followerId, followeeId, "Already following");
            throw AlreadyFollowingException(followerId + " already follows " + followeeId);
        }
        follower.following.insert(followeeId);
        for (auto& obs : observers) obs->onUserFollowed(followerId, followeeId);
    }

    void unfollow(string followerId, string followeeId) {
        users.at(followerId).following.erase(followeeId);
        for (auto& obs : observers) obs->onUserUnfollowed(followerId, followeeId);
    }

    void blockUser(string blockerId, string blockedId) {
        users.at(blockerId).blockedUsers.insert(blockedId);
        users.at(blockedId).following.erase(blockerId);
        users.at(blockerId).following.erase(blockedId);
        for (auto& obs : observers) obs->onUserBlocked(blockerId, blockedId);
    }

    vector<Post> generateFeed(string userId, int currentTime) {
        vector<Post> candidates;
        for (auto& followedId : users.at(userId).following) {
            for (auto& post : posts[followedId]) candidates.push_back(post);
        }
        std::sort(candidates.begin(), candidates.end(), [&](const Post& a, const Post& b) {
            return scoringStrategy->score(a, currentTime) > scoringStrategy->score(b, currentTime);
        });
        return candidates;
    }
};

int main() {
    auto service = SocialNetworkService(make_shared<EngagementDecayScoringStrategy>());
    service.addObserver(make_shared<ConsoleSocialObserver>());
    PostFactory factory;

    service.addUser(User("Alice", "Alice"));
    service.addUser(User("Bob", "Bob"));
    service.addUser(User("Carol", "Carol"));

    service.follow("Alice", "Bob");
    service.follow("Alice", "Carol");

    service.blockUser("Carol", "Alice");

    try {
        service.follow("Alice", "Carol");
    } catch (FollowNotAllowedException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    service.addPost(factory.createPost("Bob", "Post1", 0, 10, 2));
    service.addPost(factory.createPost("Bob", "Post2", 5, 1, 0));

    vector<Post> feed = service.generateFeed("Alice", 10);
    for (auto& post : feed) {
        cout << "Feed item: " << post.content << endl;
    }

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static void Main(string[] args)
    {
        SocialNetworkService service = new SocialNetworkService(new EngagementDecayScoringStrategy());
        service.AddObserver(new ConsoleSocialObserver());
        PostFactory factory = new PostFactory();

        service.AddUser(new User("Alice", "Alice"));
        service.AddUser(new User("Bob", "Bob"));
        service.AddUser(new User("Carol", "Carol"));

        service.Follow("Alice", "Bob");
        service.Follow("Alice", "Carol");

        service.BlockUser("Carol", "Alice");

        try
        {
            service.Follow("Alice", "Carol");
        }
        catch (FollowNotAllowedException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        service.AddPost(factory.CreatePost("Bob", "Post1", 0, 10, 2));
        service.AddPost(factory.CreatePost("Bob", "Post2", 5, 1, 0));

        List<Post> feed = service.GenerateFeed("Alice", 10);
        foreach (Post post in feed)
        {
            Console.WriteLine("Feed item: " + post.Content);
        }
    }
}

class User
{
    private readonly string userId;
    private readonly string name;
    private readonly HashSet<string> following = new HashSet<string>();
    private readonly HashSet<string> blockedUsers = new HashSet<string>();

    public User(string userId, string name)
    {
        this.userId = userId;
        this.name = name;
    }

    public string UserId { get { return userId; } }
    public string Name { get { return name; } }
    public HashSet<string> Following { get { return following; } }
    public HashSet<string> BlockedUsers { get { return blockedUsers; } }
}

class Post
{
    private readonly string postId;
    private readonly string authorId;
    private readonly string content;
    private readonly int timestamp;
    private int likeCount;
    private int commentCount;

    public Post(string postId, string authorId, string content, int timestamp, int likeCount, int commentCount)
    {
        this.postId = postId;
        this.authorId = authorId;
        this.content = content;
        this.timestamp = timestamp;
        this.likeCount = likeCount;
        this.commentCount = commentCount;
    }

    public string PostId { get { return postId; } }
    public string AuthorId { get { return authorId; } }
    public string Content { get { return content; } }
    public int Timestamp { get { return timestamp; } }
    public int LikeCount { get { return likeCount; } }
    public int CommentCount { get { return commentCount; } }
}

class PostFactory
{
    private int counter = 0;

    public Post CreatePost(string authorId, string content, int timestamp, int likeCount, int commentCount)
    {
        counter++;
        return new Post("POST-" + counter, authorId, content, timestamp, likeCount, commentCount);
    }
}

interface PostScoringStrategy
{
    double Score(Post post, int currentTime);
}

class EngagementDecayScoringStrategy : PostScoringStrategy
{
    public double Score(Post post, int currentTime)
    {
        double engagement = post.LikeCount + 2.0 * post.CommentCount;
        int hoursAgo = Math.Max(0, currentTime - post.Timestamp);
        return engagement / (1.0 + hoursAgo);
    }
}

interface SocialObserver
{
    void OnUserFollowed(string followerId, string followeeId);
    void OnFollowRejected(string followerId, string followeeId, string reason);
    void OnUserUnfollowed(string followerId, string followeeId);
    void OnUserBlocked(string blockerId, string blockedId);
}

class ConsoleSocialObserver : SocialObserver
{
    public void OnUserFollowed(string followerId, string followeeId)
    {
        Console.WriteLine(followerId + " followed " + followeeId);
    }

    public void OnFollowRejected(string followerId, string followeeId, string reason)
    {
        Console.WriteLine("Follow rejected: " + followerId + " to " + followeeId + ": " + reason);
    }

    public void OnUserUnfollowed(string followerId, string followeeId)
    {
        Console.WriteLine(followerId + " unfollowed " + followeeId);
    }

    public void OnUserBlocked(string blockerId, string blockedId)
    {
        Console.WriteLine(blockerId + " blocked " + blockedId);
    }
}

class FollowNotAllowedException : Exception
{
    public FollowNotAllowedException(string msg) : base(msg) { }
}

class AlreadyFollowingException : Exception
{
    public AlreadyFollowingException(string msg) : base(msg) { }
}

class InvalidUserException : Exception
{
    public InvalidUserException(string msg) : base(msg) { }
}

class SocialNetworkService
{
    private readonly Dictionary<string, User> users = new Dictionary<string, User>();
    private readonly Dictionary<string, List<Post>> posts = new Dictionary<string, List<Post>>();
    private readonly PostScoringStrategy scoringStrategy;
    private readonly List<SocialObserver> observers = new List<SocialObserver>();
    private readonly object sync = new object();

    public SocialNetworkService(PostScoringStrategy scoringStrategy)
    {
        this.scoringStrategy = scoringStrategy;
    }

    public void AddUser(User user) { users[user.UserId] = user; posts[user.UserId] = new List<Post>(); }
    public void AddObserver(SocialObserver observer) { observers.Add(observer); }
    public void AddPost(Post post) { posts[post.AuthorId].Add(post); }

    public void Follow(string followerId, string followeeId)
    {
        lock (sync)
        {
            User followee = users[followeeId];
            if (followee.BlockedUsers.Contains(followerId))
            {
                foreach (SocialObserver obs in observers) obs.OnFollowRejected(followerId, followeeId, "Blocked by target user");
                throw new FollowNotAllowedException(followeeId + " has blocked " + followerId);
            }
            User follower = users[followerId];
            if (follower.Following.Contains(followeeId))
            {
                foreach (SocialObserver obs in observers) obs.OnFollowRejected(followerId, followeeId, "Already following");
                throw new AlreadyFollowingException(followerId + " already follows " + followeeId);
            }
            follower.Following.Add(followeeId);
            foreach (SocialObserver obs in observers) obs.OnUserFollowed(followerId, followeeId);
        }
    }

    public void Unfollow(string followerId, string followeeId)
    {
        lock (sync)
        {
            users[followerId].Following.Remove(followeeId);
            foreach (SocialObserver obs in observers) obs.OnUserUnfollowed(followerId, followeeId);
        }
    }

    public void BlockUser(string blockerId, string blockedId)
    {
        lock (sync)
        {
            users[blockerId].BlockedUsers.Add(blockedId);
            users[blockedId].Following.Remove(blockerId);
            users[blockerId].Following.Remove(blockedId);
            foreach (SocialObserver obs in observers) obs.OnUserBlocked(blockerId, blockedId);
        }
    }

    public List<Post> GenerateFeed(string userId, int currentTime)
    {
        List<Post> candidates = new List<Post>();
        foreach (string followedId in users[userId].Following)
        {
            candidates.AddRange(posts[followedId]);
        }
        candidates.Sort((a, b) => scoringStrategy.Score(b, currentTime).CompareTo(scoringStrategy.Score(a, currentTime)));
        return candidates;
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"sync"
)

type User struct {
	userID       string
	name         string
	following    map[string]bool
	blockedUsers map[string]bool
}

func NewUser(userID, name string) *User {
	return &User{userID: userID, name: name, following: make(map[string]bool), blockedUsers: make(map[string]bool)}
}

func (u *User) UserID() string                { return u.userID }
func (u *User) Name() string                  { return u.name }
func (u *User) Following() map[string]bool    { return u.following }
func (u *User) BlockedUsers() map[string]bool { return u.blockedUsers }

type Post struct {
	postID       string
	authorID     string
	content      string
	timestamp    int
	likeCount    int
	commentCount int
}

func NewPost(postID, authorID, content string, timestamp, likeCount, commentCount int) *Post {
	return &Post{postID: postID, authorID: authorID, content: content, timestamp: timestamp, likeCount: likeCount, commentCount: commentCount}
}

func (p *Post) PostID() string    { return p.postID }
func (p *Post) AuthorID() string  { return p.authorID }
func (p *Post) Content() string   { return p.content }
func (p *Post) Timestamp() int    { return p.timestamp }
func (p *Post) LikeCount() int    { return p.likeCount }
func (p *Post) CommentCount() int { return p.commentCount }

type PostFactory struct {
	counter int
}

func (f *PostFactory) CreatePost(authorID, content string, timestamp, likeCount, commentCount int) *Post {
	f.counter++
	return NewPost(fmt.Sprintf("POST-%d", f.counter), authorID, content, timestamp, likeCount, commentCount)
}

type PostScoringStrategy interface {
	Score(post *Post, currentTime int) float64
}

type EngagementDecayScoringStrategy struct{}

func (s *EngagementDecayScoringStrategy) Score(post *Post, currentTime int) float64 {
	engagement := float64(post.LikeCount()) + 2.0*float64(post.CommentCount())
	hoursAgo := maxInt(0, currentTime-post.Timestamp())
	return engagement / (1.0 + float64(hoursAgo))
}

func maxInt(a, b int) int {
	if a > b {
		return a
	}
	return b
}

type SocialObserver interface {
	OnUserFollowed(followerID, followeeID string)
	OnFollowRejected(followerID, followeeID, reason string)
	OnUserUnfollowed(followerID, followeeID string)
	OnUserBlocked(blockerID, blockedID string)
}

type ConsoleSocialObserver struct{}

func (o *ConsoleSocialObserver) OnUserFollowed(followerID, followeeID string) {
	fmt.Println(followerID + " followed " + followeeID)
}

func (o *ConsoleSocialObserver) OnFollowRejected(followerID, followeeID, reason string) {
	fmt.Println("Follow rejected: " + followerID + " to " + followeeID + ": " + reason)
}

func (o *ConsoleSocialObserver) OnUserUnfollowed(followerID, followeeID string) {
	fmt.Println(followerID + " unfollowed " + followeeID)
}

func (o *ConsoleSocialObserver) OnUserBlocked(blockerID, blockedID string) {
	fmt.Println(blockerID + " blocked " + blockedID)
}

type FollowNotAllowedException struct {
	msg string
}

func (e *FollowNotAllowedException) Error() string { return e.msg }

type AlreadyFollowingException struct {
	msg string
}

func (e *AlreadyFollowingException) Error() string { return e.msg }

type InvalidUserException struct {
	msg string
}

func (e *InvalidUserException) Error() string { return e.msg }

type SocialNetworkService struct {
	mu              sync.Mutex
	users           map[string]*User
	posts           map[string][]*Post
	scoringStrategy PostScoringStrategy
	observers       []SocialObserver
}

func NewSocialNetworkService(scoringStrategy PostScoringStrategy) *SocialNetworkService {
	return &SocialNetworkService{
		users:           make(map[string]*User),
		posts:           make(map[string][]*Post),
		scoringStrategy: scoringStrategy,
	}
}

func (s *SocialNetworkService) AddUser(user *User) {
	s.users[user.UserID()] = user
	s.posts[user.UserID()] = []*Post{}
}

func (s *SocialNetworkService) AddObserver(observer SocialObserver) {
	s.observers = append(s.observers, observer)
}

func (s *SocialNetworkService) AddPost(post *Post) {
	s.posts[post.AuthorID()] = append(s.posts[post.AuthorID()], post)
}

func (s *SocialNetworkService) Follow(followerID, followeeID string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	followee := s.users[followeeID]
	if followee.BlockedUsers()[followerID] {
		for _, obs := range s.observers {
			obs.OnFollowRejected(followerID, followeeID, "Blocked by target user")
		}
		return &FollowNotAllowedException{msg: followeeID + " has blocked " + followerID}
	}
	follower := s.users[followerID]
	if follower.Following()[followeeID] {
		for _, obs := range s.observers {
			obs.OnFollowRejected(followerID, followeeID, "Already following")
		}
		return &AlreadyFollowingException{msg: followerID + " already follows " + followeeID}
	}
	follower.Following()[followeeID] = true
	for _, obs := range s.observers {
		obs.OnUserFollowed(followerID, followeeID)
	}
	return nil
}

func (s *SocialNetworkService) Unfollow(followerID, followeeID string) {
	s.mu.Lock()
	defer s.mu.Unlock()
	delete(s.users[followerID].Following(), followeeID)
	for _, obs := range s.observers {
		obs.OnUserUnfollowed(followerID, followeeID)
	}
}

func (s *SocialNetworkService) BlockUser(blockerID, blockedID string) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.users[blockerID].BlockedUsers()[blockedID] = true
	delete(s.users[blockedID].Following(), blockerID)
	delete(s.users[blockerID].Following(), blockedID)
	for _, obs := range s.observers {
		obs.OnUserBlocked(blockerID, blockedID)
	}
}

func (s *SocialNetworkService) GenerateFeed(userID string, currentTime int) []*Post {
	followedIDs := make([]string, 0)
	for followedID := range s.users[userID].Following() {
		followedIDs = append(followedIDs, followedID)
	}
	sort.Strings(followedIDs)
	candidates := make([]*Post, 0)
	for _, followedID := range followedIDs {
		candidates = append(candidates, s.posts[followedID]...)
	}
	sort.SliceStable(candidates, func(i, j int) bool {
		return s.scoringStrategy.Score(candidates[i], currentTime) > s.scoringStrategy.Score(candidates[j], currentTime)
	})
	return candidates
}

func main() {
	service := NewSocialNetworkService(&EngagementDecayScoringStrategy{})
	service.AddObserver(&ConsoleSocialObserver{})
	factory := &PostFactory{}

	service.AddUser(NewUser("Alice", "Alice"))
	service.AddUser(NewUser("Bob", "Bob"))
	service.AddUser(NewUser("Carol", "Carol"))

	service.Follow("Alice", "Bob")
	service.Follow("Alice", "Carol")

	service.BlockUser("Carol", "Alice")

	if err := service.Follow("Alice", "Carol"); err != nil {
		if e, ok := err.(*FollowNotAllowedException); ok {
			fmt.Println("Caught expected: " + e.Error())
		}
	}

	service.AddPost(factory.CreatePost("Bob", "Post1", 0, 10, 2))
	service.AddPost(factory.CreatePost("Bob", "Post2", 5, 1, 0))

	feed := service.GenerateFeed("Alice", 10)
	for _, post := range feed {
		fmt.Println("Feed item: " + post.Content())
	}
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/social/
  User.java
  Post.java
  PostFactory.java
  PostScoringStrategy.java
  EngagementDecayScoringStrategy.java
  SocialObserver.java
  ConsoleSocialObserver.java
  SocialNetworkService.java
  exceptions/
    FollowNotAllowedException.java
    AlreadyFollowingException.java
    InvalidUserException.java
  Main.java
```

**python**

```python
social/
  __init__.py
  user.py
  post.py
  post_factory.py
  scoring_strategy.py
  social_observer.py
  exceptions.py
  social_network_service.py
  main.py
```

**cpp**

```cpp
social/
  include/
    User.h
    Post.h
    PostFactory.h
    PostScoringStrategy.h
    SocialObserver.h
    Exceptions.h
    SocialNetworkService.h
  src/
    PostFactory.cpp
    EngagementDecayScoringStrategy.cpp
    SocialNetworkService.cpp
    main.cpp
```

**csharp**

```csharp
social/
  User.cs
  Post.cs
  PostFactory.cs
  ScoringStrategy.cs
  SocialObserver.cs
  Exceptions.cs
  SocialNetworkService.cs
  Program.cs
```

**go**

```go
social/
  user.go
  post.go
  post_factory.go
  scoring_strategy.go
  social_observer.go
  exceptions.go
  social_network_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String tree = """
            src/main/java/social/
              User.java
              Post.java
              PostFactory.java
              PostScoringStrategy.java
              EngagementDecayScoringStrategy.java
              SocialObserver.java
              ConsoleSocialObserver.java
              SocialNetworkService.java
              exceptions/
                FollowNotAllowedException.java
                AlreadyFollowingException.java
                InvalidUserException.java
              Main.java
            """;
        System.out.print(tree);
    }
}

```

---

## Interview Discussion Points

- Why does blocking remove the follow edge in both directions, even though a block is a one-way action? Because a block is meant to sever the relationship entirely: the blocked user should not see the blocker's content as a follower, and the blocker should not see the blocked user's content either.
- Why weight comments twice as heavily as likes in the scoring formula? Comments represent a higher-effort form of engagement than a single tap, a common signal-weighting choice in real feed ranking systems.
- How would you extend this to a mutual-friends-style feature? Reuse the follow graph with a set intersection between two users' following sets, similar in spirit to LinkedIn's BFS-based degree calculation but simpler since it only needs direct neighbors.

---

## Trade-offs & Alternative Designs

- **Asymmetric follow with no approval vs symmetric connection requiring acceptance:** asymmetric follow matches how broadcast-style platforms actually work and is simpler to implement, at the cost of not guaranteeing every relationship is mutually consented to (addressed instead via blocking).
- **Engagement-decay scoring vs pure recency:** engagement-decay surfaces more relevant content but is harder to reason about and tune than a simple chronological feed, and can create filter-bubble effects if over-weighted toward engagement.
- **Fan-out-on-read (compute feed live) vs fan-out-on-write (precompute on post):** this design computes the feed live for simplicity; a production system with high-follower accounts would need to fan out new posts to follower feed caches at write time to keep read latency low.

---

## Production Considerations & Best Practices

- Persist users, follow edges, block edges, and posts in a database rather than in-memory maps, using the schema in the Database Design section.
- Emit follow/block/post events to a message queue so downstream systems (notifications, feed pre-computation, analytics) can consume them asynchronously instead of via in-process observers.
- Add idempotency keys to follow so retried network requests cannot create duplicate follow attempts.
- For high-follower accounts, precompute and cache feed results incrementally rather than recomputing on every read.
