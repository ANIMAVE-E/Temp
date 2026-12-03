# LinkedIn

*Low Level Design Interview Practice › Social & Content Platforms*

Difficulty: **N/A** · Asked: **High** · Companies: LinkedIn, Microsoft, Meta · Full Access

Source: https://algorithmxlr8.io/lld-problems/linkedin

## Content

## 1. Problem Statement

Design the core of a **professional networking platform like LinkedIn**: users send connection requests, the recipient accepts or rejects, and accepted requests form an **undirected connection graph**. The system must compute the **degree of connection** between any two users (1st-degree for a direct connection, 2nd-degree through one intermediary, and so on, capped at "3rd or beyond"), and generate a **feed** of posts authored only by a user's direct (1st-degree) connections, ranked by recency.- **Actors:** User (sends requests, responds, views a feed), NetworkService (the core orchestrator).
- **Scope:** connection request lifecycle, an undirected social graph, BFS-based degree calculation, and 1st-degree-only feed generation.

The distinguishing mechanic is a breadth-first search over an undirected social graph to compute connection degree, the first BFS-shortest-path mechanic in this problem set (Task Management System used DFS for cycle detection on a directed graph; this is a different graph algorithm on a different graph shape).

---

## 2. Functional Requirements

The system must support the following **core capabilities**:

- **Connection requests:** a user sends a request to another user; duplicate requests between an already-connected or already-pending pair are rejected.
- **Responding:** the recipient accepts or rejects a pending request; accepting adds an undirected connection edge.
- **Degree calculation:** given any two users, compute their connection degree (1st, 2nd, 3rd-or-beyond) via the shortest path in the connection graph.
- **Posting:** a user can author posts with a timestamp.
- **Feed generation:** for a given user, return posts from their 1st-degree connections only, ranked by recency.

---

## 3. Non-Functional Requirements

Beyond correctness, the design should hold up along five **quality pillars**:

![](../images/linkedin/1784909973277-901545490.png)

- **Scalability:** supporting many users, connections, and posts must not require touching existing request logic.
- **Extensibility:** a different feed ranking policy should plug in without rewriting the service.
- **Maintainability:** ranking, notification, and request creation are isolated in their own classes.
- **Performance:** degree calculation via BFS is capped at 3 hops, keeping it bounded regardless of network size.
- **Thread safety:** two conflicting responses to the same request (accept and reject) submitted concurrently must not both apply.

---

## 4. Clarifying Questions

Questions worth asking the interviewer **before designing**:

- Is connection degree needed exactly, or is a capped "3rd or beyond" bucket (as real LinkedIn shows) sufficient?
- Should the feed include posts from 2nd-degree connections as well, or strictly 1st-degree only?
- Can a user cancel their own pending outgoing request before the recipient responds?
- Should blocking or removing an existing connection be supported?
- Is feed ranking purely recency-based, or should engagement (likes, comments) factor in?

---

## 5. Assumptions & Constraints

To keep the design focused, we make these **explicit assumptions**:

- The connection graph is undirected: once accepted, both users see each other as connections symmetrically.
- **Degree calculation is capped at a BFS depth of 3**; any pair not found within that depth is reported as beyond 3rd-degree, matching how real professional networks summarize distant or disconnected users.
- The feed pulls only from 1st-degree connections in this design; 2nd-degree "people you may know"-style suggestions are noted as a future extension, not implemented.
- Cancelling a pending outgoing request is out of scope; only the recipient can resolve a pending request (accept or reject).

---

## 6. Core Entities

The design centers on **four core entities**:

![](../images/linkedin/1784909975054-573648968.png)

- **User:** a member with a set of accepted connection user ids.
- **ConnectionRequest:** a pending, accepted, or rejected request between two users.
- **Connection:** an undirected edge in the social graph, created only when a request is accepted.
- **Post:** content authored by a user with a timestamp, used to build feeds.

---

## 7. Relationships Between Entities

These entities connect through a small set of **well-defined relationships**:

![](../images/linkedin/1784909976668-862601240.png)

- **User to User (connected)** is many-to-many and symmetric.
- **User to Post** is one-to-many.
- **User to ConnectionRequest** is one-to-many in both the sender and recipient roles.

---

## 8. UML Class Diagram

The class diagram below shows the **full static structure**, including the Strategy and Observer interfaces:

![](../images/linkedin/1784909990731-905658738.png)

---

## 9. Design Patterns Used

Three patterns keep feed ranking, notification, and request creation **decoupled from the core service**.

### 9.1 Strategy Pattern (Feed Ranking)

**Why needed:** how a feed is ordered (recency today, perhaps engagement-weighted tomorrow) is a policy decision that changes independently of how connections and posts are stored.

![](../images/linkedin/1784909978260-712250944.png)

**Why it is the best fit:** a new ranking policy is a new strategy implementation, with zero changes to NetworkService. **What it solves:** it isolates a frequently-tuned ranking algorithm from stable orchestration logic.

### 9.2 Observer Pattern (Notifications)

**Why needed:** requests sent, accepted, rejected, and duplicate attempts are all events a real networking platform would want to react to (push notifications, email digests).

![](../images/linkedin/1784909979795-690450293.png)

**Why it is the best fit:** NetworkService does not need to know who is listening. **What it solves:** it decouples the core connection workflow from side effects.

### 9.3 Factory Pattern (Request Creation)

**Why needed:** request id generation should not be scattered across calling code.

![](../images/linkedin/1784909981442-870747190.png)

**Why it is the best fit:** every request is created through one consistent path. **What it solves:** centralizes id-generation rules so they cannot drift or collide.

---

## 10. Class Design

Each class has a single, clear **responsibility**:

- **User:** attributes userId, name, connections; responsibility: represent a member and their direct connection set.
- **ConnectionRequest:** attributes requestId, fromUserId, toUserId, status; responsibility: capture one request end-to-end.
- **ConnectionRequestFactory:** method createRequest(fromUserId, toUserId); responsibility: generate sequential request ids.
- **Post:** attributes postId, authorId, content, timestamp; responsibility: represent one piece of authored content.
- **NetworkService:** the orchestrator; responsibility: manage requests, maintain the connection graph, run BFS degree queries, generate feeds, and notify observers.

---

## 11. Interface Design

Two interfaces keep the design **open for extension**:

![](../images/linkedin/1784909983184-912530366.png)

- **FeedRankingStrategy:** rank(candidatePosts): returns the posts ordered according to the chosen policy.
- **NetworkObserver:** onConnectionRequestSent / onConnectionAccepted / onConnectionRejected / onDuplicateRequestRejected: abstracts away who reacts to lifecycle events.

---

## 12. Sequence Diagrams

Three flows below cover a **request accepted into a connection**, a **duplicate request rejected**, and a **BFS-based degree calculation**.

### 12.1 Connection Request Accepted

![](../images/linkedin/1784909995308-539942043.png)

### 12.2 Duplicate Request Rejected

![](../images/linkedin/1784909997489-148969089.png)

### 12.3 BFS-Based Degree Calculation

![](../images/linkedin/1784909999048-742505559.png)

---

## 13. Important Workflows

The **end-to-end workflows**, alongside their rejection branch, look like this:

![](../images/linkedin/1784909984848-93178287.png)

- **Request path:** send request → no existing pending or accepted request between the pair → PENDING.
- **Duplicate rejection path:** send request → already connected or already pending → rejected.
- **Response path:** respond → accepted → undirected edge added, or → rejected → no edge, request closed.
- **Degree query path:** BFS outward from the first user, hop by hop, up to 3 hops, looking for the second user.

---

## 14. Public APIs / Methods

The service exposes a **small, intention-revealing API**:

- **sendConnectionRequest(fromUserId, toUserId):** creates a PENDING request, or throws if the pair is already connected or already has a pending request.
- **respondToRequest(requestId, accept):** resolves a PENDING request, adding an edge only on acceptance.
- **getConnectionDegree(userIdA, userIdB):** runs a capped BFS and returns the shortest degree, or a "beyond 3rd" sentinel.
- **generateFeed(userId):** collects posts from 1st-degree connections and returns them ranked by the configured strategy.

---

## 15. Exception Handling

Three custom exceptions cover the **realistic failure modes**:

![](../images/linkedin/1784909986648-544858391.png)

- **DuplicateConnectionException:** a pending or accepted request already exists between the two users.
- **InvalidRequestException:** an unknown request id or unknown user id.
- **RequestAlreadyRespondedException:** respondToRequest is called on a request that is not currently PENDING.

---

## 16. Concurrency Considerations

The **critical race** is two conflicting responses to the same request submitted at nearly the same moment.

![](../images/linkedin/1784909988293-307493665.png)

Synchronizing the status-check-and-update step per request ensures a request can be resolved **exactly once**, so it can never end up both accepted and rejected.

---

## 17. Extensibility Discussion

The pattern choices make several **future features** low-friction to add:

- A new feed ranking policy (engagement-weighted, connection-recency-weighted) is a new FeedRankingStrategy implementation.
- A new notification channel (push, email) is a new NetworkObserver implementation.
- Extending the feed to include 2nd-degree connections is a small change to which posts are gathered before ranking, not a structural change.
- "People you may know" suggestions can reuse the same BFS machinery, listing 2nd-degree users not yet directly connected.

---

## 18. SOLID Principles Applied

- **Single Responsibility:** User tracks its own connection set, FeedRankingStrategy decides ordering, NetworkObserver reacts to events, each for one reason to change.
- **Open/Closed:** new ranking or notification behavior extends via new classes, not edits to NetworkService.
- **Liskov Substitution:** any FeedRankingStrategy or NetworkObserver implementation can replace another without breaking the service.
- **Interface Segregation:** NetworkObserver exposes only the four lifecycle callbacks a listener actually needs.
- **Dependency Inversion:** NetworkService depends on the FeedRankingStrategy and NetworkObserver interfaces, not concrete classes.

---

## 19. Edge Cases

- getConnectionDegree of a user with itself is a degenerate case that should short-circuit to 0 rather than running BFS.
- Two users with no path between them within 3 hops both return the same "beyond 3rd" sentinel, whether they are actually disconnected or just far apart.
- generateFeed for a user with zero 1st-degree connections returns an empty list, not an error.
- Responding to an already-resolved request throws RequestAlreadyRespondedException rather than silently no-op-ing.

---

## 20. Complexity Analysis

- **sendConnectionRequest:** O(existing requests between the pair) to check for duplicates, effectively O(1) with a lookup keyed by the unordered pair.
- **getConnectionDegree:** O(V + E) bounded by the 3-hop cap, so effectively bounded by the average branching factor cubed rather than the full graph size.
- **generateFeed:** O(1st-degree connections times their post counts) to gather candidates, plus O(n log n) to sort by the ranking strategy.

---

## 21. Database Design

A relational schema mirrors the in-memory model directly, with **foreign keys enforcing referential integrity**:

![](../images/linkedin/1784910000729-896434842.png)

- UserConnection is a symmetric join table; a query for a user's connections checks both the userIdA and userIdB columns.
- An index on Post(authorId, timestamp) speeds up gathering and ranking a feed.

---

## 22. Improvements & Follow-Up Questions

- Extend the feed to optionally include 2nd-degree connections behind a configurable ranking weight.
- Add "people you may know" suggestions using the same BFS machinery.
- Support cancelling a pending outgoing request.
- In a distributed deployment, the BFS-based degree query would need to run against a graph database or a precomputed shortest-path index rather than an in-memory adjacency map, since a live in-memory graph does not scale to a real professional network's size.

---

## Complete Code Implementation

RequestStatus, User, ConnectionRequest, ConnectionRequestFactory and Post:

**java**

```java
public class Main {
    public static void main(String[] args) {
        User alice = new User("Alice", "Alice");
        User bob = new User("Bob", "Bob");
        ConnectionRequestFactory factory = new ConnectionRequestFactory();
        ConnectionRequest r1 = factory.createRequest(alice.getUserId(), bob.getUserId());
        ConnectionRequest r2 = factory.createRequest(bob.getUserId(), "Carol");
        System.out.println(r1.getRequestId() + " from " + r1.getFromUserId() + " to " + r1.getToUserId() + " is " + r1.getStatus());
        System.out.println(r2.getRequestId() + " from " + r2.getFromUserId() + " to " + r2.getToUserId() + " is " + r2.getStatus());
        r1.setStatus(RequestStatus.ACCEPTED);
        alice.getConnections().add(bob.getUserId());
        bob.getConnections().add(alice.getUserId());
        System.out.println(r1.getRequestId() + " is now " + r1.getStatus());
        System.out.println(alice.getName() + " has " + alice.getConnections().size() + " connection");
        Post post = new Post("P1", bob.getUserId(), "Hello World", 10);
        System.out.println(post.getPostId() + " by " + post.getAuthorId() + ": " + post.getContent() + " at " + post.getTimestamp());
    }
}

// Lifecycle status of a single connection request.
enum RequestStatus {
    PENDING,  // awaiting a response
    ACCEPTED, // recipient accepted, edge added
    REJECTED  // recipient rejected, no edge
}

// A member of the network and their direct connections.
class User {
    private final String userId;                                    // unique id
    private final String name;                                       // display name
    private final java.util.Set<String> connections = new java.util.HashSet<>(); // directly connected user ids

    public User(String userId, String name) {
        this.userId = userId; // store id
        this.name = name;      // store name
    }

    public String getUserId() { return userId; }                      // id getter
    public String getName() { return name; }                           // name getter
    public java.util.Set<String> getConnections() { return connections; } // connections getter
}

// A request from one user to another to become connections.
class ConnectionRequest {
    private final String requestId;   // unique id
    private final String fromUserId;  // sender
    private final String toUserId;    // recipient
    private RequestStatus status;      // current lifecycle state

    public ConnectionRequest(String requestId, String fromUserId, String toUserId) {
        this.requestId = requestId;   // store id
        this.fromUserId = fromUserId;  // store sender
        this.toUserId = toUserId;      // store recipient
        this.status = RequestStatus.PENDING; // starts pending
    }

    public String getRequestId() { return requestId; }     // id getter
    public String getFromUserId() { return fromUserId; }     // sender getter
    public String getToUserId() { return toUserId; }          // recipient getter
    public RequestStatus getStatus() { return status; }        // status getter
    public void setStatus(RequestStatus status) { this.status = status; } // status setter
}

// Creates connection requests with sequential ids.
class ConnectionRequestFactory {
    private int counter = 0; // running id counter across all requests created

    public ConnectionRequest createRequest(String fromUserId, String toUserId) {
        counter++;                                                       // bump id counter
        return new ConnectionRequest("REQ-" + counter, fromUserId, toUserId); // e.g. REQ-1
    }
}

// A piece of content authored by a user.
class Post {
    private final String postId;    // unique id
    private final String authorId;   // who wrote it
    private final String content;    // post body
    private final int timestamp;      // used for recency ranking

    public Post(String postId, String authorId, String content, int timestamp) {
        this.postId = postId;       // store id
        this.authorId = authorId;    // store author
        this.content = content;       // store content
        this.timestamp = timestamp;    // store timestamp
    }

    public String getPostId() { return postId; }         // id getter
    public String getAuthorId() { return authorId; }       // author getter
    public String getContent() { return content; }          // content getter
    public int getTimestamp() { return timestamp; }           // timestamp getter
}

```

**python**

```python
from enum import Enum

# Lifecycle status of a single connection request.
class RequestStatus(Enum):
    PENDING = "PENDING"    # awaiting a response
    ACCEPTED = "ACCEPTED"  # recipient accepted, edge added
    REJECTED = "REJECTED"  # recipient rejected, no edge

# A member of the network and their direct connections.
class User:
    def __init__(self, user_id, name):
        self.user_id = user_id  # unique id
        self.name = name          # display name
        self.connections = set()   # directly connected user ids

# A request from one user to another to become connections.
class ConnectionRequest:
    def __init__(self, request_id, from_user_id, to_user_id):
        self.request_id = request_id    # unique id
        self.from_user_id = from_user_id  # sender
        self.to_user_id = to_user_id       # recipient
        self.status = RequestStatus.PENDING  # starts pending

# Creates connection requests with sequential ids.
class ConnectionRequestFactory:
    def __init__(self):
        self.counter = 0  # running id counter across all requests created

    def create_request(self, from_user_id, to_user_id):
        self.counter += 1  # bump id counter
        return ConnectionRequest(f"REQ-{self.counter}", from_user_id, to_user_id)  # e.g. REQ-1

# A piece of content authored by a user.
class Post:
    def __init__(self, post_id, author_id, content, timestamp):
        self.post_id = post_id      # unique id
        self.author_id = author_id    # who wrote it
        self.content = content          # post body
        self.timestamp = timestamp       # used for recency ranking

def main():
    alice = User("Alice", "Alice")
    bob = User("Bob", "Bob")
    factory = ConnectionRequestFactory()
    r1 = factory.create_request(alice.user_id, bob.user_id)
    r2 = factory.create_request(bob.user_id, "Carol")
    print(f"{r1.request_id} from {r1.from_user_id} to {r1.to_user_id} is {r1.status.value}")
    print(f"{r2.request_id} from {r2.from_user_id} to {r2.to_user_id} is {r2.status.value}")
    r1.status = RequestStatus.ACCEPTED
    alice.connections.add(bob.user_id)
    bob.connections.add(alice.user_id)
    print(f"{r1.request_id} is now {r1.status.value}")
    print(f"{alice.name} has {len(alice.connections)} connection")
    post = Post("P1", bob.user_id, "Hello World", 10)
    print(f"{post.post_id} by {post.author_id}: {post.content} at {post.timestamp}")

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <set>
using namespace std;

// Lifecycle status of a single connection request.
enum class RequestStatus { PENDING, ACCEPTED, REJECTED };

// A member of the network and their direct connections.
class User {
public:
    string userId;         // unique id
    string name;             // display name
    set<string> connections; // directly connected user ids

    User() {}
    User(string id, string n) : userId(id), name(n) {}
    // constructor stores id and name; connections starts empty
};

// A request from one user to another to become connections.
class ConnectionRequest {
public:
    string requestId;    // unique id
    string fromUserId;     // sender
    string toUserId;         // recipient
    RequestStatus status;     // current lifecycle state

    ConnectionRequest() {}
    ConnectionRequest(string id, string from, string to)
        : requestId(id), fromUserId(from), toUserId(to), status(RequestStatus::PENDING) {}
    // constructor stores id, sender, and recipient; starts as PENDING
};

// Creates connection requests with sequential ids.
class ConnectionRequestFactory {
    int counter = 0; // running id counter across all requests created

public:
    ConnectionRequest createRequest(string fromUserId, string toUserId) {
        counter++;                                                          // bump id counter
        return ConnectionRequest("REQ-" + to_string(counter), fromUserId, toUserId); // e.g. REQ-1
    }
};

// A piece of content authored by a user.
class Post {
public:
    string postId;    // unique id
    string authorId;    // who wrote it
    string content;      // post body
    int timestamp;         // used for recency ranking

    Post() {}
    Post(string id, string author, string c, int ts) : postId(id), authorId(author), content(c), timestamp(ts) {}
    // constructor stores id, author, content, and timestamp
};

string statusName(RequestStatus status) {
    switch (status) {
        case RequestStatus::PENDING: return "PENDING";
        case RequestStatus::ACCEPTED: return "ACCEPTED";
        default: return "REJECTED";
    }
}

int main() {
    User alice("Alice", "Alice");
    User bob("Bob", "Bob");
    ConnectionRequestFactory factory;
    ConnectionRequest r1 = factory.createRequest(alice.userId, bob.userId);
    ConnectionRequest r2 = factory.createRequest(bob.userId, "Carol");
    cout << r1.requestId << " from " << r1.fromUserId << " to " << r1.toUserId << " is " << statusName(r1.status) << endl;
    cout << r2.requestId << " from " << r2.fromUserId << " to " << r2.toUserId << " is " << statusName(r2.status) << endl;
    r1.status = RequestStatus::ACCEPTED;
    alice.connections.insert(bob.userId);
    bob.connections.insert(alice.userId);
    cout << r1.requestId << " is now " << statusName(r1.status) << endl;
    cout << alice.name << " has " << alice.connections.size() << " connection" << endl;
    Post post("P1", bob.userId, "Hello World", 10);
    cout << post.postId << " by " << post.authorId << ": " << post.content << " at " << post.timestamp << endl;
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
        User alice = new User("Alice", "Alice");
        User bob = new User("Bob", "Bob");
        ConnectionRequestFactory factory = new ConnectionRequestFactory();
        ConnectionRequest r1 = factory.CreateRequest(alice.UserId, bob.UserId);
        ConnectionRequest r2 = factory.CreateRequest(bob.UserId, "Carol");
        Console.WriteLine(r1.RequestId + " from " + r1.FromUserId + " to " + r1.ToUserId + " is " + r1.Status);
        Console.WriteLine(r2.RequestId + " from " + r2.FromUserId + " to " + r2.ToUserId + " is " + r2.Status);
        r1.Status = RequestStatus.ACCEPTED;
        alice.Connections.Add(bob.UserId);
        bob.Connections.Add(alice.UserId);
        Console.WriteLine(r1.RequestId + " is now " + r1.Status);
        Console.WriteLine(alice.Name + " has " + alice.Connections.Count + " connection");
        Post post = new Post("P1", bob.UserId, "Hello World", 10);
        Console.WriteLine(post.PostId + " by " + post.AuthorId + ": " + post.Content + " at " + post.Timestamp);
    }
}

enum RequestStatus
{
    PENDING,
    ACCEPTED,
    REJECTED
}

class User
{
    private readonly string userId;
    private readonly string name;
    private readonly HashSet<string> connections = new HashSet<string>();

    public User(string userId, string name)
    {
        this.userId = userId;
        this.name = name;
    }

    public string UserId { get { return userId; } }
    public string Name { get { return name; } }
    public HashSet<string> Connections { get { return connections; } }
}

class ConnectionRequest
{
    private readonly string requestId;
    private readonly string fromUserId;
    private readonly string toUserId;
    private RequestStatus status;

    public ConnectionRequest(string requestId, string fromUserId, string toUserId)
    {
        this.requestId = requestId;
        this.fromUserId = fromUserId;
        this.toUserId = toUserId;
        this.status = RequestStatus.PENDING;
    }

    public string RequestId { get { return requestId; } }
    public string FromUserId { get { return fromUserId; } }
    public string ToUserId { get { return toUserId; } }
    public RequestStatus Status
    {
        get { return status; }
        set { status = value; }
    }
}

class ConnectionRequestFactory
{
    private int counter = 0;

    public ConnectionRequest CreateRequest(string fromUserId, string toUserId)
    {
        counter++;
        return new ConnectionRequest("REQ-" + counter, fromUserId, toUserId);
    }
}

class Post
{
    private readonly string postId;
    private readonly string authorId;
    private readonly string content;
    private readonly int timestamp;

    public Post(string postId, string authorId, string content, int timestamp)
    {
        this.postId = postId;
        this.authorId = authorId;
        this.content = content;
        this.timestamp = timestamp;
    }

    public string PostId { get { return postId; } }
    public string AuthorId { get { return authorId; } }
    public string Content { get { return content; } }
    public int Timestamp { get { return timestamp; } }
}

```

**go**

```go
package main

import (
	"fmt"
)

type RequestStatus int

const (
	Pending RequestStatus = iota
	Accepted
	Rejected
)

func (s RequestStatus) String() string {
	switch s {
	case Pending:
		return "PENDING"
	case Accepted:
		return "ACCEPTED"
	case Rejected:
		return "REJECTED"
	}
	return "UNKNOWN"
}

type User struct {
	userID      string
	name        string
	connections map[string]bool
}

func NewUser(userID, name string) *User {
	return &User{userID: userID, name: name, connections: make(map[string]bool)}
}

func (u *User) UserID() string               { return u.userID }
func (u *User) Name() string                 { return u.name }
func (u *User) Connections() map[string]bool { return u.connections }

type ConnectionRequest struct {
	requestID  string
	fromUserID string
	toUserID   string
	status     RequestStatus
}

func NewConnectionRequest(requestID, fromUserID, toUserID string) *ConnectionRequest {
	return &ConnectionRequest{requestID: requestID, fromUserID: fromUserID, toUserID: toUserID, status: Pending}
}

func (r *ConnectionRequest) RequestID() string              { return r.requestID }
func (r *ConnectionRequest) FromUserID() string             { return r.fromUserID }
func (r *ConnectionRequest) ToUserID() string               { return r.toUserID }
func (r *ConnectionRequest) Status() RequestStatus          { return r.status }
func (r *ConnectionRequest) SetStatus(status RequestStatus) { r.status = status }

type ConnectionRequestFactory struct {
	counter int
}

func (f *ConnectionRequestFactory) CreateRequest(fromUserID, toUserID string) *ConnectionRequest {
	f.counter++
	return NewConnectionRequest(fmt.Sprintf("REQ-%d", f.counter), fromUserID, toUserID)
}

type Post struct {
	postID    string
	authorID  string
	content   string
	timestamp int
}

func NewPost(postID, authorID, content string, timestamp int) *Post {
	return &Post{postID: postID, authorID: authorID, content: content, timestamp: timestamp}
}

func (p *Post) PostID() string   { return p.postID }
func (p *Post) AuthorID() string { return p.authorID }
func (p *Post) Content() string  { return p.content }
func (p *Post) Timestamp() int   { return p.timestamp }

func main() {
	alice := NewUser("Alice", "Alice")
	bob := NewUser("Bob", "Bob")
	factory := &ConnectionRequestFactory{}
	r1 := factory.CreateRequest(alice.UserID(), bob.UserID())
	r2 := factory.CreateRequest(bob.UserID(), "Carol")
	fmt.Println(r1.RequestID() + " from " + r1.FromUserID() + " to " + r1.ToUserID() + " is " + r1.Status().String())
	fmt.Println(r2.RequestID() + " from " + r2.FromUserID() + " to " + r2.ToUserID() + " is " + r2.Status().String())
	r1.SetStatus(Accepted)
	alice.Connections()[bob.UserID()] = true
	bob.Connections()[alice.UserID()] = true
	fmt.Println(r1.RequestID() + " is now " + r1.Status().String())
	fmt.Printf("%s has %d connection\n", alice.Name(), len(alice.Connections()))
	post := NewPost("P1", bob.UserID(), "Hello World", 10)
	fmt.Printf("%s by %s: %s at %d\n", post.PostID(), post.AuthorID(), post.Content(), post.Timestamp())
}

```

FeedRankingStrategy, RecencyFeedRankingStrategy, NetworkObserver and ConsoleNetworkObserver:

**java**

```java
public class Main {
    public static void main(String[] args) {
        FeedRankingStrategy strategy = new RecencyFeedRankingStrategy();
        java.util.List<Post> candidates = new java.util.ArrayList<>();
        candidates.add(new Post("P1", "Bob", "Hello World", 10));
        candidates.add(new Post("P3", "Carol", "Carol's post", 30));
        candidates.add(new Post("P2", "Bob", "Second post", 20));
        for (Post post : strategy.rank(candidates)) {
            System.out.println("Feed item: " + post.getContent() + " at " + post.getTimestamp());
        }

        NetworkObserver observer = new ConsoleNetworkObserver();
        ConnectionRequest accepted = new ConnectionRequest("REQ-1", "Alice", "Bob");
        observer.onConnectionRequestSent(accepted);
        observer.onConnectionAccepted(accepted);
        ConnectionRequest rejected = new ConnectionRequest("REQ-2", "Alice", "Dave");
        observer.onConnectionRequestSent(rejected);
        observer.onConnectionRejected(rejected);
        observer.onDuplicateRequestRejected("Bob", "Alice");
    }
}

// Strategy interface: how candidate posts are ordered into a feed.
interface FeedRankingStrategy {
    java.util.List<Post> rank(java.util.List<Post> candidatePosts);
}

// Orders posts from most recent to least recent.
class RecencyFeedRankingStrategy implements FeedRankingStrategy {
    @Override
    public java.util.List<Post> rank(java.util.List<Post> candidatePosts) {
        java.util.List<Post> sorted = new java.util.ArrayList<>(candidatePosts); // copy to avoid mutating the input
        sorted.sort((a, b) -> b.getTimestamp()-a.getTimestamp());               // descending by timestamp
        return sorted; // most recent first
    }
}

// Observer interface: reacts to network lifecycle events.
interface NetworkObserver {
    void onConnectionRequestSent(ConnectionRequest request);                     // request created
    void onConnectionAccepted(ConnectionRequest request);                         // edge added
    void onConnectionRejected(ConnectionRequest request);                          // request closed, no edge
    void onDuplicateRequestRejected(String fromUserId, String toUserId);            // blocked before creation
}

// Simple observer that prints events to the console.
class ConsoleNetworkObserver implements NetworkObserver {
    @Override
    public void onConnectionRequestSent(ConnectionRequest request) {
        System.out.println("Request " + request.getRequestId() + " sent from " + request.getFromUserId() + " to " + request.getToUserId());
    }

    @Override
    public void onConnectionAccepted(ConnectionRequest request) {
        System.out.println("Request " + request.getRequestId() + " accepted, " + request.getFromUserId() + " and " + request.getToUserId() + " are now connected");
    }

    @Override
    public void onConnectionRejected(ConnectionRequest request) {
        System.out.println("Request " + request.getRequestId() + " rejected");
    }

    @Override
    public void onDuplicateRequestRejected(String fromUserId, String toUserId) {
        System.out.println("Duplicate request rejected between " + fromUserId + " and " + toUserId);
    }
}

enum RequestStatus { PENDING, ACCEPTED, REJECTED }

class ConnectionRequest {
    private final String requestId;
    private final String fromUserId;
    private final String toUserId;
    private RequestStatus status;

    public ConnectionRequest(String requestId, String fromUserId, String toUserId) {
        this.requestId = requestId;
        this.fromUserId = fromUserId;
        this.toUserId = toUserId;
        this.status = RequestStatus.PENDING;
    }

    public String getRequestId() { return requestId; }
    public String getFromUserId() { return fromUserId; }
    public String getToUserId() { return toUserId; }
    public RequestStatus getStatus() { return status; }
    public void setStatus(RequestStatus status) { this.status = status; }
}

class Post {
    private final String postId;
    private final String authorId;
    private final String content;
    private final int timestamp;

    public Post(String postId, String authorId, String content, int timestamp) {
        this.postId = postId;
        this.authorId = authorId;
        this.content = content;
        this.timestamp = timestamp;
    }

    public String getPostId() { return postId; }
    public String getAuthorId() { return authorId; }
    public String getContent() { return content; }
    public int getTimestamp() { return timestamp; }
}

```

**python**

```python
# Strategy interface: how candidate posts are ordered into a feed.
class FeedRankingStrategy:
    def rank(self, candidate_posts):
        raise NotImplementedError

# Orders posts from most recent to least recent.
class RecencyFeedRankingStrategy(FeedRankingStrategy):
    def rank(self, candidate_posts):
        return sorted(candidate_posts, key=lambda post: post.timestamp, reverse=True)  # most recent first

# Observer interface: reacts to network lifecycle events.
class NetworkObserver:
    def on_connection_request_sent(self, request): raise NotImplementedError
    def on_connection_accepted(self, request): raise NotImplementedError
    def on_connection_rejected(self, request): raise NotImplementedError
    def on_duplicate_request_rejected(self, from_user_id, to_user_id): raise NotImplementedError

# Simple observer that prints events to the console.
class ConsoleNetworkObserver(NetworkObserver):
    def on_connection_request_sent(self, request):
        print(f"Request {request.request_id} sent from {request.from_user_id} to {request.to_user_id}")

    def on_connection_accepted(self, request):
        print(f"Request {request.request_id} accepted, {request.from_user_id} and {request.to_user_id} are now connected")

    def on_connection_rejected(self, request):
        print(f"Request {request.request_id} rejected")

    def on_duplicate_request_rejected(self, from_user_id, to_user_id):
        print(f"Duplicate request rejected between {from_user_id} and {to_user_id}")

class RequestStatus:
    PENDING = "PENDING"
    ACCEPTED = "ACCEPTED"
    REJECTED = "REJECTED"

class ConnectionRequest:
    def __init__(self, request_id, from_user_id, to_user_id):
        self.request_id = request_id
        self.from_user_id = from_user_id
        self.to_user_id = to_user_id
        self.status = RequestStatus.PENDING

class Post:
    def __init__(self, post_id, author_id, content, timestamp):
        self.post_id = post_id
        self.author_id = author_id
        self.content = content
        self.timestamp = timestamp

def main():
    strategy = RecencyFeedRankingStrategy()
    candidates = [
        Post("P1", "Bob", "Hello World", 10),
        Post("P3", "Carol", "Carol's post", 30),
        Post("P2", "Bob", "Second post", 20),
    ]
    for post in strategy.rank(candidates):
        print(f"Feed item: {post.content} at {post.timestamp}")

    observer = ConsoleNetworkObserver()
    accepted = ConnectionRequest("REQ-1", "Alice", "Bob")
    observer.on_connection_request_sent(accepted)
    observer.on_connection_accepted(accepted)
    rejected = ConnectionRequest("REQ-2", "Alice", "Dave")
    observer.on_connection_request_sent(rejected)
    observer.on_connection_rejected(rejected)
    observer.on_duplicate_request_rejected("Bob", "Alice")

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <string>
#include <vector>
#include <algorithm>
#include <iostream>
using namespace std;

enum class RequestStatus { PENDING, ACCEPTED, REJECTED };

class ConnectionRequest {
public:
    string requestId;
    string fromUserId;
    string toUserId;
    RequestStatus status;

    ConnectionRequest() {}
    ConnectionRequest(string id, string from, string to)
        : requestId(id), fromUserId(from), toUserId(to), status(RequestStatus::PENDING) {}
};

class Post {
public:
    string postId;
    string authorId;
    string content;
    int timestamp;

    Post() {}
    Post(string id, string author, string c, int ts) : postId(id), authorId(author), content(c), timestamp(ts) {}
};

// Strategy interface: how candidate posts are ordered into a feed.
class FeedRankingStrategy {
public:
    virtual vector<Post> rank(vector<Post> candidatePosts) = 0;
    virtual ~FeedRankingStrategy() {}
};

// Orders posts from most recent to least recent.
class RecencyFeedRankingStrategy : public FeedRankingStrategy {
public:
    vector<Post> rank(vector<Post> candidatePosts) override {
        vector<Post> sorted = candidatePosts;                                     // copy to avoid mutating the input
        std::sort(sorted.begin(), sorted.end(), [](const Post& a, const Post& b) {  // descending by timestamp
            return a.timestamp > b.timestamp;
        });
        return sorted; // most recent first
    }
};

// Observer interface: reacts to network lifecycle events.
class NetworkObserver {
public:
    virtual void onConnectionRequestSent(const ConnectionRequest& request) = 0;
    virtual void onConnectionAccepted(const ConnectionRequest& request) = 0;
    virtual void onConnectionRejected(const ConnectionRequest& request) = 0;
    virtual void onDuplicateRequestRejected(const string& fromUserId, const string& toUserId) = 0;
    virtual ~NetworkObserver() {}
};

// Simple observer that prints events to the console.
class ConsoleNetworkObserver : public NetworkObserver {
public:
    void onConnectionRequestSent(const ConnectionRequest& request) override {
        cout << "Request " << request.requestId << " sent from " << request.fromUserId << " to " << request.toUserId << endl;
    }
    void onConnectionAccepted(const ConnectionRequest& request) override {
        cout << "Request " << request.requestId << " accepted, " << request.fromUserId << " and " << request.toUserId << " are now connected" << endl;
    }
    void onConnectionRejected(const ConnectionRequest& request) override {
        cout << "Request " << request.requestId << " rejected" << endl;
    }
    void onDuplicateRequestRejected(const string& fromUserId, const string& toUserId) override {
        cout << "Duplicate request rejected between " << fromUserId << " and " << toUserId << endl;
    }
};

int main() {
    RecencyFeedRankingStrategy recency;
    FeedRankingStrategy& strategy = recency;
    vector<Post> candidates;
    candidates.push_back(Post("P1", "Bob", "Hello World", 10));
    candidates.push_back(Post("P3", "Carol", "Carol's post", 30));
    candidates.push_back(Post("P2", "Bob", "Second post", 20));
    for (auto& post : strategy.rank(candidates)) {
        cout << "Feed item: " << post.content << " at " << post.timestamp << endl;
    }

    ConsoleNetworkObserver console;
    NetworkObserver& observer = console;
    ConnectionRequest accepted("REQ-1", "Alice", "Bob");
    observer.onConnectionRequestSent(accepted);
    observer.onConnectionAccepted(accepted);
    ConnectionRequest rejected("REQ-2", "Alice", "Dave");
    observer.onConnectionRequestSent(rejected);
    observer.onConnectionRejected(rejected);
    observer.onDuplicateRequestRejected("Bob", "Alice");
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
        FeedRankingStrategy strategy = new RecencyFeedRankingStrategy();
        List<Post> candidates = new List<Post>();
        candidates.Add(new Post("P1", "Bob", "Hello World", 10));
        candidates.Add(new Post("P3", "Carol", "Carol's post", 30));
        candidates.Add(new Post("P2", "Bob", "Second post", 20));
        foreach (Post post in strategy.Rank(candidates))
        {
            Console.WriteLine("Feed item: " + post.Content + " at " + post.Timestamp);
        }

        NetworkObserver observer = new ConsoleNetworkObserver();
        ConnectionRequest accepted = new ConnectionRequest("REQ-1", "Alice", "Bob");
        observer.OnConnectionRequestSent(accepted);
        observer.OnConnectionAccepted(accepted);
        ConnectionRequest rejected = new ConnectionRequest("REQ-2", "Alice", "Dave");
        observer.OnConnectionRequestSent(rejected);
        observer.OnConnectionRejected(rejected);
        observer.OnDuplicateRequestRejected("Bob", "Alice");
    }
}

interface FeedRankingStrategy
{
    List<Post> Rank(List<Post> candidatePosts);
}

class RecencyFeedRankingStrategy : FeedRankingStrategy
{
    public List<Post> Rank(List<Post> candidatePosts)
    {
        List<Post> sorted = new List<Post>(candidatePosts);
        sorted.Sort((a, b) => b.Timestamp - a.Timestamp);
        return sorted;
    }
}

interface NetworkObserver
{
    void OnConnectionRequestSent(ConnectionRequest request);
    void OnConnectionAccepted(ConnectionRequest request);
    void OnConnectionRejected(ConnectionRequest request);
    void OnDuplicateRequestRejected(string fromUserId, string toUserId);
}

class ConsoleNetworkObserver : NetworkObserver
{
    public void OnConnectionRequestSent(ConnectionRequest request)
    {
        Console.WriteLine("Request " + request.RequestId + " sent from " + request.FromUserId + " to " + request.ToUserId);
    }

    public void OnConnectionAccepted(ConnectionRequest request)
    {
        Console.WriteLine("Request " + request.RequestId + " accepted, " + request.FromUserId + " and " + request.ToUserId + " are now connected");
    }

    public void OnConnectionRejected(ConnectionRequest request)
    {
        Console.WriteLine("Request " + request.RequestId + " rejected");
    }

    public void OnDuplicateRequestRejected(string fromUserId, string toUserId)
    {
        Console.WriteLine("Duplicate request rejected between " + fromUserId + " and " + toUserId);
    }
}

enum RequestStatus
{
    PENDING,
    ACCEPTED,
    REJECTED
}

class ConnectionRequest
{
    private readonly string requestId;
    private readonly string fromUserId;
    private readonly string toUserId;
    private RequestStatus status;

    public ConnectionRequest(string requestId, string fromUserId, string toUserId)
    {
        this.requestId = requestId;
        this.fromUserId = fromUserId;
        this.toUserId = toUserId;
        this.status = RequestStatus.PENDING;
    }

    public string RequestId { get { return requestId; } }
    public string FromUserId { get { return fromUserId; } }
    public string ToUserId { get { return toUserId; } }
    public RequestStatus Status
    {
        get { return status; }
        set { status = value; }
    }
}

class Post
{
    private readonly string postId;
    private readonly string authorId;
    private readonly string content;
    private readonly int timestamp;

    public Post(string postId, string authorId, string content, int timestamp)
    {
        this.postId = postId;
        this.authorId = authorId;
        this.content = content;
        this.timestamp = timestamp;
    }

    public string PostId { get { return postId; } }
    public string AuthorId { get { return authorId; } }
    public string Content { get { return content; } }
    public int Timestamp { get { return timestamp; } }
}

```

**go**

```go
package main

import (
	"fmt"
	"sort"
)

type RequestStatus int

const (
	Pending RequestStatus = iota
	Accepted
	Rejected
)

func (s RequestStatus) String() string {
	switch s {
	case Pending:
		return "PENDING"
	case Accepted:
		return "ACCEPTED"
	case Rejected:
		return "REJECTED"
	}
	return "UNKNOWN"
}

type ConnectionRequest struct {
	requestID  string
	fromUserID string
	toUserID   string
	status     RequestStatus
}

func NewConnectionRequest(requestID, fromUserID, toUserID string) *ConnectionRequest {
	return &ConnectionRequest{requestID: requestID, fromUserID: fromUserID, toUserID: toUserID, status: Pending}
}

func (r *ConnectionRequest) RequestID() string              { return r.requestID }
func (r *ConnectionRequest) FromUserID() string             { return r.fromUserID }
func (r *ConnectionRequest) ToUserID() string               { return r.toUserID }
func (r *ConnectionRequest) Status() RequestStatus          { return r.status }
func (r *ConnectionRequest) SetStatus(status RequestStatus) { r.status = status }

type Post struct {
	postID    string
	authorID  string
	content   string
	timestamp int
}

func NewPost(postID, authorID, content string, timestamp int) *Post {
	return &Post{postID: postID, authorID: authorID, content: content, timestamp: timestamp}
}

func (p *Post) PostID() string   { return p.postID }
func (p *Post) AuthorID() string { return p.authorID }
func (p *Post) Content() string  { return p.content }
func (p *Post) Timestamp() int   { return p.timestamp }

type FeedRankingStrategy interface {
	Rank(candidatePosts []*Post) []*Post
}

type RecencyFeedRankingStrategy struct{}

func (RecencyFeedRankingStrategy) Rank(candidatePosts []*Post) []*Post {
	sorted := make([]*Post, len(candidatePosts))
	copy(sorted, candidatePosts)
	sort.Slice(sorted, func(i, j int) bool { return sorted[i].Timestamp() > sorted[j].Timestamp() })
	return sorted
}

type NetworkObserver interface {
	OnConnectionRequestSent(request *ConnectionRequest)
	OnConnectionAccepted(request *ConnectionRequest)
	OnConnectionRejected(request *ConnectionRequest)
	OnDuplicateRequestRejected(fromUserID, toUserID string)
}

type ConsoleNetworkObserver struct{}

func (ConsoleNetworkObserver) OnConnectionRequestSent(request *ConnectionRequest) {
	fmt.Println("Request " + request.RequestID() + " sent from " + request.FromUserID() + " to " + request.ToUserID())
}

func (ConsoleNetworkObserver) OnConnectionAccepted(request *ConnectionRequest) {
	fmt.Println("Request " + request.RequestID() + " accepted, " + request.FromUserID() + " and " + request.ToUserID() + " are now connected")
}

func (ConsoleNetworkObserver) OnConnectionRejected(request *ConnectionRequest) {
	fmt.Println("Request " + request.RequestID() + " rejected")
}

func (ConsoleNetworkObserver) OnDuplicateRequestRejected(fromUserID, toUserID string) {
	fmt.Println("Duplicate request rejected between " + fromUserID + " and " + toUserID)
}

func main() {
	var strategy FeedRankingStrategy = RecencyFeedRankingStrategy{}
	candidates := []*Post{
		NewPost("P1", "Bob", "Hello World", 10),
		NewPost("P3", "Carol", "Carol's post", 30),
		NewPost("P2", "Bob", "Second post", 20),
	}
	for _, post := range strategy.Rank(candidates) {
		fmt.Printf("Feed item: %s at %d\n", post.Content(), post.Timestamp())
	}

	var observer NetworkObserver = ConsoleNetworkObserver{}
	accepted := NewConnectionRequest("REQ-1", "Alice", "Bob")
	observer.OnConnectionRequestSent(accepted)
	observer.OnConnectionAccepted(accepted)
	rejected := NewConnectionRequest("REQ-2", "Alice", "Dave")
	observer.OnConnectionRequestSent(rejected)
	observer.OnConnectionRejected(rejected)
	observer.OnDuplicateRequestRejected("Bob", "Alice")
}

```

NetworkService, including the duplicate-request check, request handling, BFS degree calculation, and feed generation:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        NetworkService service = new NetworkService(new RecencyFeedRankingStrategy());
        service.addObserver(new ConsoleNetworkObserver());
        ConnectionRequestFactory factory = new ConnectionRequestFactory();
        for (String name : new String[] {"Alice", "Bob", "Carol", "Dave", "Erin"}) {
            service.addUser(new User(name, name));
        }

        ConnectionRequest r1 = service.sendConnectionRequest("Alice", "Bob", factory);
        service.respondToRequest(r1.getRequestId(), true);
        ConnectionRequest r2 = service.sendConnectionRequest("Bob", "Carol", factory);
        service.respondToRequest(r2.getRequestId(), true);
        ConnectionRequest r3 = service.sendConnectionRequest("Carol", "Dave", factory);
        service.respondToRequest(r3.getRequestId(), true);
        ConnectionRequest r4 = service.sendConnectionRequest("Alice", "Erin", factory);
        service.respondToRequest(r4.getRequestId(), false);
        service.sendConnectionRequest("Dave", "Erin", factory);

        try {
            service.sendConnectionRequest("Bob", "Alice", factory);
        } catch (DuplicateConnectionException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
        try {
            service.sendConnectionRequest("Erin", "Dave", factory);
        } catch (DuplicateConnectionException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
        try {
            service.respondToRequest(r4.getRequestId(), true);
        } catch (RequestAlreadyRespondedException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }
        try {
            service.respondToRequest("REQ-99", true);
        } catch (InvalidRequestException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        for (String other : new String[] {"Alice", "Bob", "Carol", "Dave", "Erin"}) {
            System.out.println("Degree Alice-" + other + ": " + service.getConnectionDegree("Alice", other));
        }

        service.addPost(new Post("P1", "Bob", "Hello World", 10));
        service.addPost(new Post("P2", "Bob", "Second post", 20));
        service.addPost(new Post("P3", "Carol", "Carol's post", 30));

        for (Post post : service.generateFeed("Alice")) {
            System.out.println("Alice feed: " + post.getContent() + " at " + post.getTimestamp());
        }
        for (Post post : service.generateFeed("Dave")) {
            System.out.println("Dave feed: " + post.getContent() + " at " + post.getTimestamp());
        }
        System.out.println("Erin feed size: " + service.generateFeed("Erin").size());
    }
}

// Custom exceptions for the realistic failure modes.
class DuplicateConnectionException extends RuntimeException {
    public DuplicateConnectionException(String msg) { super(msg); }
}
class InvalidRequestException extends RuntimeException {
    public InvalidRequestException(String msg) { super(msg); }
}
class RequestAlreadyRespondedException extends RuntimeException {
    public RequestAlreadyRespondedException(String msg) { super(msg); }
}

// The core orchestrator tying every piece together.
class NetworkService {
    private final java.util.Map<String, User> users = new java.util.HashMap<>();               // userId -> User
    private final java.util.Map<String, ConnectionRequest> requests = new java.util.HashMap<>(); // requestId -> ConnectionRequest
    private final java.util.Map<String, java.util.List<Post>> posts = new java.util.HashMap<>();  // authorId -> their posts
    private final FeedRankingStrategy rankingStrategy;    // pluggable ranking policy
    private final java.util.List<NetworkObserver> observers = new java.util.ArrayList<>(); // listeners
    private int requestCounter = 0; // simple id generator

    public NetworkService(FeedRankingStrategy rankingStrategy) {
        this.rankingStrategy = rankingStrategy; // store chosen policy
    }

    public void addUser(User user) { users.put(user.getUserId(), user); posts.put(user.getUserId(), new java.util.ArrayList<>()); } // register a user
    public void addObserver(NetworkObserver observer) { observers.add(observer); } // register a listener
    public void addPost(Post post) { posts.get(post.getAuthorId()).add(post); }     // record a post

    private boolean alreadyRelated(String userIdA, String userIdB) {
        if (users.get(userIdA).getConnections().contains(userIdB)) return true; // already connected
        for (ConnectionRequest r : requests.values()) {                          // scan existing requests
            boolean samePair = (r.getFromUserId().equals(userIdA) && r.getToUserId().equals(userIdB))
                    || (r.getFromUserId().equals(userIdB) && r.getToUserId().equals(userIdA));
            if (samePair && r.getStatus() == RequestStatus.PENDING) return true;   // a pending request already exists
        }
        return false; // no existing relationship or pending request
    }

    // Sends a request, rejecting duplicates between an already-related pair.
    public synchronized ConnectionRequest sendConnectionRequest(String fromUserId, String toUserId, ConnectionRequestFactory factory) {
        if (alreadyRelated(fromUserId, toUserId)) {                                // already connected or already pending
            for (NetworkObserver obs : observers) obs.onDuplicateRequestRejected(fromUserId, toUserId); // notify
            throw new DuplicateConnectionException("A request or connection already exists between " + fromUserId + " and " + toUserId);
        }
        ConnectionRequest request = factory.createRequest(fromUserId, toUserId); // build request
        requests.put(request.getRequestId(), request);                             // store it
        for (NetworkObserver obs : observers) obs.onConnectionRequestSent(request); // notify
        return request; // hand back to caller
    }

    // Resolves a pending request, adding an undirected edge only on acceptance.
    public synchronized void respondToRequest(String requestId, boolean accept) {
        ConnectionRequest request = requests.get(requestId);                        // look up request
        if (request == null) throw new InvalidRequestException("Unknown request: " + requestId);
        if (request.getStatus() != RequestStatus.PENDING) {                          // already resolved
            throw new RequestAlreadyRespondedException("Request " + requestId + " was already responded to");
        }
        if (accept) {                                                                  // recipient accepts
            request.setStatus(RequestStatus.ACCEPTED);                                   // mark accepted
            users.get(request.getFromUserId()).getConnections().add(request.getToUserId()); // edge, sender side
            users.get(request.getToUserId()).getConnections().add(request.getFromUserId()); // edge, recipient side
            for (NetworkObserver obs : observers) obs.onConnectionAccepted(request);       // notify
        } else {                                                                        // recipient rejects
            request.setStatus(RequestStatus.REJECTED);                                    // mark rejected, no edge
            for (NetworkObserver obs : observers) obs.onConnectionRejected(request);        // notify
        }
    }

    // Breadth-first search over the undirected connection graph, capped at 3 hops.
    public int getConnectionDegree(String userIdA, String userIdB) {
        if (userIdA.equals(userIdB)) return 0;                                           // same user, degree zero
        java.util.Set<String> visited = new java.util.HashSet<>();                        // nodes already explored
        java.util.Queue<String> queue = new java.util.LinkedList<>();                      // BFS frontier
        java.util.Map<String, Integer> depth = new java.util.HashMap<>();                   // distance from userIdA
        queue.add(userIdA);                                                                 // start BFS here
        visited.add(userIdA);
        depth.put(userIdA, 0);
        while (!queue.isEmpty()) {                                                           // explore level by level
            String current = queue.poll();                                                    // next node
            int currentDepth = depth.get(current);                                              // its distance
            if (currentDepth >= 3) continue;                                                     // do not expand past the cap
            for (String neighbor : users.get(current).getConnections()) {                          // scan its connections
                if (neighbor.equals(userIdB)) return currentDepth + 1;                                // found the target
                if (!visited.contains(neighbor)) {                                                     // first time seeing it
                    visited.add(neighbor);
                    depth.put(neighbor, currentDepth + 1);
                    queue.add(neighbor);
                }
            }
        }
        return 4; // not found within 3 hops: reported as "beyond 3rd degree"
    }

    // Collects posts from 1st-degree connections and ranks them via the configured strategy.
    public java.util.List<Post> generateFeed(String userId) {
        java.util.List<Post> candidates = new java.util.ArrayList<>();                    // gathered posts
        for (String connectionId : users.get(userId).getConnections()) {                   // scan direct connections only
            candidates.addAll(posts.get(connectionId));                                       // include all their posts
        }
        return rankingStrategy.rank(candidates); // delegate ordering to the strategy
    }
}

enum RequestStatus { PENDING, ACCEPTED, REJECTED }

class User {
    private final String userId;
    private final String name;
    private final Set<String> connections = new HashSet<>();

    public User(String userId, String name) {
        this.userId = userId;
        this.name = name;
    }

    public String getUserId() { return userId; }
    public String getName() { return name; }
    public Set<String> getConnections() { return connections; }
}

class ConnectionRequest {
    private final String requestId;
    private final String fromUserId;
    private final String toUserId;
    private RequestStatus status;

    public ConnectionRequest(String requestId, String fromUserId, String toUserId) {
        this.requestId = requestId;
        this.fromUserId = fromUserId;
        this.toUserId = toUserId;
        this.status = RequestStatus.PENDING;
    }

    public String getRequestId() { return requestId; }
    public String getFromUserId() { return fromUserId; }
    public String getToUserId() { return toUserId; }
    public RequestStatus getStatus() { return status; }
    public void setStatus(RequestStatus status) { this.status = status; }
}

class ConnectionRequestFactory {
    private int counter = 0;

    public ConnectionRequest createRequest(String fromUserId, String toUserId) {
        counter++;
        return new ConnectionRequest("REQ-" + counter, fromUserId, toUserId);
    }
}

class Post {
    private final String postId;
    private final String authorId;
    private final String content;
    private final int timestamp;

    public Post(String postId, String authorId, String content, int timestamp) {
        this.postId = postId;
        this.authorId = authorId;
        this.content = content;
        this.timestamp = timestamp;
    }

    public String getPostId() { return postId; }
    public String getAuthorId() { return authorId; }
    public String getContent() { return content; }
    public int getTimestamp() { return timestamp; }
}

interface FeedRankingStrategy {
    List<Post> rank(List<Post> candidatePosts);
}

class RecencyFeedRankingStrategy implements FeedRankingStrategy {
    @Override
    public List<Post> rank(List<Post> candidatePosts) {
        List<Post> sorted = new ArrayList<>(candidatePosts);
        sorted.sort((a, b) -> b.getTimestamp()-a.getTimestamp());
        return sorted;
    }
}

interface NetworkObserver {
    void onConnectionRequestSent(ConnectionRequest request);
    void onConnectionAccepted(ConnectionRequest request);
    void onConnectionRejected(ConnectionRequest request);
    void onDuplicateRequestRejected(String fromUserId, String toUserId);
}

class ConsoleNetworkObserver implements NetworkObserver {
    @Override
    public void onConnectionRequestSent(ConnectionRequest request) {
        System.out.println("Request " + request.getRequestId() + " sent from " + request.getFromUserId() + " to " + request.getToUserId());
    }

    @Override
    public void onConnectionAccepted(ConnectionRequest request) {
        System.out.println("Request " + request.getRequestId() + " accepted, " + request.getFromUserId() + " and " + request.getToUserId() + " are now connected");
    }

    @Override
    public void onConnectionRejected(ConnectionRequest request) {
        System.out.println("Request " + request.getRequestId() + " rejected");
    }

    @Override
    public void onDuplicateRequestRejected(String fromUserId, String toUserId) {
        System.out.println("Duplicate request rejected between " + fromUserId + " and " + toUserId);
    }
}

```

**python**

```python
# Custom exceptions for the realistic failure modes.
class DuplicateConnectionException(Exception): pass
class InvalidRequestException(Exception): pass
class RequestAlreadyRespondedException(Exception): pass

# The core orchestrator tying every piece together.
class NetworkService:
    def __init__(self, ranking_strategy):
        self.users = {}          # userId -> User
        self.requests = {}       # requestId -> ConnectionRequest
        self.posts = {}          # authorId -> their posts
        self.ranking_strategy = ranking_strategy  # pluggable ranking policy
        self.observers = []       # listeners
        self.request_counter = 0  # simple id generator

    def add_user(self, user):
        self.users[user.user_id] = user  # register a user
        self.posts[user.user_id] = []      # init their post list

    def add_observer(self, observer):
        self.observers.append(observer)  # register a listener

    def add_post(self, post):
        self.posts[post.author_id].append(post)  # record a post

    def _already_related(self, user_id_a, user_id_b):
        if user_id_b in self.users[user_id_a].connections:  # already connected
            return True
        for r in self.requests.values():  # scan existing requests
            same_pair = (r.from_user_id == user_id_a and r.to_user_id == user_id_b) or \
                        (r.from_user_id == user_id_b and r.to_user_id == user_id_a)
            if same_pair and r.status == RequestStatus.PENDING:  # a pending request already exists
                return True
        return False  # no existing relationship or pending request

    def send_connection_request(self, from_user_id, to_user_id, factory):
        if self._already_related(from_user_id, to_user_id):  # already connected or already pending
            for obs in self.observers:
                obs.on_duplicate_request_rejected(from_user_id, to_user_id)  # notify
            raise DuplicateConnectionException(f"A request or connection already exists between {from_user_id} and {to_user_id}")
        request = factory.create_request(from_user_id, to_user_id)  # build request
        self.requests[request.request_id] = request                  # store it
        for obs in self.observers:
            obs.on_connection_request_sent(request)  # notify
        return request  # hand back to caller

    def respond_to_request(self, request_id, accept):
        request = self.requests.get(request_id)  # look up request
        if request is None:
            raise InvalidRequestException(f"Unknown request: {request_id}")
        if request.status != RequestStatus.PENDING:  # already resolved
            raise RequestAlreadyRespondedException(f"Request {request_id} was already responded to")
        if accept:  # recipient accepts
            request.status = RequestStatus.ACCEPTED  # mark accepted
            self.users[request.from_user_id].connections.add(request.to_user_id)  # edge, sender side
            self.users[request.to_user_id].connections.add(request.from_user_id)  # edge, recipient side
            for obs in self.observers:
                obs.on_connection_accepted(request)  # notify
        else:  # recipient rejects
            request.status = RequestStatus.REJECTED  # mark rejected, no edge
            for obs in self.observers:
                obs.on_connection_rejected(request)  # notify

    def get_connection_degree(self, user_id_a, user_id_b):
        if user_id_a == user_id_b:
            return 0  # same user, degree zero
        visited = {user_id_a}     # nodes already explored
        queue = [user_id_a]         # BFS frontier
        depth = {user_id_a: 0}       # distance from user_id_a
        head = 0                      # index-based queue pointer
        while head < len(queue):        # explore level by level
            current = queue[head]         # next node
            head += 1
            current_depth = depth[current]  # its distance
            if current_depth >= 3:            # do not expand past the cap
                continue
            for neighbor in self.users[current].connections:  # scan its connections
                if neighbor == user_id_b:
                    return current_depth + 1  # found the target
                if neighbor not in visited:     # first time seeing it
                    visited.add(neighbor)
                    depth[neighbor] = current_depth + 1
                    queue.append(neighbor)
        return 4  # not found within 3 hops: reported as "beyond 3rd degree"

    def generate_feed(self, user_id):
        candidates = []  # gathered posts
        for connection_id in self.users[user_id].connections:  # scan direct connections only
            candidates.extend(self.posts[connection_id])          # include all their posts
        return self.ranking_strategy.rank(candidates)  # delegate ordering to the strategy

class RequestStatus:
    PENDING = "PENDING"
    ACCEPTED = "ACCEPTED"
    REJECTED = "REJECTED"

class User:
    def __init__(self, user_id, name):
        self.user_id = user_id
        self.name = name
        self.connections = set()

class ConnectionRequest:
    def __init__(self, request_id, from_user_id, to_user_id):
        self.request_id = request_id
        self.from_user_id = from_user_id
        self.to_user_id = to_user_id
        self.status = RequestStatus.PENDING

class ConnectionRequestFactory:
    def __init__(self):
        self.counter = 0

    def create_request(self, from_user_id, to_user_id):
        self.counter += 1
        return ConnectionRequest(f"REQ-{self.counter}", from_user_id, to_user_id)

class Post:
    def __init__(self, post_id, author_id, content, timestamp):
        self.post_id = post_id
        self.author_id = author_id
        self.content = content
        self.timestamp = timestamp

class FeedRankingStrategy:
    def rank(self, candidate_posts):
        raise NotImplementedError

class RecencyFeedRankingStrategy(FeedRankingStrategy):
    def rank(self, candidate_posts):
        return sorted(candidate_posts, key=lambda post: post.timestamp, reverse=True)

class NetworkObserver:
    def on_connection_request_sent(self, request): raise NotImplementedError
    def on_connection_accepted(self, request): raise NotImplementedError
    def on_connection_rejected(self, request): raise NotImplementedError
    def on_duplicate_request_rejected(self, from_user_id, to_user_id): raise NotImplementedError

class ConsoleNetworkObserver(NetworkObserver):
    def on_connection_request_sent(self, request):
        print(f"Request {request.request_id} sent from {request.from_user_id} to {request.to_user_id}")

    def on_connection_accepted(self, request):
        print(f"Request {request.request_id} accepted, {request.from_user_id} and {request.to_user_id} are now connected")

    def on_connection_rejected(self, request):
        print(f"Request {request.request_id} rejected")

    def on_duplicate_request_rejected(self, from_user_id, to_user_id):
        print(f"Duplicate request rejected between {from_user_id} and {to_user_id}")

def main():
    service = NetworkService(RecencyFeedRankingStrategy())
    service.add_observer(ConsoleNetworkObserver())
    factory = ConnectionRequestFactory()
    for name in ["Alice", "Bob", "Carol", "Dave", "Erin"]:
        service.add_user(User(name, name))

    r1 = service.send_connection_request("Alice", "Bob", factory)
    service.respond_to_request(r1.request_id, True)
    r2 = service.send_connection_request("Bob", "Carol", factory)
    service.respond_to_request(r2.request_id, True)
    r3 = service.send_connection_request("Carol", "Dave", factory)
    service.respond_to_request(r3.request_id, True)
    r4 = service.send_connection_request("Alice", "Erin", factory)
    service.respond_to_request(r4.request_id, False)
    service.send_connection_request("Dave", "Erin", factory)

    try:
        service.send_connection_request("Bob", "Alice", factory)
    except DuplicateConnectionException as e:
        print(f"Caught expected: {e}")
    try:
        service.send_connection_request("Erin", "Dave", factory)
    except DuplicateConnectionException as e:
        print(f"Caught expected: {e}")
    try:
        service.respond_to_request(r4.request_id, True)
    except RequestAlreadyRespondedException as e:
        print(f"Caught expected: {e}")
    try:
        service.respond_to_request("REQ-99", True)
    except InvalidRequestException as e:
        print(f"Caught expected: {e}")

    for other in ["Alice", "Bob", "Carol", "Dave", "Erin"]:
        print(f"Degree Alice-{other}: {service.get_connection_degree('Alice', other)}")

    service.add_post(Post("P1", "Bob", "Hello World", 10))
    service.add_post(Post("P2", "Bob", "Second post", 20))
    service.add_post(Post("P3", "Carol", "Carol's post", 30))

    for post in service.generate_feed("Alice"):
        print(f"Alice feed: {post.content} at {post.timestamp}")
    for post in service.generate_feed("Dave"):
        print(f"Dave feed: {post.content} at {post.timestamp}")
    print(f"Erin feed size: {len(service.generate_feed('Erin'))}")

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <algorithm>
#include <string>
#include <vector>
#include <map>
#include <set>
#include <queue>
#include <memory>
#include <stdexcept>
using namespace std;

enum class RequestStatus { PENDING, ACCEPTED, REJECTED };

class User {
public:
    string userId;
    string name;
    set<string> connections;

    User() {}
    User(string id, string n) : userId(id), name(n) {}
};

class ConnectionRequest {
public:
    string requestId;
    string fromUserId;
    string toUserId;
    RequestStatus status;

    ConnectionRequest() {}
    ConnectionRequest(string id, string from, string to)
        : requestId(id), fromUserId(from), toUserId(to), status(RequestStatus::PENDING) {}
};

class ConnectionRequestFactory {
    int counter = 0;

public:
    ConnectionRequest createRequest(string fromUserId, string toUserId) {
        counter++;
        return ConnectionRequest("REQ-" + to_string(counter), fromUserId, toUserId);
    }
};

class Post {
public:
    string postId;
    string authorId;
    string content;
    int timestamp;

    Post() {}
    Post(string id, string author, string c, int ts) : postId(id), authorId(author), content(c), timestamp(ts) {}
};

class FeedRankingStrategy {
public:
    virtual vector<Post> rank(vector<Post> candidatePosts) = 0;
    virtual ~FeedRankingStrategy() {}
};

class RecencyFeedRankingStrategy : public FeedRankingStrategy {
public:
    vector<Post> rank(vector<Post> candidatePosts) override {
        vector<Post> sorted = candidatePosts;
        std::sort(sorted.begin(), sorted.end(), [](const Post& a, const Post& b) {
            return a.timestamp > b.timestamp;
        });
        return sorted;
    }
};

class NetworkObserver {
public:
    virtual void onConnectionRequestSent(const ConnectionRequest& request) = 0;
    virtual void onConnectionAccepted(const ConnectionRequest& request) = 0;
    virtual void onConnectionRejected(const ConnectionRequest& request) = 0;
    virtual void onDuplicateRequestRejected(const string& fromUserId, const string& toUserId) = 0;
    virtual ~NetworkObserver() {}
};

class ConsoleNetworkObserver : public NetworkObserver {
public:
    void onConnectionRequestSent(const ConnectionRequest& request) override {
        cout << "Request " << request.requestId << " sent from " << request.fromUserId << " to " << request.toUserId << endl;
    }
    void onConnectionAccepted(const ConnectionRequest& request) override {
        cout << "Request " << request.requestId << " accepted, " << request.fromUserId << " and " << request.toUserId << " are now connected" << endl;
    }
    void onConnectionRejected(const ConnectionRequest& request) override {
        cout << "Request " << request.requestId << " rejected" << endl;
    }
    void onDuplicateRequestRejected(const string& fromUserId, const string& toUserId) override {
        cout << "Duplicate request rejected between " << fromUserId << " and " << toUserId << endl;
    }
};

// Custom exceptions for the realistic failure modes.
class DuplicateConnectionException : public runtime_error {
public: DuplicateConnectionException(const string& msg) : runtime_error(msg) {}
};
class InvalidRequestException : public runtime_error {
public: InvalidRequestException(const string& msg) : runtime_error(msg) {}
};
class RequestAlreadyRespondedException : public runtime_error {
public: RequestAlreadyRespondedException(const string& msg) : runtime_error(msg) {}
};

// The core orchestrator tying every piece together.
class NetworkService {
    map<string, User> users;                       // userId -> User
    map<string, ConnectionRequest> requests;       // requestId -> ConnectionRequest
    map<string, vector<Post>> posts;               // authorId -> their posts
    shared_ptr<FeedRankingStrategy> rankingStrategy; // pluggable ranking policy
    vector<shared_ptr<NetworkObserver>> observers;  // listeners
    int requestCounter = 0;                           // simple id generator

    bool alreadyRelated(string userIdA, string userIdB) {
        if (users.at(userIdA).connections.count(userIdB)) return true; // already connected
        for (auto& entry : requests) {                                    // scan existing requests
            ConnectionRequest& r = entry.second;
            bool samePair = (r.fromUserId == userIdA && r.toUserId == userIdB)
                    || (r.fromUserId == userIdB && r.toUserId == userIdA);
            if (samePair && r.status == RequestStatus::PENDING) return true; // a pending request already exists
        }
        return false; // no existing relationship or pending request
    }

public:
    NetworkService(shared_ptr<FeedRankingStrategy> strategy) : rankingStrategy(strategy) {}

    void addUser(User user) { users.insert({user.userId, user}); posts[user.userId] = {}; } // register a user
    void addObserver(shared_ptr<NetworkObserver> observer) { observers.push_back(observer); } // register a listener
    void addPost(Post post) { posts[post.authorId].push_back(post); } // record a post

    ConnectionRequest sendConnectionRequest(string fromUserId, string toUserId, ConnectionRequestFactory& factory) {
        if (alreadyRelated(fromUserId, toUserId)) {                          // already connected or already pending
            for (auto& obs : observers) obs->onDuplicateRequestRejected(fromUserId, toUserId); // notify
            throw DuplicateConnectionException("A request or connection already exists between " + fromUserId + " and " + toUserId);
        }
        ConnectionRequest request = factory.createRequest(fromUserId, toUserId); // build request
        requests.insert({request.requestId, request});                            // store it
        for (auto& obs : observers) obs->onConnectionRequestSent(requests.at(request.requestId)); // notify
        return requests.at(request.requestId); // hand back to caller
    }

    void respondToRequest(string requestId, bool accept) {
        auto it = requests.find(requestId);                                   // look up request
        if (it == requests.end()) throw InvalidRequestException("Unknown request: " + requestId);
        ConnectionRequest& request = it->second;
        if (request.status != RequestStatus::PENDING) {                         // already resolved
            throw RequestAlreadyRespondedException("Request " + requestId + " was already responded to");
        }
        if (accept) {                                                             // recipient accepts
            request.status = RequestStatus::ACCEPTED;                              // mark accepted
            users.at(request.fromUserId).connections.insert(request.toUserId);       // edge, sender side
            users.at(request.toUserId).connections.insert(request.fromUserId);        // edge, recipient side
            for (auto& obs : observers) obs->onConnectionAccepted(request);            // notify
        } else {                                                                    // recipient rejects
            request.status = RequestStatus::REJECTED;                                // mark rejected, no edge
            for (auto& obs : observers) obs->onConnectionRejected(request);            // notify
        }
    }

    int getConnectionDegree(string userIdA, string userIdB) {
        if (userIdA == userIdB) return 0;                                    // same user, degree zero
        set<string> visited;                                                    // nodes already explored
        queue<string> q;                                                          // BFS frontier
        map<string, int> depth;                                                    // distance from userIdA
        q.push(userIdA);                                                             // start BFS here
        visited.insert(userIdA);
        depth[userIdA] = 0;
        while (!q.empty()) {                                                          // explore level by level
            string current = q.front();                                                // next node
            q.pop();
            int currentDepth = depth[current];                                           // its distance
            if (currentDepth >= 3) continue;                                               // do not expand past the cap
            for (auto& neighbor : users.at(current).connections) {                           // scan its connections
                if (neighbor == userIdB) return currentDepth + 1;                              // found the target
                if (!visited.count(neighbor)) {                                                  // first time seeing it
                    visited.insert(neighbor);
                    depth[neighbor] = currentDepth + 1;
                    q.push(neighbor);
                }
            }
        }
        return 4; // not found within 3 hops: reported as "beyond 3rd degree"
    }

    vector<Post> generateFeed(string userId) {
        vector<Post> candidates;                                              // gathered posts
        for (auto& connectionId : users.at(userId).connections) {               // scan direct connections only
            for (auto& post : posts[connectionId]) candidates.push_back(post);    // include all their posts
        }
        return rankingStrategy->rank(candidates); // delegate ordering to the strategy
    }
};

int main() {
    NetworkService service(make_shared<RecencyFeedRankingStrategy>());
    service.addObserver(make_shared<ConsoleNetworkObserver>());
    ConnectionRequestFactory factory;
    vector<string> names = {"Alice", "Bob", "Carol", "Dave", "Erin"};
    for (auto& name : names) {
        service.addUser(User(name, name));
    }

    ConnectionRequest r1 = service.sendConnectionRequest("Alice", "Bob", factory);
    service.respondToRequest(r1.requestId, true);
    ConnectionRequest r2 = service.sendConnectionRequest("Bob", "Carol", factory);
    service.respondToRequest(r2.requestId, true);
    ConnectionRequest r3 = service.sendConnectionRequest("Carol", "Dave", factory);
    service.respondToRequest(r3.requestId, true);
    ConnectionRequest r4 = service.sendConnectionRequest("Alice", "Erin", factory);
    service.respondToRequest(r4.requestId, false);
    service.sendConnectionRequest("Dave", "Erin", factory);

    try {
        service.sendConnectionRequest("Bob", "Alice", factory);
    } catch (DuplicateConnectionException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }
    try {
        service.sendConnectionRequest("Erin", "Dave", factory);
    } catch (DuplicateConnectionException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }
    try {
        service.respondToRequest(r4.requestId, true);
    } catch (RequestAlreadyRespondedException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }
    try {
        service.respondToRequest("REQ-99", true);
    } catch (InvalidRequestException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    for (auto& other : names) {
        cout << "Degree Alice-" << other << ": " << service.getConnectionDegree("Alice", other) << endl;
    }

    service.addPost(Post("P1", "Bob", "Hello World", 10));
    service.addPost(Post("P2", "Bob", "Second post", 20));
    service.addPost(Post("P3", "Carol", "Carol's post", 30));

    for (auto& post : service.generateFeed("Alice")) {
        cout << "Alice feed: " << post.content << " at " << post.timestamp << endl;
    }
    for (auto& post : service.generateFeed("Dave")) {
        cout << "Dave feed: " << post.content << " at " << post.timestamp << endl;
    }
    cout << "Erin feed size: " << service.generateFeed("Erin").size() << endl;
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
        NetworkService service = new NetworkService(new RecencyFeedRankingStrategy());
        service.AddObserver(new ConsoleNetworkObserver());
        ConnectionRequestFactory factory = new ConnectionRequestFactory();
        string[] names = new string[] { "Alice", "Bob", "Carol", "Dave", "Erin" };
        foreach (string name in names)
        {
            service.AddUser(new User(name, name));
        }

        ConnectionRequest r1 = service.SendConnectionRequest("Alice", "Bob", factory);
        service.RespondToRequest(r1.RequestId, true);
        ConnectionRequest r2 = service.SendConnectionRequest("Bob", "Carol", factory);
        service.RespondToRequest(r2.RequestId, true);
        ConnectionRequest r3 = service.SendConnectionRequest("Carol", "Dave", factory);
        service.RespondToRequest(r3.RequestId, true);
        ConnectionRequest r4 = service.SendConnectionRequest("Alice", "Erin", factory);
        service.RespondToRequest(r4.RequestId, false);
        service.SendConnectionRequest("Dave", "Erin", factory);

        try
        {
            service.SendConnectionRequest("Bob", "Alice", factory);
        }
        catch (DuplicateConnectionException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
        try
        {
            service.SendConnectionRequest("Erin", "Dave", factory);
        }
        catch (DuplicateConnectionException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
        try
        {
            service.RespondToRequest(r4.RequestId, true);
        }
        catch (RequestAlreadyRespondedException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }
        try
        {
            service.RespondToRequest("REQ-99", true);
        }
        catch (InvalidRequestException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        foreach (string other in names)
        {
            Console.WriteLine("Degree Alice-" + other + ": " + service.GetConnectionDegree("Alice", other));
        }

        service.AddPost(new Post("P1", "Bob", "Hello World", 10));
        service.AddPost(new Post("P2", "Bob", "Second post", 20));
        service.AddPost(new Post("P3", "Carol", "Carol's post", 30));

        foreach (Post post in service.GenerateFeed("Alice"))
        {
            Console.WriteLine("Alice feed: " + post.Content + " at " + post.Timestamp);
        }
        foreach (Post post in service.GenerateFeed("Dave"))
        {
            Console.WriteLine("Dave feed: " + post.Content + " at " + post.Timestamp);
        }
        Console.WriteLine("Erin feed size: " + service.GenerateFeed("Erin").Count);
    }
}

class DuplicateConnectionException : Exception
{
    public DuplicateConnectionException(string msg) : base(msg) { }
}

class InvalidRequestException : Exception
{
    public InvalidRequestException(string msg) : base(msg) { }
}

class RequestAlreadyRespondedException : Exception
{
    public RequestAlreadyRespondedException(string msg) : base(msg) { }
}

class NetworkService
{
    private readonly object sync = new object();
    private readonly Dictionary<string, User> users = new Dictionary<string, User>();
    private readonly Dictionary<string, ConnectionRequest> requests = new Dictionary<string, ConnectionRequest>();
    private readonly Dictionary<string, List<Post>> posts = new Dictionary<string, List<Post>>();
    private readonly FeedRankingStrategy rankingStrategy;
    private readonly List<NetworkObserver> observers = new List<NetworkObserver>();

    public NetworkService(FeedRankingStrategy rankingStrategy)
    {
        this.rankingStrategy = rankingStrategy;
    }

    public void AddUser(User user)
    {
        users[user.UserId] = user;
        posts[user.UserId] = new List<Post>();
    }

    public void AddObserver(NetworkObserver observer) { observers.Add(observer); }

    public void AddPost(Post post) { posts[post.AuthorId].Add(post); }

    private bool AlreadyRelated(string userIdA, string userIdB)
    {
        if (users[userIdA].Connections.Contains(userIdB)) return true;
        foreach (ConnectionRequest r in requests.Values)
        {
            bool samePair = (r.FromUserId == userIdA && r.ToUserId == userIdB)
                    || (r.FromUserId == userIdB && r.ToUserId == userIdA);
            if (samePair && r.Status == RequestStatus.PENDING) return true;
        }
        return false;
    }

    public ConnectionRequest SendConnectionRequest(string fromUserId, string toUserId, ConnectionRequestFactory factory)
    {
        lock (sync)
        {
            if (AlreadyRelated(fromUserId, toUserId))
            {
                foreach (NetworkObserver obs in observers) obs.OnDuplicateRequestRejected(fromUserId, toUserId);
                throw new DuplicateConnectionException("A request or connection already exists between " + fromUserId + " and " + toUserId);
            }
            ConnectionRequest request = factory.CreateRequest(fromUserId, toUserId);
            requests[request.RequestId] = request;
            foreach (NetworkObserver obs in observers) obs.OnConnectionRequestSent(request);
            return request;
        }
    }

    public void RespondToRequest(string requestId, bool accept)
    {
        lock (sync)
        {
            ConnectionRequest request;
            if (!requests.TryGetValue(requestId, out request)) throw new InvalidRequestException("Unknown request: " + requestId);
            if (request.Status != RequestStatus.PENDING)
            {
                throw new RequestAlreadyRespondedException("Request " + requestId + " was already responded to");
            }
            if (accept)
            {
                request.Status = RequestStatus.ACCEPTED;
                users[request.FromUserId].Connections.Add(request.ToUserId);
                users[request.ToUserId].Connections.Add(request.FromUserId);
                foreach (NetworkObserver obs in observers) obs.OnConnectionAccepted(request);
            }
            else
            {
                request.Status = RequestStatus.REJECTED;
                foreach (NetworkObserver obs in observers) obs.OnConnectionRejected(request);
            }
        }
    }

    public int GetConnectionDegree(string userIdA, string userIdB)
    {
        if (userIdA == userIdB) return 0;
        HashSet<string> visited = new HashSet<string>();
        Queue<string> queue = new Queue<string>();
        Dictionary<string, int> depth = new Dictionary<string, int>();
        queue.Enqueue(userIdA);
        visited.Add(userIdA);
        depth[userIdA] = 0;
        while (queue.Count > 0)
        {
            string current = queue.Dequeue();
            int currentDepth = depth[current];
            if (currentDepth >= 3) continue;
            foreach (string neighbor in users[current].Connections)
            {
                if (neighbor == userIdB) return currentDepth + 1;
                if (!visited.Contains(neighbor))
                {
                    visited.Add(neighbor);
                    depth[neighbor] = currentDepth + 1;
                    queue.Enqueue(neighbor);
                }
            }
        }
        return 4;
    }

    public List<Post> GenerateFeed(string userId)
    {
        List<Post> candidates = new List<Post>();
        foreach (string connectionId in users[userId].Connections)
        {
            candidates.AddRange(posts[connectionId]);
        }
        return rankingStrategy.Rank(candidates);
    }
}

enum RequestStatus
{
    PENDING,
    ACCEPTED,
    REJECTED
}

class User
{
    private readonly string userId;
    private readonly string name;
    private readonly HashSet<string> connections = new HashSet<string>();

    public User(string userId, string name)
    {
        this.userId = userId;
        this.name = name;
    }

    public string UserId { get { return userId; } }
    public string Name { get { return name; } }
    public HashSet<string> Connections { get { return connections; } }
}

class ConnectionRequest
{
    private readonly string requestId;
    private readonly string fromUserId;
    private readonly string toUserId;
    private RequestStatus status;

    public ConnectionRequest(string requestId, string fromUserId, string toUserId)
    {
        this.requestId = requestId;
        this.fromUserId = fromUserId;
        this.toUserId = toUserId;
        this.status = RequestStatus.PENDING;
    }

    public string RequestId { get { return requestId; } }
    public string FromUserId { get { return fromUserId; } }
    public string ToUserId { get { return toUserId; } }
    public RequestStatus Status
    {
        get { return status; }
        set { status = value; }
    }
}

class ConnectionRequestFactory
{
    private int counter = 0;

    public ConnectionRequest CreateRequest(string fromUserId, string toUserId)
    {
        counter++;
        return new ConnectionRequest("REQ-" + counter, fromUserId, toUserId);
    }
}

class Post
{
    private readonly string postId;
    private readonly string authorId;
    private readonly string content;
    private readonly int timestamp;

    public Post(string postId, string authorId, string content, int timestamp)
    {
        this.postId = postId;
        this.authorId = authorId;
        this.content = content;
        this.timestamp = timestamp;
    }

    public string PostId { get { return postId; } }
    public string AuthorId { get { return authorId; } }
    public string Content { get { return content; } }
    public int Timestamp { get { return timestamp; } }
}

interface FeedRankingStrategy
{
    List<Post> Rank(List<Post> candidatePosts);
}

class RecencyFeedRankingStrategy : FeedRankingStrategy
{
    public List<Post> Rank(List<Post> candidatePosts)
    {
        List<Post> sorted = new List<Post>(candidatePosts);
        sorted.Sort((a, b) => b.Timestamp - a.Timestamp);
        return sorted;
    }
}

interface NetworkObserver
{
    void OnConnectionRequestSent(ConnectionRequest request);
    void OnConnectionAccepted(ConnectionRequest request);
    void OnConnectionRejected(ConnectionRequest request);
    void OnDuplicateRequestRejected(string fromUserId, string toUserId);
}

class ConsoleNetworkObserver : NetworkObserver
{
    public void OnConnectionRequestSent(ConnectionRequest request)
    {
        Console.WriteLine("Request " + request.RequestId + " sent from " + request.FromUserId + " to " + request.ToUserId);
    }

    public void OnConnectionAccepted(ConnectionRequest request)
    {
        Console.WriteLine("Request " + request.RequestId + " accepted, " + request.FromUserId + " and " + request.ToUserId + " are now connected");
    }

    public void OnConnectionRejected(ConnectionRequest request)
    {
        Console.WriteLine("Request " + request.RequestId + " rejected");
    }

    public void OnDuplicateRequestRejected(string fromUserId, string toUserId)
    {
        Console.WriteLine("Duplicate request rejected between " + fromUserId + " and " + toUserId);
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

type DuplicateConnectionError struct{ msg string }

func (e *DuplicateConnectionError) Error() string { return e.msg }

type InvalidRequestError struct{ msg string }

func (e *InvalidRequestError) Error() string { return e.msg }

type RequestAlreadyRespondedError struct{ msg string }

func (e *RequestAlreadyRespondedError) Error() string { return e.msg }

type NetworkService struct {
	mu              sync.Mutex
	users           map[string]*User
	requests        map[string]*ConnectionRequest
	posts           map[string][]*Post
	rankingStrategy FeedRankingStrategy
	observers       []NetworkObserver
}

func NewNetworkService(rankingStrategy FeedRankingStrategy) *NetworkService {
	return &NetworkService{
		users:           make(map[string]*User),
		requests:        make(map[string]*ConnectionRequest),
		posts:           make(map[string][]*Post),
		rankingStrategy: rankingStrategy,
	}
}

func (s *NetworkService) AddUser(user *User) {
	s.users[user.UserID()] = user
	s.posts[user.UserID()] = []*Post{}
}

func (s *NetworkService) AddObserver(observer NetworkObserver) {
	s.observers = append(s.observers, observer)
}

func (s *NetworkService) AddPost(post *Post) {
	s.posts[post.AuthorID()] = append(s.posts[post.AuthorID()], post)
}

func (s *NetworkService) alreadyRelated(userIDA, userIDB string) bool {
	if s.users[userIDA].Connections()[userIDB] {
		return true
	}
	for _, r := range s.requests {
		samePair := (r.FromUserID() == userIDA && r.ToUserID() == userIDB) ||
			(r.FromUserID() == userIDB && r.ToUserID() == userIDA)
		if samePair && r.Status() == Pending {
			return true
		}
	}
	return false
}

func (s *NetworkService) SendConnectionRequest(fromUserID, toUserID string, factory *ConnectionRequestFactory) (*ConnectionRequest, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.alreadyRelated(fromUserID, toUserID) {
		for _, obs := range s.observers {
			obs.OnDuplicateRequestRejected(fromUserID, toUserID)
		}
		return nil, &DuplicateConnectionError{"A request or connection already exists between " + fromUserID + " and " + toUserID}
	}
	request := factory.CreateRequest(fromUserID, toUserID)
	s.requests[request.RequestID()] = request
	for _, obs := range s.observers {
		obs.OnConnectionRequestSent(request)
	}
	return request, nil
}

func (s *NetworkService) RespondToRequest(requestID string, accept bool) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	request, ok := s.requests[requestID]
	if !ok {
		return &InvalidRequestError{"Unknown request: " + requestID}
	}
	if request.Status() != Pending {
		return &RequestAlreadyRespondedError{"Request " + requestID + " was already responded to"}
	}
	if accept {
		request.SetStatus(Accepted)
		s.users[request.FromUserID()].Connections()[request.ToUserID()] = true
		s.users[request.ToUserID()].Connections()[request.FromUserID()] = true
		for _, obs := range s.observers {
			obs.OnConnectionAccepted(request)
		}
	} else {
		request.SetStatus(Rejected)
		for _, obs := range s.observers {
			obs.OnConnectionRejected(request)
		}
	}
	return nil
}

func (s *NetworkService) GetConnectionDegree(userIDA, userIDB string) int {
	if userIDA == userIDB {
		return 0
	}
	visited := map[string]bool{userIDA: true}
	queue := []string{userIDA}
	depth := map[string]int{userIDA: 0}
	for head := 0; head < len(queue); head++ {
		current := queue[head]
		currentDepth := depth[current]
		if currentDepth >= 3 {
			continue
		}
		for neighbor := range s.users[current].Connections() {
			if neighbor == userIDB {
				return currentDepth + 1
			}
			if !visited[neighbor] {
				visited[neighbor] = true
				depth[neighbor] = currentDepth + 1
				queue = append(queue, neighbor)
			}
		}
	}
	return 4
}

func (s *NetworkService) GenerateFeed(userID string) []*Post {
	candidates := []*Post{}
	for connectionID := range s.users[userID].Connections() {
		candidates = append(candidates, s.posts[connectionID]...)
	}
	return s.rankingStrategy.Rank(candidates)
}

type RequestStatus int

const (
	Pending RequestStatus = iota
	Accepted
	Rejected
)

func (s RequestStatus) String() string {
	switch s {
	case Pending:
		return "PENDING"
	case Accepted:
		return "ACCEPTED"
	case Rejected:
		return "REJECTED"
	}
	return "UNKNOWN"
}

type User struct {
	userID      string
	name        string
	connections map[string]bool
}

func NewUser(userID, name string) *User {
	return &User{userID: userID, name: name, connections: make(map[string]bool)}
}

func (u *User) UserID() string               { return u.userID }
func (u *User) Name() string                 { return u.name }
func (u *User) Connections() map[string]bool { return u.connections }

type ConnectionRequest struct {
	requestID  string
	fromUserID string
	toUserID   string
	status     RequestStatus
}

func NewConnectionRequest(requestID, fromUserID, toUserID string) *ConnectionRequest {
	return &ConnectionRequest{requestID: requestID, fromUserID: fromUserID, toUserID: toUserID, status: Pending}
}

func (r *ConnectionRequest) RequestID() string              { return r.requestID }
func (r *ConnectionRequest) FromUserID() string             { return r.fromUserID }
func (r *ConnectionRequest) ToUserID() string               { return r.toUserID }
func (r *ConnectionRequest) Status() RequestStatus          { return r.status }
func (r *ConnectionRequest) SetStatus(status RequestStatus) { r.status = status }

type ConnectionRequestFactory struct {
	counter int
}

func (f *ConnectionRequestFactory) CreateRequest(fromUserID, toUserID string) *ConnectionRequest {
	f.counter++
	return NewConnectionRequest(fmt.Sprintf("REQ-%d", f.counter), fromUserID, toUserID)
}

type Post struct {
	postID    string
	authorID  string
	content   string
	timestamp int
}

func NewPost(postID, authorID, content string, timestamp int) *Post {
	return &Post{postID: postID, authorID: authorID, content: content, timestamp: timestamp}
}

func (p *Post) PostID() string   { return p.postID }
func (p *Post) AuthorID() string { return p.authorID }
func (p *Post) Content() string  { return p.content }
func (p *Post) Timestamp() int   { return p.timestamp }

type FeedRankingStrategy interface {
	Rank(candidatePosts []*Post) []*Post
}

type RecencyFeedRankingStrategy struct{}

func (RecencyFeedRankingStrategy) Rank(candidatePosts []*Post) []*Post {
	sorted := make([]*Post, len(candidatePosts))
	copy(sorted, candidatePosts)
	sort.Slice(sorted, func(i, j int) bool { return sorted[i].Timestamp() > sorted[j].Timestamp() })
	return sorted
}

type NetworkObserver interface {
	OnConnectionRequestSent(request *ConnectionRequest)
	OnConnectionAccepted(request *ConnectionRequest)
	OnConnectionRejected(request *ConnectionRequest)
	OnDuplicateRequestRejected(fromUserID, toUserID string)
}

type ConsoleNetworkObserver struct{}

func (ConsoleNetworkObserver) OnConnectionRequestSent(request *ConnectionRequest) {
	fmt.Println("Request " + request.RequestID() + " sent from " + request.FromUserID() + " to " + request.ToUserID())
}

func (ConsoleNetworkObserver) OnConnectionAccepted(request *ConnectionRequest) {
	fmt.Println("Request " + request.RequestID() + " accepted, " + request.FromUserID() + " and " + request.ToUserID() + " are now connected")
}

func (ConsoleNetworkObserver) OnConnectionRejected(request *ConnectionRequest) {
	fmt.Println("Request " + request.RequestID() + " rejected")
}

func (ConsoleNetworkObserver) OnDuplicateRequestRejected(fromUserID, toUserID string) {
	fmt.Println("Duplicate request rejected between " + fromUserID + " and " + toUserID)
}

func main() {
	service := NewNetworkService(RecencyFeedRankingStrategy{})
	service.AddObserver(ConsoleNetworkObserver{})
	factory := &ConnectionRequestFactory{}
	names := []string{"Alice", "Bob", "Carol", "Dave", "Erin"}
	for _, name := range names {
		service.AddUser(NewUser(name, name))
	}

	r1, _ := service.SendConnectionRequest("Alice", "Bob", factory)
	service.RespondToRequest(r1.RequestID(), true)
	r2, _ := service.SendConnectionRequest("Bob", "Carol", factory)
	service.RespondToRequest(r2.RequestID(), true)
	r3, _ := service.SendConnectionRequest("Carol", "Dave", factory)
	service.RespondToRequest(r3.RequestID(), true)
	r4, _ := service.SendConnectionRequest("Alice", "Erin", factory)
	service.RespondToRequest(r4.RequestID(), false)
	service.SendConnectionRequest("Dave", "Erin", factory)

	if _, err := service.SendConnectionRequest("Bob", "Alice", factory); err != nil {
		if _, ok := err.(*DuplicateConnectionError); ok {
			fmt.Println("Caught expected: " + err.Error())
		}
	}
	if _, err := service.SendConnectionRequest("Erin", "Dave", factory); err != nil {
		if _, ok := err.(*DuplicateConnectionError); ok {
			fmt.Println("Caught expected: " + err.Error())
		}
	}
	if err := service.RespondToRequest(r4.RequestID(), true); err != nil {
		if _, ok := err.(*RequestAlreadyRespondedError); ok {
			fmt.Println("Caught expected: " + err.Error())
		}
	}
	if err := service.RespondToRequest("REQ-99", true); err != nil {
		if _, ok := err.(*InvalidRequestError); ok {
			fmt.Println("Caught expected: " + err.Error())
		}
	}

	for _, other := range names {
		fmt.Printf("Degree Alice-%s: %d\n", other, service.GetConnectionDegree("Alice", other))
	}

	service.AddPost(NewPost("P1", "Bob", "Hello World", 10))
	service.AddPost(NewPost("P2", "Bob", "Second post", 20))
	service.AddPost(NewPost("P3", "Carol", "Carol's post", 30))

	for _, post := range service.GenerateFeed("Alice") {
		fmt.Printf("Alice feed: %s at %d\n", post.Content(), post.Timestamp())
	}
	for _, post := range service.GenerateFeed("Dave") {
		fmt.Printf("Dave feed: %s at %d\n", post.Content(), post.Timestamp())
	}
	fmt.Printf("Erin feed size: %d\n", len(service.GenerateFeed("Erin")))
}

```

Complete, self-contained, directly runnable file (every class above combined into one file per language, exactly as you would actually copy, compile and run it), demonstrating an accepted connection, a rejected duplicate request, a BFS-based degree-2 lookup, and a feed limited to 1st-degree connections:

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        NetworkService service = new NetworkService(new RecencyFeedRankingStrategy());
        service.addObserver(new ConsoleNetworkObserver());
        ConnectionRequestFactory factory = new ConnectionRequestFactory();

        service.addUser(new User("Alice", "Alice"));
        service.addUser(new User("Bob", "Bob"));
        service.addUser(new User("Carol", "Carol"));
        service.addUser(new User("Dave", "Dave"));

        ConnectionRequest r1 = service.sendConnectionRequest("Alice", "Bob", factory);
        service.respondToRequest(r1.getRequestId(), true);

        ConnectionRequest r2 = service.sendConnectionRequest("Bob", "Carol", factory);
        service.respondToRequest(r2.getRequestId(), true);

        try {
            service.sendConnectionRequest("Alice", "Bob", factory);
        } catch (DuplicateConnectionException e) {
            System.out.println("Caught expected: " + e.getMessage());
        }

        System.out.println("Degree Alice-Bob: " + service.getConnectionDegree("Alice", "Bob"));
        System.out.println("Degree Alice-Carol: " + service.getConnectionDegree("Alice", "Carol"));
        System.out.println("Degree Alice-Dave: " + service.getConnectionDegree("Alice", "Dave"));

        service.addPost(new Post("P1", "Bob", "Hello World", 10));
        service.addPost(new Post("P2", "Bob", "Second post", 20));
        service.addPost(new Post("P3", "Carol", "Carol's post", 30));

        List<Post> feed = service.generateFeed("Alice");
        for (Post post : feed) {
            System.out.println("Feed item: " + post.getContent() + " at " + post.getTimestamp());
        }
    }
}

enum RequestStatus { PENDING, ACCEPTED, REJECTED }

class User {
    private final String userId;
    private final String name;
    private final Set<String> connections = new HashSet<>();

    public User(String userId, String name) {
        this.userId = userId;
        this.name = name;
    }

    public String getUserId() { return userId; }
    public String getName() { return name; }
    public Set<String> getConnections() { return connections; }
}

class ConnectionRequest {
    private final String requestId;
    private final String fromUserId;
    private final String toUserId;
    private RequestStatus status;

    public ConnectionRequest(String requestId, String fromUserId, String toUserId) {
        this.requestId = requestId;
        this.fromUserId = fromUserId;
        this.toUserId = toUserId;
        this.status = RequestStatus.PENDING;
    }

    public String getRequestId() { return requestId; }
    public String getFromUserId() { return fromUserId; }
    public String getToUserId() { return toUserId; }
    public RequestStatus getStatus() { return status; }
    public void setStatus(RequestStatus status) { this.status = status; }
}

class ConnectionRequestFactory {
    private int counter = 0;

    public ConnectionRequest createRequest(String fromUserId, String toUserId) {
        counter++;
        return new ConnectionRequest("REQ-" + counter, fromUserId, toUserId);
    }
}

class Post {
    private final String postId;
    private final String authorId;
    private final String content;
    private final int timestamp;

    public Post(String postId, String authorId, String content, int timestamp) {
        this.postId = postId;
        this.authorId = authorId;
        this.content = content;
        this.timestamp = timestamp;
    }

    public String getPostId() { return postId; }
    public String getAuthorId() { return authorId; }
    public String getContent() { return content; }
    public int getTimestamp() { return timestamp; }
}

interface FeedRankingStrategy {
    List<Post> rank(List<Post> candidatePosts);
}

class RecencyFeedRankingStrategy implements FeedRankingStrategy {
    @Override
    public List<Post> rank(List<Post> candidatePosts) {
        List<Post> sorted = new ArrayList<>(candidatePosts);
        sorted.sort((a, b) -> b.getTimestamp()-a.getTimestamp());
        return sorted;
    }
}

interface NetworkObserver {
    void onConnectionRequestSent(ConnectionRequest request);
    void onConnectionAccepted(ConnectionRequest request);
    void onConnectionRejected(ConnectionRequest request);
    void onDuplicateRequestRejected(String fromUserId, String toUserId);
}

class ConsoleNetworkObserver implements NetworkObserver {
    @Override
    public void onConnectionRequestSent(ConnectionRequest request) {
        System.out.println("Request " + request.getRequestId() + " sent from " + request.getFromUserId() + " to " + request.getToUserId());
    }

    @Override
    public void onConnectionAccepted(ConnectionRequest request) {
        System.out.println("Request " + request.getRequestId() + " accepted, " + request.getFromUserId() + " and " + request.getToUserId() + " are now connected");
    }

    @Override
    public void onConnectionRejected(ConnectionRequest request) {
        System.out.println("Request " + request.getRequestId() + " rejected");
    }

    @Override
    public void onDuplicateRequestRejected(String fromUserId, String toUserId) {
        System.out.println("Duplicate request rejected between " + fromUserId + " and " + toUserId);
    }
}

class DuplicateConnectionException extends RuntimeException {
    public DuplicateConnectionException(String msg) { super(msg); }
}
class InvalidRequestException extends RuntimeException {
    public InvalidRequestException(String msg) { super(msg); }
}
class RequestAlreadyRespondedException extends RuntimeException {
    public RequestAlreadyRespondedException(String msg) { super(msg); }
}

class NetworkService {
    private final Map<String, User> users = new HashMap<>();
    private final Map<String, ConnectionRequest> requests = new HashMap<>();
    private final Map<String, List<Post>> posts = new HashMap<>();
    private final FeedRankingStrategy rankingStrategy;
    private final List<NetworkObserver> observers = new ArrayList<>();
    private int requestCounter = 0;

    public NetworkService(FeedRankingStrategy rankingStrategy) {
        this.rankingStrategy = rankingStrategy;
    }

    public void addUser(User user) { users.put(user.getUserId(), user); posts.put(user.getUserId(), new ArrayList<>()); }
    public void addObserver(NetworkObserver observer) { observers.add(observer); }
    public void addPost(Post post) { posts.get(post.getAuthorId()).add(post); }

    private boolean alreadyRelated(String userIdA, String userIdB) {
        if (users.get(userIdA).getConnections().contains(userIdB)) return true;
        for (ConnectionRequest r : requests.values()) {
            boolean samePair = (r.getFromUserId().equals(userIdA) && r.getToUserId().equals(userIdB))
                    || (r.getFromUserId().equals(userIdB) && r.getToUserId().equals(userIdA));
            if (samePair && r.getStatus() == RequestStatus.PENDING) return true;
        }
        return false;
    }

    public synchronized ConnectionRequest sendConnectionRequest(String fromUserId, String toUserId, ConnectionRequestFactory factory) {
        if (alreadyRelated(fromUserId, toUserId)) {
            for (NetworkObserver obs : observers) obs.onDuplicateRequestRejected(fromUserId, toUserId);
            throw new DuplicateConnectionException("A request or connection already exists between " + fromUserId + " and " + toUserId);
        }
        ConnectionRequest request = factory.createRequest(fromUserId, toUserId);
        requests.put(request.getRequestId(), request);
        for (NetworkObserver obs : observers) obs.onConnectionRequestSent(request);
        return request;
    }

    public synchronized void respondToRequest(String requestId, boolean accept) {
        ConnectionRequest request = requests.get(requestId);
        if (request == null) throw new InvalidRequestException("Unknown request: " + requestId);
        if (request.getStatus() != RequestStatus.PENDING) {
            throw new RequestAlreadyRespondedException("Request " + requestId + " was already responded to");
        }
        if (accept) {
            request.setStatus(RequestStatus.ACCEPTED);
            users.get(request.getFromUserId()).getConnections().add(request.getToUserId());
            users.get(request.getToUserId()).getConnections().add(request.getFromUserId());
            for (NetworkObserver obs : observers) obs.onConnectionAccepted(request);
        } else {
            request.setStatus(RequestStatus.REJECTED);
            for (NetworkObserver obs : observers) obs.onConnectionRejected(request);
        }
    }

    public int getConnectionDegree(String userIdA, String userIdB) {
        if (userIdA.equals(userIdB)) return 0;
        Set<String> visited = new HashSet<>();
        Queue<String> queue = new LinkedList<>();
        Map<String, Integer> depth = new HashMap<>();
        queue.add(userIdA);
        visited.add(userIdA);
        depth.put(userIdA, 0);
        while (!queue.isEmpty()) {
            String current = queue.poll();
            int currentDepth = depth.get(current);
            if (currentDepth >= 3) continue;
            for (String neighbor : users.get(current).getConnections()) {
                if (neighbor.equals(userIdB)) return currentDepth + 1;
                if (!visited.contains(neighbor)) {
                    visited.add(neighbor);
                    depth.put(neighbor, currentDepth + 1);
                    queue.add(neighbor);
                }
            }
        }
        return 4;
    }

    public List<Post> generateFeed(String userId) {
        List<Post> candidates = new ArrayList<>();
        for (String connectionId : users.get(userId).getConnections()) {
            candidates.addAll(posts.get(connectionId));
        }
        return rankingStrategy.rank(candidates);
    }
}
```

**python**

```python
class RequestStatus:
    PENDING = "PENDING"
    ACCEPTED = "ACCEPTED"
    REJECTED = "REJECTED"

class User:
    def __init__(self, user_id, name):
        self.user_id = user_id
        self.name = name
        self.connections = set()

class ConnectionRequest:
    def __init__(self, request_id, from_user_id, to_user_id):
        self.request_id = request_id
        self.from_user_id = from_user_id
        self.to_user_id = to_user_id
        self.status = RequestStatus.PENDING

class ConnectionRequestFactory:
    def __init__(self):
        self.counter = 0

    def create_request(self, from_user_id, to_user_id):
        self.counter += 1
        return ConnectionRequest(f"REQ-{self.counter}", from_user_id, to_user_id)

class Post:
    def __init__(self, post_id, author_id, content, timestamp):
        self.post_id = post_id
        self.author_id = author_id
        self.content = content
        self.timestamp = timestamp

class FeedRankingStrategy:
    def rank(self, candidate_posts):
        raise NotImplementedError

class RecencyFeedRankingStrategy(FeedRankingStrategy):
    def rank(self, candidate_posts):
        return sorted(candidate_posts, key=lambda post: post.timestamp, reverse=True)

class NetworkObserver:
    def on_connection_request_sent(self, request): raise NotImplementedError
    def on_connection_accepted(self, request): raise NotImplementedError
    def on_connection_rejected(self, request): raise NotImplementedError
    def on_duplicate_request_rejected(self, from_user_id, to_user_id): raise NotImplementedError

class ConsoleNetworkObserver(NetworkObserver):
    def on_connection_request_sent(self, request):
        print(f"Request {request.request_id} sent from {request.from_user_id} to {request.to_user_id}")

    def on_connection_accepted(self, request):
        print(f"Request {request.request_id} accepted, {request.from_user_id} and {request.to_user_id} are now connected")

    def on_connection_rejected(self, request):
        print(f"Request {request.request_id} rejected")

    def on_duplicate_request_rejected(self, from_user_id, to_user_id):
        print(f"Duplicate request rejected between {from_user_id} and {to_user_id}")

class DuplicateConnectionException(Exception): pass
class InvalidRequestException(Exception): pass
class RequestAlreadyRespondedException(Exception): pass

class NetworkService:
    def __init__(self, ranking_strategy):
        self.users = {}
        self.requests = {}
        self.posts = {}
        self.ranking_strategy = ranking_strategy
        self.observers = []
        self.request_counter = 0

    def add_user(self, user):
        self.users[user.user_id] = user
        self.posts[user.user_id] = []

    def add_observer(self, observer):
        self.observers.append(observer)

    def add_post(self, post):
        self.posts[post.author_id].append(post)

    def _already_related(self, user_id_a, user_id_b):
        if user_id_b in self.users[user_id_a].connections:
            return True
        for r in self.requests.values():
            same_pair = (r.from_user_id == user_id_a and r.to_user_id == user_id_b) or \
                        (r.from_user_id == user_id_b and r.to_user_id == user_id_a)
            if same_pair and r.status == RequestStatus.PENDING:
                return True
        return False

    def send_connection_request(self, from_user_id, to_user_id, factory):
        if self._already_related(from_user_id, to_user_id):
            for obs in self.observers:
                obs.on_duplicate_request_rejected(from_user_id, to_user_id)
            raise DuplicateConnectionException(f"A request or connection already exists between {from_user_id} and {to_user_id}")
        request = factory.create_request(from_user_id, to_user_id)
        self.requests[request.request_id] = request
        for obs in self.observers:
            obs.on_connection_request_sent(request)
        return request

    def respond_to_request(self, request_id, accept):
        request = self.requests.get(request_id)
        if request is None:
            raise InvalidRequestException(f"Unknown request: {request_id}")
        if request.status != RequestStatus.PENDING:
            raise RequestAlreadyRespondedException(f"Request {request_id} was already responded to")
        if accept:
            request.status = RequestStatus.ACCEPTED
            self.users[request.from_user_id].connections.add(request.to_user_id)
            self.users[request.to_user_id].connections.add(request.from_user_id)
            for obs in self.observers:
                obs.on_connection_accepted(request)
        else:
            request.status = RequestStatus.REJECTED
            for obs in self.observers:
                obs.on_connection_rejected(request)

    def get_connection_degree(self, user_id_a, user_id_b):
        if user_id_a == user_id_b:
            return 0
        visited = {user_id_a}
        queue = [user_id_a]
        depth = {user_id_a: 0}
        head = 0
        while head < len(queue):
            current = queue[head]
            head += 1
            current_depth = depth[current]
            if current_depth >= 3:
                continue
            for neighbor in self.users[current].connections:
                if neighbor == user_id_b:
                    return current_depth + 1
                if neighbor not in visited:
                    visited.add(neighbor)
                    depth[neighbor] = current_depth + 1
                    queue.append(neighbor)
        return 4

    def generate_feed(self, user_id):
        candidates = []
        for connection_id in self.users[user_id].connections:
            candidates.extend(self.posts[connection_id])
        return self.ranking_strategy.rank(candidates)

def main():
    service = NetworkService(RecencyFeedRankingStrategy())
    service.add_observer(ConsoleNetworkObserver())
    factory = ConnectionRequestFactory()

    service.add_user(User("Alice", "Alice"))
    service.add_user(User("Bob", "Bob"))
    service.add_user(User("Carol", "Carol"))
    service.add_user(User("Dave", "Dave"))

    r1 = service.send_connection_request("Alice", "Bob", factory)
    service.respond_to_request(r1.request_id, True)

    r2 = service.send_connection_request("Bob", "Carol", factory)
    service.respond_to_request(r2.request_id, True)

    try:
        service.send_connection_request("Alice", "Bob", factory)
    except DuplicateConnectionException as e:
        print(f"Caught expected: {e}")

    print(f"Degree Alice-Bob: {service.get_connection_degree('Alice', 'Bob')}")
    print(f"Degree Alice-Carol: {service.get_connection_degree('Alice', 'Carol')}")
    print(f"Degree Alice-Dave: {service.get_connection_degree('Alice', 'Dave')}")

    service.add_post(Post("P1", "Bob", "Hello World", 10))
    service.add_post(Post("P2", "Bob", "Second post", 20))
    service.add_post(Post("P3", "Carol", "Carol's post", 30))

    feed = service.generate_feed("Alice")
    for post in feed:
        print(f"Feed item: {post.content} at {post.timestamp}")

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
#include <queue>
#include <memory>
#include <algorithm>
#include <stdexcept>
using namespace std;

enum class RequestStatus { PENDING, ACCEPTED, REJECTED };

class User {
public:
    string userId;
    string name;
    set<string> connections;

    User() {}
    User(string id, string n) : userId(id), name(n) {}
};

class ConnectionRequest {
public:
    string requestId;
    string fromUserId;
    string toUserId;
    RequestStatus status;

    ConnectionRequest() {}
    ConnectionRequest(string id, string from, string to)
        : requestId(id), fromUserId(from), toUserId(to), status(RequestStatus::PENDING) {}
};

class ConnectionRequestFactory {
    int counter = 0;

public:
    ConnectionRequest createRequest(string fromUserId, string toUserId) {
        counter++;
        return ConnectionRequest("REQ-" + to_string(counter), fromUserId, toUserId);
    }
};

class Post {
public:
    string postId;
    string authorId;
    string content;
    int timestamp;

    Post() {}
    Post(string id, string author, string c, int ts) : postId(id), authorId(author), content(c), timestamp(ts) {}
};

class FeedRankingStrategy {
public:
    virtual vector<Post> rank(vector<Post> candidatePosts) = 0;
    virtual ~FeedRankingStrategy() {}
};

class RecencyFeedRankingStrategy : public FeedRankingStrategy {
public:
    vector<Post> rank(vector<Post> candidatePosts) override {
        vector<Post> sorted = candidatePosts;
        std::sort(sorted.begin(), sorted.end(), [](const Post& a, const Post& b) {
            return a.timestamp > b.timestamp;
        });
        return sorted;
    }
};

class NetworkObserver {
public:
    virtual void onConnectionRequestSent(const ConnectionRequest& request) = 0;
    virtual void onConnectionAccepted(const ConnectionRequest& request) = 0;
    virtual void onConnectionRejected(const ConnectionRequest& request) = 0;
    virtual void onDuplicateRequestRejected(const string& fromUserId, const string& toUserId) = 0;
    virtual ~NetworkObserver() {}
};

class ConsoleNetworkObserver : public NetworkObserver {
public:
    void onConnectionRequestSent(const ConnectionRequest& request) override {
        cout << "Request " << request.requestId << " sent from " << request.fromUserId << " to " << request.toUserId << endl;
    }
    void onConnectionAccepted(const ConnectionRequest& request) override {
        cout << "Request " << request.requestId << " accepted, " << request.fromUserId << " and " << request.toUserId << " are now connected" << endl;
    }
    void onConnectionRejected(const ConnectionRequest& request) override {
        cout << "Request " << request.requestId << " rejected" << endl;
    }
    void onDuplicateRequestRejected(const string& fromUserId, const string& toUserId) override {
        cout << "Duplicate request rejected between " << fromUserId << " and " << toUserId << endl;
    }
};

class DuplicateConnectionException : public runtime_error {
public: DuplicateConnectionException(const string& msg) : runtime_error(msg) {}
};
class InvalidRequestException : public runtime_error {
public: InvalidRequestException(const string& msg) : runtime_error(msg) {}
};
class RequestAlreadyRespondedException : public runtime_error {
public: RequestAlreadyRespondedException(const string& msg) : runtime_error(msg) {}
};

class NetworkService {
    map<string, User> users;
    map<string, ConnectionRequest> requests;
    map<string, vector<Post>> posts;
    shared_ptr<FeedRankingStrategy> rankingStrategy;
    vector<shared_ptr<NetworkObserver>> observers;
    int requestCounter = 0;

    bool alreadyRelated(string userIdA, string userIdB) {
        if (users.at(userIdA).connections.count(userIdB)) return true;
        for (auto& entry : requests) {
            ConnectionRequest& r = entry.second;
            bool samePair = (r.fromUserId == userIdA && r.toUserId == userIdB)
                    || (r.fromUserId == userIdB && r.toUserId == userIdA);
            if (samePair && r.status == RequestStatus::PENDING) return true;
        }
        return false;
    }

public:
    NetworkService(shared_ptr<FeedRankingStrategy> strategy) : rankingStrategy(strategy) {}

    void addUser(User user) { users.insert({user.userId, user}); posts[user.userId] = {}; }
    void addObserver(shared_ptr<NetworkObserver> observer) { observers.push_back(observer); }
    void addPost(Post post) { posts[post.authorId].push_back(post); }

    ConnectionRequest sendConnectionRequest(string fromUserId, string toUserId, ConnectionRequestFactory& factory) {
        if (alreadyRelated(fromUserId, toUserId)) {
            for (auto& obs : observers) obs->onDuplicateRequestRejected(fromUserId, toUserId);
            throw DuplicateConnectionException("A request or connection already exists between " + fromUserId + " and " + toUserId);
        }
        ConnectionRequest request = factory.createRequest(fromUserId, toUserId);
        requests.insert({request.requestId, request});
        for (auto& obs : observers) obs->onConnectionRequestSent(requests.at(request.requestId));
        return requests.at(request.requestId);
    }

    void respondToRequest(string requestId, bool accept) {
        auto it = requests.find(requestId);
        if (it == requests.end()) throw InvalidRequestException("Unknown request: " + requestId);
        ConnectionRequest& request = it->second;
        if (request.status != RequestStatus::PENDING) {
            throw RequestAlreadyRespondedException("Request " + requestId + " was already responded to");
        }
        if (accept) {
            request.status = RequestStatus::ACCEPTED;
            users.at(request.fromUserId).connections.insert(request.toUserId);
            users.at(request.toUserId).connections.insert(request.fromUserId);
            for (auto& obs : observers) obs->onConnectionAccepted(request);
        } else {
            request.status = RequestStatus::REJECTED;
            for (auto& obs : observers) obs->onConnectionRejected(request);
        }
    }

    int getConnectionDegree(string userIdA, string userIdB) {
        if (userIdA == userIdB) return 0;
        set<string> visited;
        queue<string> q;
        map<string, int> depth;
        q.push(userIdA);
        visited.insert(userIdA);
        depth[userIdA] = 0;
        while (!q.empty()) {
            string current = q.front();
            q.pop();
            int currentDepth = depth[current];
            if (currentDepth >= 3) continue;
            for (auto& neighbor : users.at(current).connections) {
                if (neighbor == userIdB) return currentDepth + 1;
                if (!visited.count(neighbor)) {
                    visited.insert(neighbor);
                    depth[neighbor] = currentDepth + 1;
                    q.push(neighbor);
                }
            }
        }
        return 4;
    }

    vector<Post> generateFeed(string userId) {
        vector<Post> candidates;
        for (auto& connectionId : users.at(userId).connections) {
            for (auto& post : posts[connectionId]) candidates.push_back(post);
        }
        return rankingStrategy->rank(candidates);
    }
};

int main() {
    auto service = NetworkService(make_shared<RecencyFeedRankingStrategy>());
    service.addObserver(make_shared<ConsoleNetworkObserver>());
    ConnectionRequestFactory factory;

    service.addUser(User("Alice", "Alice"));
    service.addUser(User("Bob", "Bob"));
    service.addUser(User("Carol", "Carol"));
    service.addUser(User("Dave", "Dave"));

    ConnectionRequest r1 = service.sendConnectionRequest("Alice", "Bob", factory);
    service.respondToRequest(r1.requestId, true);

    ConnectionRequest r2 = service.sendConnectionRequest("Bob", "Carol", factory);
    service.respondToRequest(r2.requestId, true);

    try {
        service.sendConnectionRequest("Alice", "Bob", factory);
    } catch (DuplicateConnectionException& e) {
        cout << "Caught expected: " << e.what() << endl;
    }

    cout << "Degree Alice-Bob: " << service.getConnectionDegree("Alice", "Bob") << endl;
    cout << "Degree Alice-Carol: " << service.getConnectionDegree("Alice", "Carol") << endl;
    cout << "Degree Alice-Dave: " << service.getConnectionDegree("Alice", "Dave") << endl;

    service.addPost(Post("P1", "Bob", "Hello World", 10));
    service.addPost(Post("P2", "Bob", "Second post", 20));
    service.addPost(Post("P3", "Carol", "Carol's post", 30));

    vector<Post> feed = service.generateFeed("Alice");
    for (auto& post : feed) {
        cout << "Feed item: " << post.content << " at " << post.timestamp << endl;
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
        NetworkService service = new NetworkService(new RecencyFeedRankingStrategy());
        service.AddObserver(new ConsoleNetworkObserver());
        ConnectionRequestFactory factory = new ConnectionRequestFactory();

        service.AddUser(new User("Alice", "Alice"));
        service.AddUser(new User("Bob", "Bob"));
        service.AddUser(new User("Carol", "Carol"));
        service.AddUser(new User("Dave", "Dave"));

        ConnectionRequest r1 = service.SendConnectionRequest("Alice", "Bob", factory);
        service.RespondToRequest(r1.RequestId, true);

        ConnectionRequest r2 = service.SendConnectionRequest("Bob", "Carol", factory);
        service.RespondToRequest(r2.RequestId, true);

        try
        {
            service.SendConnectionRequest("Alice", "Bob", factory);
        }
        catch (DuplicateConnectionException e)
        {
            Console.WriteLine("Caught expected: " + e.Message);
        }

        Console.WriteLine("Degree Alice-Bob: " + service.GetConnectionDegree("Alice", "Bob"));
        Console.WriteLine("Degree Alice-Carol: " + service.GetConnectionDegree("Alice", "Carol"));
        Console.WriteLine("Degree Alice-Dave: " + service.GetConnectionDegree("Alice", "Dave"));

        service.AddPost(new Post("P1", "Bob", "Hello World", 10));
        service.AddPost(new Post("P2", "Bob", "Second post", 20));
        service.AddPost(new Post("P3", "Carol", "Carol's post", 30));

        List<Post> feed = service.GenerateFeed("Alice");
        foreach (Post post in feed)
        {
            Console.WriteLine("Feed item: " + post.Content + " at " + post.Timestamp);
        }
    }
}

enum RequestStatus
{
    PENDING,
    ACCEPTED,
    REJECTED
}

class User
{
    private readonly string userId;
    private readonly string name;
    private readonly HashSet<string> connections = new HashSet<string>();

    public User(string userId, string name)
    {
        this.userId = userId;
        this.name = name;
    }

    public string UserId { get { return userId; } }
    public string Name { get { return name; } }
    public HashSet<string> Connections { get { return connections; } }
}

class ConnectionRequest
{
    private readonly string requestId;
    private readonly string fromUserId;
    private readonly string toUserId;
    private RequestStatus status;

    public ConnectionRequest(string requestId, string fromUserId, string toUserId)
    {
        this.requestId = requestId;
        this.fromUserId = fromUserId;
        this.toUserId = toUserId;
        this.status = RequestStatus.PENDING;
    }

    public string RequestId { get { return requestId; } }
    public string FromUserId { get { return fromUserId; } }
    public string ToUserId { get { return toUserId; } }
    public RequestStatus Status
    {
        get { return status; }
        set { status = value; }
    }
}

class ConnectionRequestFactory
{
    private int counter = 0;

    public ConnectionRequest CreateRequest(string fromUserId, string toUserId)
    {
        counter++;
        return new ConnectionRequest("REQ-" + counter, fromUserId, toUserId);
    }
}

class Post
{
    private readonly string postId;
    private readonly string authorId;
    private readonly string content;
    private readonly int timestamp;

    public Post(string postId, string authorId, string content, int timestamp)
    {
        this.postId = postId;
        this.authorId = authorId;
        this.content = content;
        this.timestamp = timestamp;
    }

    public string PostId { get { return postId; } }
    public string AuthorId { get { return authorId; } }
    public string Content { get { return content; } }
    public int Timestamp { get { return timestamp; } }
}

interface FeedRankingStrategy
{
    List<Post> Rank(List<Post> candidatePosts);
}

class RecencyFeedRankingStrategy : FeedRankingStrategy
{
    public List<Post> Rank(List<Post> candidatePosts)
    {
        List<Post> sorted = new List<Post>(candidatePosts);
        sorted.Sort((a, b) => b.Timestamp - a.Timestamp);
        return sorted;
    }
}

interface NetworkObserver
{
    void OnConnectionRequestSent(ConnectionRequest request);
    void OnConnectionAccepted(ConnectionRequest request);
    void OnConnectionRejected(ConnectionRequest request);
    void OnDuplicateRequestRejected(string fromUserId, string toUserId);
}

class ConsoleNetworkObserver : NetworkObserver
{
    public void OnConnectionRequestSent(ConnectionRequest request)
    {
        Console.WriteLine("Request " + request.RequestId + " sent from " + request.FromUserId + " to " + request.ToUserId);
    }

    public void OnConnectionAccepted(ConnectionRequest request)
    {
        Console.WriteLine("Request " + request.RequestId + " accepted, " + request.FromUserId + " and " + request.ToUserId + " are now connected");
    }

    public void OnConnectionRejected(ConnectionRequest request)
    {
        Console.WriteLine("Request " + request.RequestId + " rejected");
    }

    public void OnDuplicateRequestRejected(string fromUserId, string toUserId)
    {
        Console.WriteLine("Duplicate request rejected between " + fromUserId + " and " + toUserId);
    }
}

class DuplicateConnectionException : Exception
{
    public DuplicateConnectionException(string msg) : base(msg) { }
}

class InvalidRequestException : Exception
{
    public InvalidRequestException(string msg) : base(msg) { }
}

class RequestAlreadyRespondedException : Exception
{
    public RequestAlreadyRespondedException(string msg) : base(msg) { }
}

class NetworkService
{
    private readonly object sync = new object();
    private readonly Dictionary<string, User> users = new Dictionary<string, User>();
    private readonly Dictionary<string, ConnectionRequest> requests = new Dictionary<string, ConnectionRequest>();
    private readonly Dictionary<string, List<Post>> posts = new Dictionary<string, List<Post>>();
    private readonly FeedRankingStrategy rankingStrategy;
    private readonly List<NetworkObserver> observers = new List<NetworkObserver>();

    public NetworkService(FeedRankingStrategy rankingStrategy)
    {
        this.rankingStrategy = rankingStrategy;
    }

    public void AddUser(User user)
    {
        users[user.UserId] = user;
        posts[user.UserId] = new List<Post>();
    }

    public void AddObserver(NetworkObserver observer) { observers.Add(observer); }

    public void AddPost(Post post) { posts[post.AuthorId].Add(post); }

    private bool AlreadyRelated(string userIdA, string userIdB)
    {
        if (users[userIdA].Connections.Contains(userIdB)) return true;
        foreach (ConnectionRequest r in requests.Values)
        {
            bool samePair = (r.FromUserId == userIdA && r.ToUserId == userIdB)
                    || (r.FromUserId == userIdB && r.ToUserId == userIdA);
            if (samePair && r.Status == RequestStatus.PENDING) return true;
        }
        return false;
    }

    public ConnectionRequest SendConnectionRequest(string fromUserId, string toUserId, ConnectionRequestFactory factory)
    {
        lock (sync)
        {
            if (AlreadyRelated(fromUserId, toUserId))
            {
                foreach (NetworkObserver obs in observers) obs.OnDuplicateRequestRejected(fromUserId, toUserId);
                throw new DuplicateConnectionException("A request or connection already exists between " + fromUserId + " and " + toUserId);
            }
            ConnectionRequest request = factory.CreateRequest(fromUserId, toUserId);
            requests[request.RequestId] = request;
            foreach (NetworkObserver obs in observers) obs.OnConnectionRequestSent(request);
            return request;
        }
    }

    public void RespondToRequest(string requestId, bool accept)
    {
        lock (sync)
        {
            ConnectionRequest request;
            if (!requests.TryGetValue(requestId, out request)) throw new InvalidRequestException("Unknown request: " + requestId);
            if (request.Status != RequestStatus.PENDING)
            {
                throw new RequestAlreadyRespondedException("Request " + requestId + " was already responded to");
            }
            if (accept)
            {
                request.Status = RequestStatus.ACCEPTED;
                users[request.FromUserId].Connections.Add(request.ToUserId);
                users[request.ToUserId].Connections.Add(request.FromUserId);
                foreach (NetworkObserver obs in observers) obs.OnConnectionAccepted(request);
            }
            else
            {
                request.Status = RequestStatus.REJECTED;
                foreach (NetworkObserver obs in observers) obs.OnConnectionRejected(request);
            }
        }
    }

    public int GetConnectionDegree(string userIdA, string userIdB)
    {
        if (userIdA == userIdB) return 0;
        HashSet<string> visited = new HashSet<string>();
        Queue<string> queue = new Queue<string>();
        Dictionary<string, int> depth = new Dictionary<string, int>();
        queue.Enqueue(userIdA);
        visited.Add(userIdA);
        depth[userIdA] = 0;
        while (queue.Count > 0)
        {
            string current = queue.Dequeue();
            int currentDepth = depth[current];
            if (currentDepth >= 3) continue;
            foreach (string neighbor in users[current].Connections)
            {
                if (neighbor == userIdB) return currentDepth + 1;
                if (!visited.Contains(neighbor))
                {
                    visited.Add(neighbor);
                    depth[neighbor] = currentDepth + 1;
                    queue.Enqueue(neighbor);
                }
            }
        }
        return 4;
    }

    public List<Post> GenerateFeed(string userId)
    {
        List<Post> candidates = new List<Post>();
        foreach (string connectionId in users[userId].Connections)
        {
            candidates.AddRange(posts[connectionId]);
        }
        return rankingStrategy.Rank(candidates);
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

func main() {
	service := NewNetworkService(RecencyFeedRankingStrategy{})
	service.AddObserver(ConsoleNetworkObserver{})
	factory := &ConnectionRequestFactory{}

	service.AddUser(NewUser("Alice", "Alice"))
	service.AddUser(NewUser("Bob", "Bob"))
	service.AddUser(NewUser("Carol", "Carol"))
	service.AddUser(NewUser("Dave", "Dave"))

	r1, _ := service.SendConnectionRequest("Alice", "Bob", factory)
	service.RespondToRequest(r1.RequestID(), true)

	r2, _ := service.SendConnectionRequest("Bob", "Carol", factory)
	service.RespondToRequest(r2.RequestID(), true)

	if _, err := service.SendConnectionRequest("Alice", "Bob", factory); err != nil {
		if _, ok := err.(*DuplicateConnectionError); ok {
			fmt.Println("Caught expected: " + err.Error())
		}
	}

	fmt.Printf("Degree Alice-Bob: %d\n", service.GetConnectionDegree("Alice", "Bob"))
	fmt.Printf("Degree Alice-Carol: %d\n", service.GetConnectionDegree("Alice", "Carol"))
	fmt.Printf("Degree Alice-Dave: %d\n", service.GetConnectionDegree("Alice", "Dave"))

	service.AddPost(NewPost("P1", "Bob", "Hello World", 10))
	service.AddPost(NewPost("P2", "Bob", "Second post", 20))
	service.AddPost(NewPost("P3", "Carol", "Carol's post", 30))

	feed := service.GenerateFeed("Alice")
	for _, post := range feed {
		fmt.Printf("Feed item: %s at %d\n", post.Content(), post.Timestamp())
	}
}

type RequestStatus int

const (
	Pending RequestStatus = iota
	Accepted
	Rejected
)

func (s RequestStatus) String() string {
	switch s {
	case Pending:
		return "PENDING"
	case Accepted:
		return "ACCEPTED"
	case Rejected:
		return "REJECTED"
	}
	return "UNKNOWN"
}

type User struct {
	userID      string
	name        string
	connections map[string]bool
}

func NewUser(userID, name string) *User {
	return &User{userID: userID, name: name, connections: make(map[string]bool)}
}

func (u *User) UserID() string               { return u.userID }
func (u *User) Name() string                 { return u.name }
func (u *User) Connections() map[string]bool { return u.connections }

type ConnectionRequest struct {
	requestID  string
	fromUserID string
	toUserID   string
	status     RequestStatus
}

func NewConnectionRequest(requestID, fromUserID, toUserID string) *ConnectionRequest {
	return &ConnectionRequest{requestID: requestID, fromUserID: fromUserID, toUserID: toUserID, status: Pending}
}

func (r *ConnectionRequest) RequestID() string              { return r.requestID }
func (r *ConnectionRequest) FromUserID() string             { return r.fromUserID }
func (r *ConnectionRequest) ToUserID() string               { return r.toUserID }
func (r *ConnectionRequest) Status() RequestStatus          { return r.status }
func (r *ConnectionRequest) SetStatus(status RequestStatus) { r.status = status }

type ConnectionRequestFactory struct {
	counter int
}

func (f *ConnectionRequestFactory) CreateRequest(fromUserID, toUserID string) *ConnectionRequest {
	f.counter++
	return NewConnectionRequest(fmt.Sprintf("REQ-%d", f.counter), fromUserID, toUserID)
}

type Post struct {
	postID    string
	authorID  string
	content   string
	timestamp int
}

func NewPost(postID, authorID, content string, timestamp int) *Post {
	return &Post{postID: postID, authorID: authorID, content: content, timestamp: timestamp}
}

func (p *Post) PostID() string   { return p.postID }
func (p *Post) AuthorID() string { return p.authorID }
func (p *Post) Content() string  { return p.content }
func (p *Post) Timestamp() int   { return p.timestamp }

type FeedRankingStrategy interface {
	Rank(candidatePosts []*Post) []*Post
}

type RecencyFeedRankingStrategy struct{}

func (RecencyFeedRankingStrategy) Rank(candidatePosts []*Post) []*Post {
	sorted := make([]*Post, len(candidatePosts))
	copy(sorted, candidatePosts)
	sort.Slice(sorted, func(i, j int) bool { return sorted[i].Timestamp() > sorted[j].Timestamp() })
	return sorted
}

type NetworkObserver interface {
	OnConnectionRequestSent(request *ConnectionRequest)
	OnConnectionAccepted(request *ConnectionRequest)
	OnConnectionRejected(request *ConnectionRequest)
	OnDuplicateRequestRejected(fromUserID, toUserID string)
}

type ConsoleNetworkObserver struct{}

func (ConsoleNetworkObserver) OnConnectionRequestSent(request *ConnectionRequest) {
	fmt.Println("Request " + request.RequestID() + " sent from " + request.FromUserID() + " to " + request.ToUserID())
}

func (ConsoleNetworkObserver) OnConnectionAccepted(request *ConnectionRequest) {
	fmt.Println("Request " + request.RequestID() + " accepted, " + request.FromUserID() + " and " + request.ToUserID() + " are now connected")
}

func (ConsoleNetworkObserver) OnConnectionRejected(request *ConnectionRequest) {
	fmt.Println("Request " + request.RequestID() + " rejected")
}

func (ConsoleNetworkObserver) OnDuplicateRequestRejected(fromUserID, toUserID string) {
	fmt.Println("Duplicate request rejected between " + fromUserID + " and " + toUserID)
}

type DuplicateConnectionError struct{ msg string }

func (e *DuplicateConnectionError) Error() string { return e.msg }

type InvalidRequestError struct{ msg string }

func (e *InvalidRequestError) Error() string { return e.msg }

type RequestAlreadyRespondedError struct{ msg string }

func (e *RequestAlreadyRespondedError) Error() string { return e.msg }

type NetworkService struct {
	mu              sync.Mutex
	users           map[string]*User
	requests        map[string]*ConnectionRequest
	posts           map[string][]*Post
	rankingStrategy FeedRankingStrategy
	observers       []NetworkObserver
}

func NewNetworkService(rankingStrategy FeedRankingStrategy) *NetworkService {
	return &NetworkService{
		users:           make(map[string]*User),
		requests:        make(map[string]*ConnectionRequest),
		posts:           make(map[string][]*Post),
		rankingStrategy: rankingStrategy,
	}
}

func (s *NetworkService) AddUser(user *User) {
	s.users[user.UserID()] = user
	s.posts[user.UserID()] = []*Post{}
}

func (s *NetworkService) AddObserver(observer NetworkObserver) {
	s.observers = append(s.observers, observer)
}

func (s *NetworkService) AddPost(post *Post) {
	s.posts[post.AuthorID()] = append(s.posts[post.AuthorID()], post)
}

func (s *NetworkService) alreadyRelated(userIDA, userIDB string) bool {
	if s.users[userIDA].Connections()[userIDB] {
		return true
	}
	for _, r := range s.requests {
		samePair := (r.FromUserID() == userIDA && r.ToUserID() == userIDB) ||
			(r.FromUserID() == userIDB && r.ToUserID() == userIDA)
		if samePair && r.Status() == Pending {
			return true
		}
	}
	return false
}

func (s *NetworkService) SendConnectionRequest(fromUserID, toUserID string, factory *ConnectionRequestFactory) (*ConnectionRequest, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.alreadyRelated(fromUserID, toUserID) {
		for _, obs := range s.observers {
			obs.OnDuplicateRequestRejected(fromUserID, toUserID)
		}
		return nil, &DuplicateConnectionError{"A request or connection already exists between " + fromUserID + " and " + toUserID}
	}
	request := factory.CreateRequest(fromUserID, toUserID)
	s.requests[request.RequestID()] = request
	for _, obs := range s.observers {
		obs.OnConnectionRequestSent(request)
	}
	return request, nil
}

func (s *NetworkService) RespondToRequest(requestID string, accept bool) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	request, ok := s.requests[requestID]
	if !ok {
		return &InvalidRequestError{"Unknown request: " + requestID}
	}
	if request.Status() != Pending {
		return &RequestAlreadyRespondedError{"Request " + requestID + " was already responded to"}
	}
	if accept {
		request.SetStatus(Accepted)
		s.users[request.FromUserID()].Connections()[request.ToUserID()] = true
		s.users[request.ToUserID()].Connections()[request.FromUserID()] = true
		for _, obs := range s.observers {
			obs.OnConnectionAccepted(request)
		}
	} else {
		request.SetStatus(Rejected)
		for _, obs := range s.observers {
			obs.OnConnectionRejected(request)
		}
	}
	return nil
}

func (s *NetworkService) GetConnectionDegree(userIDA, userIDB string) int {
	if userIDA == userIDB {
		return 0
	}
	visited := map[string]bool{userIDA: true}
	queue := []string{userIDA}
	depth := map[string]int{userIDA: 0}
	for head := 0; head < len(queue); head++ {
		current := queue[head]
		currentDepth := depth[current]
		if currentDepth >= 3 {
			continue
		}
		for neighbor := range s.users[current].Connections() {
			if neighbor == userIDB {
				return currentDepth + 1
			}
			if !visited[neighbor] {
				visited[neighbor] = true
				depth[neighbor] = currentDepth + 1
				queue = append(queue, neighbor)
			}
		}
	}
	return 4
}

func (s *NetworkService) GenerateFeed(userID string) []*Post {
	candidates := []*Post{}
	for connectionID := range s.users[userID].Connections() {
		candidates = append(candidates, s.posts[connectionID]...)
	}
	return s.rankingStrategy.Rank(candidates)
}

```

---

## Folder Structure

A real project would split these classes across files as follows:

**java**

```java
src/main/java/linkedin/
  User.java
  RequestStatus.java
  ConnectionRequest.java
  ConnectionRequestFactory.java
  Post.java
  FeedRankingStrategy.java
  RecencyFeedRankingStrategy.java
  NetworkObserver.java
  ConsoleNetworkObserver.java
  NetworkService.java
  exceptions/
    DuplicateConnectionException.java
    InvalidRequestException.java
    RequestAlreadyRespondedException.java
  Main.java
```

**python**

```python
linkedin/
  __init__.py
  user.py
  connection_request.py
  connection_request_factory.py
  post.py
  ranking_strategy.py
  network_observer.py
  exceptions.py
  network_service.py
  main.py
```

**cpp**

```cpp
linkedin/
  include/
    User.h
    ConnectionRequest.h
    ConnectionRequestFactory.h
    Post.h
    FeedRankingStrategy.h
    NetworkObserver.h
    Exceptions.h
    NetworkService.h
  src/
    ConnectionRequestFactory.cpp
    RecencyFeedRankingStrategy.cpp
    NetworkService.cpp
    main.cpp
```

**csharp**

```csharp
linkedin/
  User.cs
  ConnectionRequest.cs
  ConnectionRequestFactory.cs
  Post.cs
  RankingStrategy.cs
  NetworkObserver.cs
  Exceptions.cs
  NetworkService.cs
  Program.cs
```

**go**

```go
linkedin/
  user.go
  connection_request.go
  connection_request_factory.go
  post.go
  ranking_strategy.go
  network_observer.go
  exceptions.go
  network_service.go
  main.go
```

```java
public class Main {
    public static void main(String[] args) {
        String tree = """
            src/main/java/linkedin/
              User.java
              RequestStatus.java
              ConnectionRequest.java
              ConnectionRequestFactory.java
              Post.java
              FeedRankingStrategy.java
              RecencyFeedRankingStrategy.java
              NetworkObserver.java
              ConsoleNetworkObserver.java
              NetworkService.java
              exceptions/
                DuplicateConnectionException.java
                InvalidRequestException.java
                RequestAlreadyRespondedException.java
              Main.java
            """;
        System.out.print(tree);
    }
}

```

---

## Interview Discussion Points

- Why cap BFS at 3 hops instead of computing the exact degree? Real professional networks summarize anything beyond 3rd-degree as a single bucket for both privacy and performance reasons; capping the search reflects that product decision directly in the algorithm.
- Why check for an existing pending request in both directions rather than just fromUserId to toUserId? Because a request from Bob to Alice should block Alice from also sending one to Bob; the relationship is symmetric even before it is accepted.
- How would this BFS approach scale to hundreds of millions of users? It would not, as an in-memory adjacency map; production systems back this with a graph database or a precomputed, periodically refreshed shortest-path index.

---

## Trade-offs & Alternative Designs

- **Live BFS per query vs precomputed degree index:** live BFS is always accurate and simple to implement, at the cost of repeated traversal cost per query; a precomputed index trades staleness for speed at scale.
- **1st-degree-only feed vs including 2nd-degree:** 1st-degree-only is simple and predictable, at the cost of a sparser feed for users with few connections; including 2nd-degree content requires careful ranking to avoid noise.
- **Symmetric undirected connections vs asymmetric "following":** undirected connections model mutual professional relationships well, but a platform wanting one-way content subscription (like following a company page) would need a separate, directed relationship type alongside this one.

---

## Production Considerations & Best Practices

- Persist users, requests, connections, and posts in a database rather than in-memory maps, using the schema in the Database Design section.
- Emit request/connection/post events to a message queue so downstream systems (notifications, feed pre-computation, search indexing) can consume them asynchronously instead of via in-process observers.
- Add idempotency keys to sendConnectionRequest so retried network requests cannot create duplicate requests.
- Precompute and cache feed results per user, invalidating on new posts from their connections, rather than recomputing on every read.
