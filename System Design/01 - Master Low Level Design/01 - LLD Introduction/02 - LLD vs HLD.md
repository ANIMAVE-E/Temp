# LLD vs HLD

*Master Low Level Design › LLD Introduction*

Source: https://algorithmxlr8.io/lld/lld-vs-hld

They both have "**design**" in the name, and they both involve thinking hard before writing code. But they operate at completely different altitudes and confusing the two is one of the most common mistakes engineers make in interviews and on the job.

---

## 1. Two Levels of Design Thinking

**Think of a city.** A city planner looks at the whole map where the highways go, which zones are residential versus commercial, how the water mains connect neighbourhoods. They never zoom into one house. That's High Level Design.

Now think of an architect hired to design one of those houses. They decide where every wall sits, how the plumbing routes from the main, how many outlets each room gets, what load-bearing beams are needed. They never look at the city map. That's Low Level Design.

Both are essential. Neither can replace the other. And critically you can't do the second one well without the first one being done first.

> **Note**
> 
> HIGH LEVEL DESIGNThe city planner's view
> Sees the whole system at once. Decides which services exist, how they connect, how data flows between them, and what happens at scale.
> 
> **Output**: architecture diagrams, service maps, technology stack decisions.
> 
> LOW LEVEL DESIGNThe architect's view
> Zooms into one component. Decides how it's structured internally the classes, interfaces, methods, and logic that make it work.
> 
> **Output**: class diagrams, code structure, design pattern choices.

![image.png](../images/lld-vs-hld/b09523a7-1e73-4de8-8190-e67eaa4ed406.png)

### 

## 2. Side by side: every dimension compared

The clearest way to understand the difference is to look at the same question through both lenses. Here's how HLD and LLD approach every major design dimension differently.

| Dimension | High Level Design | Low Level Design |
|---|---|---|
| Focus | What systems exist and how they communicate | How one system works on the inside |
| Zoom level | Bird's eye — whole system at once | Ground level: one component at a time |
| Key decisions | Microservices vs monolith, SQL vs NoSQL, sync vs async | Class structure, design patterns, method signatures |
| Output | Architecture diagram, service map, data flow | Class diagram, code skeleton, interface contracts |
| Concerns | Scalability, fault tolerance, latency, cost | Extensibility, testability, maintainability, SOLID |
| Audience | Architects, tech leads, stakeholders | Engineers building and maintaining the component |
| Happens when | Before any component is built | Before each component's code is written |

---

The best way to feel the difference is to look at one real problem through both lenses. Let's design a food delivery app from both perspectives.

#### Example: Food Delivery App

> **Note**
> 
> **HLD asks:** What services do we need? How does an order flow from the customer's phone to the restaurant to the driver's app? 
> 
> Should we use a message queue between services? Which database scales best for menu data? What happens if the notification service goes down?  
> 
> **LLD asks:** Inside the Order service, what does the `Order` class look like? What's the interface for `PaymentProcessor`? 
> 
> How does `RideMatcher` decide which driver to assign? What design pattern should `NotificationService` use so adding WhatsApp notifications later doesn't require rewriting it?

### HLD VIEW: Food Delivery App

![image.png](../images/lld-vs-hld/e96df9f1-d335-4f3c-bf01-a922d50eff36.png)

***HLD: services, connections, data flow. No classes, no code.***

Now zoom into just the Order service and that's where LLD takes over.

### LLD VIEW: Inside The Order Service

![image.png](../images/lld-vs-hld/eb6b3be5-8c35-4e1d-87ba-a42a36637b47.png)

***LLD: classes, attributes, methods, relationships. No cloud diagrams.***

---

## 3. When does each happen?

HLD and LLD are not interchangeable phases they're sequential. You cannot do meaningful LLD until HLD has answered the big structural questions.

![Flow diagram showing HLD happening first, then LLD per component, with a feedback loop back to HLD when component design reveals a problem](../images/lld-vs-hld/1783512511483-108582535.png)

#### 1. HLD happens first

Before writing a single class, you need to know what services exist, how they communicate, and what each one is responsible for. Jumping into LLD without HLD is like designing a room before knowing which floor of the building it's on.

#### 2. LLD happens per component

Once HLD is settled, LLD is done for each service or module separately. The Order service gets its own LLD. The Notification service gets its own LLD. They happen in parallel once the contracts between services are agreed.

#### 3. They inform each other

LLD sometimes reveals that an HLD decision was wrong. If designing the Order service class structure shows that one service is doing too many things, that's feedback to go back and split it at the HLD level. Design is iterative, not linear.

---

## 4. What each one gets wrong without the other

HLD and LLD are two halves of the same discipline. Drop either one and the project suffers in predictable ways.

#### GREAT HLD, NO LLD

The architecture looks beautiful on a whiteboard. Services are well-defined, APIs are clean, scalability is planned for.

But when engineers start building, there's no shared understanding of how classes should be structured.

Every developer makes different decisions. The codebase becomes inconsistent, untestable, and hard to extend. Technical debt piles up from day one.

#### GREAT LLD, NO HLD

The code inside each component is beautiful. Clean classes, perfect SOLID adherence, elegant design patterns.

But the components don't connect well. Services duplicate logic. The database schema can't handle the scale. The system works in isolation but breaks as a whole. Beautiful code solving the wrong problem.

**THE RIGHT MENTAL MODEL:** HLD ensures you're building the right system. LLD ensures you're building the system right. You need both in that order.

---

## 5. In interviews: what each round tests

Companies test HLD and LLD in separate rounds because they test completely different skills. Knowing which one you're in changes everything about how you should approach the problem.

![Diagram contrasting the design Twitter prompt which leads to an HLD round versus the design a parking lot prompt which leads to an LLD round](../images/lld-vs-hld/1783512514615-412098671.png)

**If they say "design Twitter":** That's HLD. Think load balancers, CDN, fanout strategies, database sharding. Don't dive into class design.

**If they say "design a parking lot":** That's LLD. Think classes like`ParkingSpot`,`Vehicle`,`Ticket`. Don't draw architecture diagrams.

**HLD interview signals:** They ask about scale, failure scenarios, data volume, global distribution, and tech choices.

**LLD interview signals:** They ask to "write the classes", "show the relationships", "apply OOP principles", "which design pattern fits here".

**COMMON INTERVIEW MISTAKE:** Candidates in an LLD round start drawing service boxes and load balancers. Candidates in an HLD round start sketching class diagrams. Both immediately signal a misunderstanding of the question. Always confirm which layer the interviewer wants before you start.

---

## 6. Worked Example: A URL Shortener At Both Levels

Food delivery is a big system with a lot of moving parts. Let's use a smaller, more focused example so the contrast between HLD and LLD is even sharper: a URL shortener, the kind of service that turns a long link into something like `algo.xl/a1B2c3`.

![Diagram showing the URL shortener zoomed out at HLD as one box, then zoomed into that box to reveal the LLD classes inside it](../images/lld-vs-hld/1783512516389-286552815.png)

#### HLD view: URL shortener

At the high level, nobody is thinking about classes yet. The questions are about traffic, storage, and how requests move through the system.

- API gateway: accepts create and redirect requests, applies rate limiting.
- Shortening service: a stateless service that turns a long URL into a short key.
- Key value store or cache such as Redis: serves redirects fast without hitting the primary database every time.
- Primary database: durable storage mapping short keys to long URLs, chosen for high read throughput.
- Analytics pipeline: a separate async path that logs click events without slowing down the redirect itself.

The HLD conversation is entirely about read heavy traffic (redirects vastly outnumber new link creations), so the design leans on caching and read replicas. There is no mention yet of what a class looks like inside the shortening service, that decision belongs one layer down.

#### LLD view: URL shortener

Once HLD has settled that the shortening service exists and talks to a cache and a database, LLD takes over and asks: what classes live inside that one box, and how do they collaborate?

Two decisions dominate the LLD conversation here. First, how is the short key actually generated, base62 encoding of an incrementing counter is one common approach. Second, how is storage abstracted so the service does not care whether it is backed by Redis, DynamoDB, or an in memory map during tests.

**javascript**

```javascript
// LLD: inside the URL Shortener service.
// Strategy pattern lets us swap the encoding algorithm
// without touching the service that uses it.

class KeyGenerationStrategy {
  generate(counter) {
    throw new Error('generate() must be implemented');
  }
}

class Base62Strategy extends KeyGenerationStrategy {
  constructor() {
    super();
    this.alphabet = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  }
  generate(counter) {
    let n = counter, key = '';
    const base = this.alphabet.length;
    while (n > 0) {
      key = this.alphabet[n % base] + key;
      n = Math.floor(n / base);
    }
    return key.padStart(6, 'a');
  }
}

// Repository pattern hides the storage engine behind an interface.
class UrlRepository {
  save(shortKey, longUrl) { throw new Error('not implemented'); }
  find(shortKey) { throw new Error('not implemented'); }
}

class InMemoryUrlRepository extends UrlRepository {
  constructor() {
    super();
    this.store = new Map();
  }
  save(shortKey, longUrl) { this.store.set(shortKey, longUrl); }
  find(shortKey) { return this.store.get(shortKey) || null; }
}

class UrlShortenerService {
  constructor(keyStrategy, repository) {
    this.keyStrategy = keyStrategy;
    this.repository = repository;
    this.counter = 1000;
  }
  shorten(longUrl) {
    const shortKey = this.keyStrategy.generate(this.counter++);
    this.repository.save(shortKey, longUrl);
    return shortKey;
  }
  resolve(shortKey) {
    const longUrl = this.repository.find(shortKey);
    if (!longUrl) throw new Error('Short URL not found');
    return longUrl;
  }
}

const service = new UrlShortenerService(new Base62Strategy(), new InMemoryUrlRepository());
const key = service.shorten('https://algorithmxlr8.io/dsa/graphs');
console.log('short key:', key);
console.log('resolved:', service.resolve(key));
```

**python**

```python
# LLD: inside the URL Shortener service.
# Strategy pattern lets us swap the encoding algorithm
# without touching the service that uses it.
from abc import ABC, abstractmethod


class KeyGenerationStrategy(ABC):
    @abstractmethod
    def generate(self, counter: int) -> str:
        raise NotImplementedError


class Base62Strategy(KeyGenerationStrategy):
    ALPHABET = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

    def generate(self, counter: int) -> str:
        n, key = counter, ""
        base = len(self.ALPHABET)
        while n > 0:
            key = self.ALPHABET[n % base] + key
            n //= base
        return key.rjust(6, "a")


class UrlRepository(ABC):
    @abstractmethod
    def save(self, short_key: str, long_url: str) -> None: ...

    @abstractmethod
    def find(self, short_key: str) -> str: ...


class InMemoryUrlRepository(UrlRepository):
    def __init__(self):
        self.store = {}

    def save(self, short_key: str, long_url: str) -> None:
        self.store[short_key] = long_url

    def find(self, short_key: str) -> str:
        return self.store.get(short_key)


class UrlShortenerService:
    def __init__(self, key_strategy: KeyGenerationStrategy, repository: UrlRepository):
        self.key_strategy = key_strategy
        self.repository = repository
        self.counter = 1000

    def shorten(self, long_url: str) -> str:
        short_key = self.key_strategy.generate(self.counter)
        self.counter += 1
        self.repository.save(short_key, long_url)
        return short_key

    def resolve(self, short_key: str) -> str:
        long_url = self.repository.find(short_key)
        if not long_url:
            raise ValueError("Short URL not found")
        return long_url


def main():
    service = UrlShortenerService(Base62Strategy(), InMemoryUrlRepository())
    key = service.shorten("https://algorithmxlr8.io/dsa/graphs")
    print("short key:", key)
    print("resolved:", service.resolve(key))


if __name__ == "__main__":
    main()
```

**java**

```java
// LLD: inside the URL Shortener service.
// Strategy pattern lets us swap the encoding algorithm
// without touching the service that uses it.
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        UrlShortenerService service = new UrlShortenerService(
            new Base62Strategy(), new InMemoryUrlRepository());
        String key = service.shorten("https://algorithmxlr8.io/dsa/graphs");
        System.out.println("short key: " + key);
        System.out.println("resolved: " + service.resolve(key));
    }
}

interface KeyGenerationStrategy {
    String generate(long counter);
}

class Base62Strategy implements KeyGenerationStrategy {
    private final String alphabet =
        "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";

    public String generate(long counter) {
        long n = counter;
        StringBuilder key = new StringBuilder();
        int base = alphabet.length();
        while (n > 0) {
            key.insert(0, alphabet.charAt((int) (n % base)));
            n /= base;
        }
        while (key.length() < 6) key.insert(0, 'a');
        return key.toString();
    }
}

interface UrlRepository {
    void save(String shortKey, String longUrl);
    String find(String shortKey);
}

class InMemoryUrlRepository implements UrlRepository {
    private final Map<String, String> store = new HashMap<>();

    public void save(String shortKey, String longUrl) { store.put(shortKey, longUrl); }
    public String find(String shortKey) { return store.get(shortKey); }
}

class UrlShortenerService {
    private final KeyGenerationStrategy keyStrategy;
    private final UrlRepository repository;
    private long counter = 1000;

    public UrlShortenerService(KeyGenerationStrategy keyStrategy, UrlRepository repository) {
        this.keyStrategy = keyStrategy;
        this.repository = repository;
    }

    public String shorten(String longUrl) {
        String shortKey = keyStrategy.generate(counter++);
        repository.save(shortKey, longUrl);
        return shortKey;
    }

    public String resolve(String shortKey) {
        String longUrl = repository.find(shortKey);
        if (longUrl == null) throw new RuntimeException("Short URL not found");
        return longUrl;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <map>
#include <stdexcept>
#include <string>
using namespace std;

class KeyGenerationStrategy {
public:
    virtual string generate(long long counter) = 0;
    virtual ~KeyGenerationStrategy() = default;
};

class Base62Strategy : public KeyGenerationStrategy {
    string alphabet = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
public:
    string generate(long long counter) override {
        long long n = counter;
        string key;
        int base = alphabet.size();
        while (n > 0) {
            key = alphabet[n % base] + key;
            n /= base;
        }
        while (key.size() < 6) key = "a" + key;
        return key;
    }
};

class UrlRepository {
public:
    virtual void save(const string& shortKey, const string& longUrl) = 0;
    virtual string find(const string& shortKey) = 0;
    virtual ~UrlRepository() = default;
};

class InMemoryUrlRepository : public UrlRepository {
    map<string, string> store;
public:
    void save(const string& shortKey, const string& longUrl) override {
        store[shortKey] = longUrl;
    }

    string find(const string& shortKey) override {
        auto it = store.find(shortKey);
        return it != store.end() ? it->second : "";
    }
};

class UrlShortenerService {
    KeyGenerationStrategy& keyStrategy;
    UrlRepository& repository;
    long long counter = 1000;
public:
    UrlShortenerService(KeyGenerationStrategy& keyStrategy, UrlRepository& repository)
        : keyStrategy(keyStrategy), repository(repository) {}

    string shorten(const string& longUrl) {
        string shortKey = keyStrategy.generate(counter++);
        repository.save(shortKey, longUrl);
        return shortKey;
    }

    string resolve(const string& shortKey) {
        string longUrl = repository.find(shortKey);
        if (longUrl.empty()) throw runtime_error("Short URL not found");
        return longUrl;
    }
};

int main() {
    Base62Strategy strategy;
    InMemoryUrlRepository repository;
    UrlShortenerService service(strategy, repository);

    string key = service.shorten("https://algorithmxlr8.io/dsa/graphs");
    cout << "short key: " << key << endl;
    cout << "resolved: " << service.resolve(key) << endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public interface KeyGenerationStrategy
{
    string Generate(long counter);
}

public class Base62Strategy : KeyGenerationStrategy
{
    private readonly string alphabet =
        "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";

    public string Generate(long counter)
    {
        long n = counter;
        string key = "";
        int length = alphabet.Length;
        while (n > 0)
        {
            key = alphabet[(int)(n % length)] + key;
            n /= length;
        }
        return key.PadLeft(6, 'a');
    }
}

public interface UrlRepository
{
    void Save(string shortKey, string longUrl);
    string Find(string shortKey);
}

public class InMemoryUrlRepository : UrlRepository
{
    private readonly Dictionary<string, string> store = new Dictionary<string, string>();

    public void Save(string shortKey, string longUrl) { store[shortKey] = longUrl; }

    public string Find(string shortKey)
    {
        string value;
        return store.TryGetValue(shortKey, out value) ? value : null;
    }
}

public class UrlShortenerService
{
    private readonly KeyGenerationStrategy keyStrategy;
    private readonly UrlRepository repository;
    private long counter = 1000;

    public UrlShortenerService(KeyGenerationStrategy keyStrategy, UrlRepository repository)
    {
        this.keyStrategy = keyStrategy;
        this.repository = repository;
    }

    public string Shorten(string longUrl)
    {
        string shortKey = keyStrategy.Generate(counter++);
        repository.Save(shortKey, longUrl);
        return shortKey;
    }

    public string Resolve(string shortKey)
    {
        string longUrl = repository.Find(shortKey);
        if (longUrl == null) throw new InvalidOperationException("Short URL not found");
        return longUrl;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        UrlShortenerService service = new UrlShortenerService(
            new Base62Strategy(), new InMemoryUrlRepository());
        string key = service.Shorten("https://algorithmxlr8.io/dsa/graphs");
        Console.WriteLine("short key: " + key);
        Console.WriteLine("resolved: " + service.Resolve(key));
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"strings"
)

type KeyGenerationStrategy interface {
	Generate(counter int64) string
}

type Base62Strategy struct {
	alphabet string
}

func NewBase62Strategy() *Base62Strategy {
	return &Base62Strategy{alphabet: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"}
}

func (s *Base62Strategy) Generate(counter int64) string {
	n := counter
	key := ""
	base := int64(len(s.alphabet))
	for n > 0 {
		key = string(s.alphabet[n%base]) + key
		n /= base
	}
	if len(key) < 6 {
		key = strings.Repeat("a", 6-len(key)) + key
	}
	return key
}

type UrlRepository interface {
	Save(shortKey, longUrl string)
	Find(shortKey string) (string, bool)
}

type InMemoryUrlRepository struct {
	store map[string]string
}

func NewInMemoryUrlRepository() *InMemoryUrlRepository {
	return &InMemoryUrlRepository{store: make(map[string]string)}
}

func (r *InMemoryUrlRepository) Save(shortKey, longUrl string) {
	r.store[shortKey] = longUrl
}

func (r *InMemoryUrlRepository) Find(shortKey string) (string, bool) {
	v, ok := r.store[shortKey]
	return v, ok
}

type UrlShortenerService struct {
	keyStrategy KeyGenerationStrategy
	repository  UrlRepository
	counter     int64
}

func NewUrlShortenerService(keyStrategy KeyGenerationStrategy, repository UrlRepository) *UrlShortenerService {
	return &UrlShortenerService{keyStrategy: keyStrategy, repository: repository, counter: 1000}
}

func (s *UrlShortenerService) Shorten(longUrl string) string {
	shortKey := s.keyStrategy.Generate(s.counter)
	s.counter++
	s.repository.Save(shortKey, longUrl)
	return shortKey
}

func (s *UrlShortenerService) Resolve(shortKey string) (string, error) {
	longUrl, ok := s.repository.Find(shortKey)
	if !ok {
		return "", errors.New("Short URL not found")
	}
	return longUrl, nil
}

func main() {
	service := NewUrlShortenerService(NewBase62Strategy(), NewInMemoryUrlRepository())
	key := service.Shorten("https://algorithmxlr8.io/dsa/graphs")
	fmt.Println("short key: " + key)
	resolved, err := service.Resolve(key)
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Println("resolved: " + resolved)
}

```

Notice what changed between the two levels. The `KeyGenerationStrategy` interface and the `UrlRepository` interface never appear in the HLD conversation, and the cache, the API gateway, and the analytics pipeline never appear inside this class diagram. Each level intentionally hides the other's details.

| Consideration | HLD answer for URL shortener | LLD answer for URL shortener |
|---|---|---|
| What decides the short key | A "shortening service" exists in the architecture | A Base62Strategy class implements KeyGenerationStrategy |
| Where data lives | A database plus a cache, chosen for read heavy traffic | A UrlRepository interface with a concrete implementation |
| How to add a new encoding scheme | Not a question this layer answers | Add a new class implementing KeyGenerationStrategy |
| How to handle ten thousand requests per second | Add read replicas, front the database with a cache | Not a question this layer answers |
| What gets drawn | Boxes for gateway, service, cache, database, arrows between them | A class diagram with attributes, methods, and interfaces |

---

## 7. Design Patterns Live At Different Altitudes

Both HLD and LLD reuse "patterns", proven solutions to recurring problems, but the patterns that show up at each layer are almost entirely different, and mixing them up is a common tell that someone has not worked at both levels.

#### Patterns you will meet in HLD discussions

These are architectural patterns. They describe how whole services, databases, and networks behave under load.

- Load balancing strategies: round robin, least connections, consistent hashing.
- Cache aside and write through caching for reducing database load.
- Circuit breaker: stopping calls to a failing downstream service before it takes the whole system down.
- Database sharding and replication for scaling storage horizontally.
- Event driven patterns like CQRS and event sourcing for decoupling writes from reads.
- API gateway and service mesh patterns for routing traffic between services.

#### Patterns you will meet in LLD discussions

These are the classic Gang of Four object oriented design patterns. They describe how classes inside one component collaborate.

- Strategy: swap an algorithm, such as the key generation logic above, without changing the caller.
- Factory: centralize object creation so callers do not need to know concrete classes.
- Observer: let one object notify many listeners without knowing who they are, as seen in the NotificationService below.
- Singleton: ensure exactly one instance of a class exists, useful for a shared configuration object.
- Decorator: attach new behaviour to an object at runtime without subclassing.
- State: change an object's behaviour when its internal state changes, common in order or ticket lifecycle classes.

The rule of thumb: if the pattern is about network calls, databases, or servers, it is an HLD pattern. If the pattern is about objects, interfaces, and method calls inside one process, it is an LLD pattern.

#### Observer pattern in practice: a notification service

Here is the same `NotificationService` mentioned earlier in the food delivery example, built out as a real LLD class design using the Observer pattern so a new channel can be added without touching existing code.

**javascript**

```javascript
// LLD: Observer pattern inside a NotificationService.
// Adding a new channel means adding a class, not editing existing ones.

class NotificationChannel {
  send(userId, message) {
    throw new Error('send() must be implemented');
  }
}

class EmailChannel extends NotificationChannel {
  send(userId, message) { console.log('email to', userId, ':', message); }
}

class SmsChannel extends NotificationChannel {
  send(userId, message) { console.log('sms to', userId, ':', message); }
}

class NotificationService {
  constructor() {
    this.channels = [];
  }
  subscribe(channel) { this.channels.push(channel); }
  notify(userId, message) {
    for (const channel of this.channels) channel.send(userId, message);
  }
}

const notifications = new NotificationService();
notifications.subscribe(new EmailChannel());
notifications.subscribe(new SmsChannel());
notifications.notify('user_42', 'Your order has shipped');
// Adding WhatsApp later: notifications.subscribe(new WhatsAppChannel())
```

**python**

```python
# LLD: Observer pattern inside a NotificationService.
# Adding a new channel means adding a class, not editing existing ones.
from abc import ABC, abstractmethod


class NotificationChannel(ABC):
    @abstractmethod
    def send(self, user_id: str, message: str) -> None: ...


class EmailChannel(NotificationChannel):
    def send(self, user_id: str, message: str) -> None:
        print(f"email to {user_id}: {message}")


class SmsChannel(NotificationChannel):
    def send(self, user_id: str, message: str) -> None:
        print(f"sms to {user_id}: {message}")


class NotificationService:
    def __init__(self):
        self.channels = []

    def subscribe(self, channel: NotificationChannel) -> None:
        self.channels.append(channel)

    def notify(self, user_id: str, message: str) -> None:
        for channel in self.channels:
            channel.send(user_id, message)


def main():
    notifications = NotificationService()
    notifications.subscribe(EmailChannel())
    notifications.subscribe(SmsChannel())
    notifications.notify("user_42", "Your order has shipped")
    # Adding WhatsApp later: notifications.subscribe(WhatsAppChannel())


if __name__ == "__main__":
    main()
```

**java**

```java
// LLD: Observer pattern inside a NotificationService.
// Adding a new channel means adding a class, not editing existing ones.
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        NotificationService notifications = new NotificationService();
        notifications.subscribe(new EmailChannel());
        notifications.subscribe(new SmsChannel());
        notifications.notify("user_42", "Your order has shipped");
        // Adding WhatsApp later: notifications.subscribe(new WhatsAppChannel())
    }
}

interface NotificationChannel {
    void send(String userId, String message);
}

class EmailChannel implements NotificationChannel {
    public void send(String userId, String message) {
        System.out.println("email to " + userId + ": " + message);
    }
}

class SmsChannel implements NotificationChannel {
    public void send(String userId, String message) {
        System.out.println("sms to " + userId + ": " + message);
    }
}

class NotificationService {
    private final List<NotificationChannel> channels = new ArrayList<>();

    public void subscribe(NotificationChannel channel) { channels.add(channel); }

    public void notify(String userId, String message) {
        for (NotificationChannel channel : channels) channel.send(userId, message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class NotificationChannel {
public:
    virtual void send(const string& userId, const string& message) = 0;
    virtual ~NotificationChannel() = default;
};

class EmailChannel : public NotificationChannel {
public:
    void send(const string& userId, const string& message) override {
        cout << "email to " << userId << ": " << message << endl;
    }
};

class SmsChannel : public NotificationChannel {
public:
    void send(const string& userId, const string& message) override {
        cout << "sms to " << userId << ": " << message << endl;
    }
};

class NotificationService {
    vector<NotificationChannel*> channels;
public:
    void subscribe(NotificationChannel* channel) { channels.push_back(channel); }

    void notify(const string& userId, const string& message) {
        for (auto channel : channels) channel->send(userId, message);
    }
};

int main() {
    NotificationService notifications;
    EmailChannel email;
    SmsChannel sms;
    notifications.subscribe(&email);
    notifications.subscribe(&sms);
    notifications.notify("user_42", "Your order has shipped");
    // Adding WhatsApp later: notifications.subscribe(new WhatsAppChannel())

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public interface NotificationChannel
{
    void Send(string userId, string message);
}

public class EmailChannel : NotificationChannel
{
    public void Send(string userId, string message)
    {
        Console.WriteLine("email to " + userId + ": " + message);
    }
}

public class SmsChannel : NotificationChannel
{
    public void Send(string userId, string message)
    {
        Console.WriteLine("sms to " + userId + ": " + message);
    }
}

public class NotificationService
{
    private readonly List<NotificationChannel> channels = new List<NotificationChannel>();

    public void Subscribe(NotificationChannel channel) { channels.Add(channel); }

    public void Notify(string userId, string message)
    {
        foreach (NotificationChannel channel in channels) channel.Send(userId, message);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        NotificationService notifications = new NotificationService();
        notifications.Subscribe(new EmailChannel());
        notifications.Subscribe(new SmsChannel());
        notifications.Notify("user_42", "Your order has shipped");
    }
}
```

**go**

```go
package main

import "fmt"

type NotificationChannel interface {
	Send(userId, message string)
}

type EmailChannel struct{}

func (EmailChannel) Send(userId, message string) {
	fmt.Println("email to " + userId + ": " + message)
}

type SmsChannel struct{}

func (SmsChannel) Send(userId, message string) {
	fmt.Println("sms to " + userId + ": " + message)
}

type NotificationService struct {
	channels []NotificationChannel
}

func (s *NotificationService) Subscribe(channel NotificationChannel) {
	s.channels = append(s.channels, channel)
}

func (s *NotificationService) Notify(userId, message string) {
	for _, channel := range s.channels {
		channel.Send(userId, message)
	}
}

func main() {
	notifications := &NotificationService{}
	notifications.Subscribe(EmailChannel{})
	notifications.Subscribe(SmsChannel{})
	notifications.Notify("user_42", "Your order has shipped")
}

```

> **Why this matters**
> 
> Before this design, adding WhatsApp notifications would have meant editing an existing `if/else` chain inside `NotificationService`. After this design, it means writing one new class and calling `subscribe`. That is the entire point of LLD: decisions made here determine how painful every future change will be.

---

## 8. Switching Mental Gears Quickly

In real projects and in interviews, you often have to move between these two modes within the same conversation. Here is a practical checklist for making that switch deliberately instead of by accident.

1. If unsure which mode is expected, ask directly: "Should I focus on the overall architecture or on the class design for one part of it?"
2. Starting an HLD answer: open with scale numbers, requests per second, data size, read versus write ratio, before drawing anything.
3. Starting an LLD answer: open by listing the core nouns in the problem, the entities that will become classes, before writing any method.
4. While doing HLD, resist the urge to name a single method signature, that is premature.
5. While doing LLD, resist the urge to draw a load balancer or mention sharding, that is out of scope.
6. If you notice a class design forcing an awkward workaround, that is a signal to revisit the HLD decision, not to patch around it in code.

> HLD decides which boxes exist and how they talk. LLD decides what happens inside one box. Confusing the two wastes time in both directions.

---

## 9. Quick Recap

| Question | HLD | LLD |
|---|---|---|
| What is being designed | The whole system, its services and their connections | One component, its classes and their collaborations |
| Typical artifact | Architecture diagram | Class diagram or code skeleton |
| Typical interview prompt | Design Twitter, design an e commerce checkout | Design a parking lot, design a rate limiter class |
| Comes first or second | First, it sets the boundaries | Second, it fills in each boundary |
| Failure mode without it | Beautiful code with no coherent system around it | A clean architecture full of tangled, unmaintainable classes |

If you remember one sentence from this entire lesson, make it this: HLD decides what to build and how the pieces fit together, LLD decides how to build each piece well. Every topic in this course from here on is teaching you the LLD half, so keep asking yourself, as you go, which box would this class actually live inside.
