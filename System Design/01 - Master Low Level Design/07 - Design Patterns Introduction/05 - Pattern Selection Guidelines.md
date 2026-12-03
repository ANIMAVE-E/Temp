# Pattern Selection Guidelines

*Master Low Level Design › Design Patterns Introduction*

Source: https://algorithmxlr8.io/lld/pattern-selection-guidelines

## Closing the Loop on Pattern Introduction

We have spent this module talking about what design patterns are, why they exist, and how they help us name recurring shapes in code.

Before we go deep into Creational, Structural, and Behavioral patterns one family at a time, it is worth pausing on a more practical question.

Given a real problem sitting in front of you, how do you actually decide which pattern, if any, applies.

This lesson is a short decision framework for exactly that. Think of it as a compass you carry into the next few modules, not a rulebook.

> A pattern is not something you reach for because it is elegant. It is something you reach for because something in your system genuinely varies and needs a name.

That single sentence is the filter behind almost every good pattern decision. Keep it in mind as we go.

## 1. Why You Need a Decision Framework at All

New pattern learners tend to swing between two extremes.

Either they see patterns everywhere and wrap every class in a Factory and a Strategy, or they see patterns nowhere and write flat procedural code even when a pattern would clearly help.

Both extremes come from the same root cause, which is skipping the diagnostic step and jumping straight to a solution.

> **The core habit**
> 
> Always name what is varying before you name which pattern to use. The variation comes first, the pattern comes second.

A decision framework forces you to slow down for thirty seconds and ask a few sharp questions before you touch any pattern name.

Those thirty seconds save hours of unnecessary abstraction later, and they are the entire subject of this lesson.

## 2. Questions to Ask First

![Flow showing the three diagnostic questions narrowing down to a pattern family](../images/pattern-selection-guidelines/1783499322369-131477802.png)

#### Question One: What Is Actually Varying Here

Every pattern exists to isolate one axis of change from the rest of the system.

Before naming a pattern, name the axis. Is it the type of object being created, the algorithm being run, the structure of a hierarchy, or the way two components talk.

If you cannot describe the variation in one plain sentence, you are not ready to pick a pattern yet.

#### Question Two: Is This Variation Likely More Than Once

A single, permanent choice does not need a pattern. Patterns earn their keep when a decision point will be revisited, extended, or swapped again.

If a piece of logic has changed twice already, or you can already picture a third variant on the roadmap, that is a strong signal.

If it has never changed and probably never will, plain code beats an early abstraction.

#### Question Three: Does This Need to Be Swappable at Runtime

Some variation is fixed at compile time or deployment time. Other variation must flip while the program is running, based on user input, configuration, or state.

Runtime swappability usually points toward object composition, such as Strategy or State, rather than compile time constructs like generics or subclassing.

1. Name the axis of variation in one sentence
2. Check whether it repeats or is a one-off decision
3. Check whether it must change at runtime or only at build time
4. Only then look for a pattern that matches the answer

> **A useful gut check**
> 
> If you can solve the problem with a single well-named function and no new classes, do that first. Patterns should remove complexity, not add ceremony.

## 3. From Variation to Pattern Family, Visually

The three questions above collapse into a simple routing decision. Once you know the category of variation, you already know which family of patterns to search inside.

![Decision flow from what is varying to Creational, Structural, or Behavioral pattern family](../images/pattern-selection-guidelines/1783494283984-292994168.png)

Notice that the diagram never tells you the exact pattern. It only narrows the search from dozens of patterns down to a handful.

That narrowing is most of the work. Picking the exact pattern inside a family is comparatively easy once you know which family to look in.

## 4. Quick Reference: Problem Type to Pattern Family

Here is a compact table you can return to whenever you are unsure where to start looking.

![Diagram mapping observed variation to the Creational, Structural, and Behavioral families with one example pattern each](../images/pattern-selection-guidelines/1783499324602-904160618.png)

| Problem You Are Facing | Likely Pattern Family | Example Pattern |
|---|---|---|
| Object creation needs flexibility or hides construction complexity | Creational | Factory Method |
| Building a complex object step by step with optional parts | Creational | Builder |
| Exactly one instance must exist and be globally reachable | Creational | Singleton |
| Cloning existing objects is cheaper than building new ones | Creational | Prototype |
| Two incompatible interfaces need to work together | Structural | Adapter |
| Adding responsibilities to an object without subclassing | Structural | Decorator |
| Treating individual objects and groups of objects the same way | Structural | Composite |
| Simplifying a complicated subsystem behind one entry point | Structural | Facade |
| Swapping an algorithm or policy at runtime | Behavioral | Strategy |
| Notifying many dependents when one object changes | Behavioral | Observer |
| An object behaves differently depending on internal state | Behavioral | State |
| Encapsulating a request as an object you can queue or undo | Behavioral | Command |

This table is deliberately incomplete. Its job is to get you into the right neighborhood, not to replace the deep dive each pattern gets in its own module.

## 5. A Worked Decision: Notification Delivery

#### The Scenario

Imagine an order system that must notify a customer after checkout. Today it sends an email. Product wants SMS soon, and push notifications after that.

Applying question one, what varies is the delivery channel, not the fact that a notification happens at all.

Applying question two, this has already grown from one channel to a planned three, so it is not a one-off.

Applying question three, the channel could plausibly be chosen per user preference at runtime, which strengthens the case further.

That combination points squarely at the Behavioral family, and specifically at Strategy, since we are swapping an algorithm, in this case a delivery algorithm, behind one interface.

![Diagram summarizing the notification delivery reasoning chain from varying channel to the Strategy pattern](../images/pattern-selection-guidelines/1783499326561-591983833.png)

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderNotifier notifier = new OrderNotifier(new SmsSender());
        notifier.notify(new Order("ORD-42"));
    }
}

class Order {
    private final String id;

    Order(String id) {
        this.id = id;
    }

    String getId() {
        return id;
    }
}

interface NotificationSender {
    void send(Order order);
}

class EmailSender implements NotificationSender {
    public void send(Order order) {
        System.out.println("Emailing order confirmation for " + order.getId());
    }
}

class SmsSender implements NotificationSender {
    public void send(Order order) {
        System.out.println("Texting order confirmation for " + order.getId());
    }
}

class OrderNotifier {
    private final NotificationSender sender;

    OrderNotifier(NotificationSender sender) {
        this.sender = sender;
    }

    void notify(Order order) {
        sender.send(order);
    }
}
```

**python**

```python
class Order:
    def __init__(self, order_id):
        self.order_id = order_id

    def get_id(self):
        return self.order_id


class EmailSender:
    def send(self, order):
        print(f"Emailing order confirmation for {order.get_id()}")


class SmsSender:
    def send(self, order):
        print(f"Texting order confirmation for {order.get_id()}")


class OrderNotifier:
    def __init__(self, sender):
        self.sender = sender

    def notify(self, order):
        self.sender.send(order)


def main():
    notifier = OrderNotifier(SmsSender())
    notifier.notify(Order("ORD-42"))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
using namespace std;

class Order {
public:
    string id;
    Order(string id) : id(id) {}
};

class NotificationSender {
public:
    virtual void send(const Order& order) = 0;
    virtual ~NotificationSender() {}
};

class EmailSender : public NotificationSender {
public:
    void send(const Order& order) override {
        cout << "Emailing order confirmation for " << order.id << endl;
    }
};

class SmsSender : public NotificationSender {
public:
    void send(const Order& order) override {
        cout << "Texting order confirmation for " << order.id << endl;
    }
};

class OrderNotifier {
private:
    shared_ptr<NotificationSender> sender;
public:
    OrderNotifier(shared_ptr<NotificationSender> sender) : sender(sender) {}
    void notify(const Order& order) {
        sender->send(order);
    }
};

int main() {
    OrderNotifier notifier(make_shared<SmsSender>());
    notifier.notify(Order("ORD-42"));
    return 0;
}
```

**csharp**

```csharp
using System;

public class Order
{
    private readonly string id;

    public Order(string id)
    {
        this.id = id;
    }

    public string GetId()
    {
        return id;
    }
}

public interface INotificationSender
{
    void Send(Order order);
}

public class EmailSender : INotificationSender
{
    public void Send(Order order)
    {
        Console.WriteLine("Emailing order confirmation for " + order.GetId());
    }
}

public class SmsSender : INotificationSender
{
    public void Send(Order order)
    {
        Console.WriteLine("Texting order confirmation for " + order.GetId());
    }
}

public class OrderNotifier
{
    private readonly INotificationSender sender;

    public OrderNotifier(INotificationSender sender)
    {
        this.sender = sender;
    }

    public void Notify(Order order)
    {
        sender.Send(order);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        OrderNotifier notifier = new OrderNotifier(new SmsSender());
        notifier.Notify(new Order("ORD-42"));
    }
}
```

**go**

```go
package main

import "fmt"

type Order struct {
	id string
}

func NewOrder(id string) *Order {
	return &Order{id: id}
}

func (o *Order) GetID() string {
	return o.id
}

type NotificationSender interface {
	Send(order *Order)
}

type EmailSender struct{}

func (EmailSender) Send(order *Order) {
	fmt.Println("Emailing order confirmation for " + order.GetID())
}

type SmsSender struct{}

func (SmsSender) Send(order *Order) {
	fmt.Println("Texting order confirmation for " + order.GetID())
}

type OrderNotifier struct {
	sender NotificationSender
}

func NewOrderNotifier(sender NotificationSender) *OrderNotifier {
	return &OrderNotifier{sender: sender}
}

func (n *OrderNotifier) Notify(order *Order) {
	n.sender.Send(order)
}

func main() {
	notifier := NewOrderNotifier(SmsSender{})
	notifier.Notify(NewOrder("ORD-42"))
}
```

Notice that the code never mentions the word Strategy. The pattern name is a label we apply after recognizing the shape, not something we type first.

> 🧪 **Why not an if/else chain**
> 
> A single if/else on channel type works fine for two channels. Once push notifications, retries, and per-user preferences join in, the conditional grows tangled. Strategy keeps each channel isolated and testable on its own.

## 6. A Worked Decision: Reading Configuration Files

#### The Scenario

A tool needs to load configuration that might arrive as JSON today, and YAML or environment variables later, depending on deployment.

Question one: what varies is how a compatible configuration object gets built from different raw formats.

Question two: yes, this has already been asked for twice by different teams, so it repeats.

Question three: the exact format is usually known at startup, not mid run, so runtime swapping matters less here than in the notification example.

This combination points to the Creational family, specifically something like Factory Method, since the goal is producing a consistent configuration object from varying construction paths.

![Diagram summarizing the configuration loading reasoning chain from varying raw format to the Factory Method pattern](../images/pattern-selection-guidelines/1783499329226-687681526.png)

**java**

```java
public class Main {
    public static void main(String[] args) {
        ConfigLoader loader = ConfigLoaderFactory.create("json");
        Config config = loader.load("{\"port\": 8080}");
        System.out.println("Loaded " + config.getFormat() + " config with port " + config.getPort());
    }
}

class Config {
    private final String format;
    private final int port;

    private Config(String format, int port) {
        this.format = format;
        this.port = port;
    }

    static Config fromJson(String raw) {
        return new Config("json", readPort(raw));
    }

    static Config fromYaml(String raw) {
        return new Config("yaml", readPort(raw));
    }

    private static int readPort(String raw) {
        StringBuilder digits = new StringBuilder();
        for (char c : raw.toCharArray()) {
            if (Character.isDigit(c)) {
                digits.append(c);
            }
        }
        return digits.length() == 0 ? 0 : Integer.parseInt(digits.toString());
    }

    String getFormat() {
        return format;
    }

    int getPort() {
        return port;
    }
}

interface ConfigLoader {
    Config load(String raw);
}

class JsonConfigLoader implements ConfigLoader {
    public Config load(String raw) {
        return Config.fromJson(raw);
    }
}

class YamlConfigLoader implements ConfigLoader {
    public Config load(String raw) {
        return Config.fromYaml(raw);
    }
}

class ConfigLoaderFactory {
    static ConfigLoader create(String format) {
        switch (format) {
            case "json": return new JsonConfigLoader();
            case "yaml": return new YamlConfigLoader();
            default: throw new IllegalArgumentException("Unsupported format: " + format);
        }
    }
}
```

**python**

```python
class Config:
    def __init__(self, fmt, port):
        self.fmt = fmt
        self.port = port

    @staticmethod
    def from_json(raw):
        return Config("json", Config._read_port(raw))

    @staticmethod
    def from_yaml(raw):
        return Config("yaml", Config._read_port(raw))

    @staticmethod
    def _read_port(raw):
        digits = "".join(c for c in raw if c.isdigit())
        return int(digits) if digits else 0

    def get_format(self):
        return self.fmt

    def get_port(self):
        return self.port


class JsonConfigLoader:
    def load(self, raw):
        return Config.from_json(raw)


class YamlConfigLoader:
    def load(self, raw):
        return Config.from_yaml(raw)


class ConfigLoaderFactory:
    @staticmethod
    def create(fmt):
        if fmt == "json":
            return JsonConfigLoader()
        if fmt == "yaml":
            return YamlConfigLoader()
        raise ValueError(f"Unsupported format: {fmt}")


def main():
    loader = ConfigLoaderFactory.create("json")
    config = loader.load('{"port": 8080}')
    print(f"Loaded {config.get_format()} config with port {config.get_port()}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
#include <stdexcept>
#include <cctype>
using namespace std;

class Config {
private:
    string format;
    int port;

    Config(const string& format, int port) : format(format), port(port) {}

    static int readPort(const string& raw) {
        string digits;
        for (char c : raw) {
            if (isdigit(static_cast<unsigned char>(c))) {
                digits += c;
            }
        }
        return digits.empty() ? 0 : stoi(digits);
    }

public:
    static Config fromJson(const string& raw) {
        return Config("json", readPort(raw));
    }

    static Config fromYaml(const string& raw) {
        return Config("yaml", readPort(raw));
    }

    string getFormat() const {
        return format;
    }

    int getPort() const {
        return port;
    }
};

class ConfigLoader {
public:
    virtual Config load(const string& raw) = 0;
    virtual ~ConfigLoader() {}
};

class JsonConfigLoader : public ConfigLoader {
public:
    Config load(const string& raw) override {
        return Config::fromJson(raw);
    }
};

class YamlConfigLoader : public ConfigLoader {
public:
    Config load(const string& raw) override {
        return Config::fromYaml(raw);
    }
};

class ConfigLoaderFactory {
public:
    static shared_ptr<ConfigLoader> create(const string& format) {
        if (format == "json") return make_shared<JsonConfigLoader>();
        if (format == "yaml") return make_shared<YamlConfigLoader>();
        throw invalid_argument("Unsupported format: " + format);
    }
};

int main() {
    shared_ptr<ConfigLoader> loader = ConfigLoaderFactory::create("json");
    Config config = loader->load("{\"port\": 8080}");
    cout << "Loaded " << config.getFormat() << " config with port " << config.getPort() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Text;

public class Config
{
    private readonly string format;
    private readonly int port;

    private Config(string format, int port)
    {
        this.format = format;
        this.port = port;
    }

    public static Config FromJson(string raw)
    {
        return new Config("json", ReadPort(raw));
    }

    public static Config FromYaml(string raw)
    {
        return new Config("yaml", ReadPort(raw));
    }

    private static int ReadPort(string raw)
    {
        StringBuilder digits = new StringBuilder();
        foreach (char c in raw)
        {
            if (char.IsDigit(c))
            {
                digits.Append(c);
            }
        }
        return digits.Length == 0 ? 0 : int.Parse(digits.ToString());
    }

    public string GetFormat()
    {
        return format;
    }

    public int GetPort()
    {
        return port;
    }
}

public interface IConfigLoader
{
    Config Load(string raw);
}

public class JsonConfigLoader : IConfigLoader
{
    public Config Load(string raw)
    {
        return Config.FromJson(raw);
    }
}

public class YamlConfigLoader : IConfigLoader
{
    public Config Load(string raw)
    {
        return Config.FromYaml(raw);
    }
}

public class ConfigLoaderFactory
{
    public static IConfigLoader Create(string format)
    {
        switch (format)
        {
            case "json": return new JsonConfigLoader();
            case "yaml": return new YamlConfigLoader();
            default: throw new ArgumentException("Unsupported format: " + format);
        }
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        IConfigLoader loader = ConfigLoaderFactory.Create("json");
        Config config = loader.Load("{\"port\": 8080}");
        Console.WriteLine("Loaded " + config.GetFormat() + " config with port " + config.GetPort());
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

type Config struct {
	format string
	port   int
}

func readPort(raw string) int {
	digits := ""
	for _, c := range raw {
		if c >= '0' && c <= '9' {
			digits += string(c)
		}
	}
	if digits == "" {
		return 0
	}
	port, err := strconv.Atoi(digits)
	if err != nil {
		return 0
	}
	return port
}

func ConfigFromJSON(raw string) *Config {
	return &Config{format: "json", port: readPort(raw)}
}

func ConfigFromYAML(raw string) *Config {
	return &Config{format: "yaml", port: readPort(raw)}
}

func (c *Config) GetFormat() string {
	return c.format
}

func (c *Config) GetPort() int {
	return c.port
}

type ConfigLoader interface {
	Load(raw string) *Config
}

type JsonConfigLoader struct{}

func (JsonConfigLoader) Load(raw string) *Config {
	return ConfigFromJSON(raw)
}

type YamlConfigLoader struct{}

func (YamlConfigLoader) Load(raw string) *Config {
	return ConfigFromYAML(raw)
}

type ConfigLoaderFactory struct{}

func (ConfigLoaderFactory) Create(format string) (ConfigLoader, error) {
	switch format {
	case "json":
		return JsonConfigLoader{}, nil
	case "yaml":
		return YamlConfigLoader{}, nil
	default:
		return nil, fmt.Errorf("Unsupported format: %s", format)
	}
}

func main() {
	loader, err := ConfigLoaderFactory{}.Create("json")
	if err != nil {
		fmt.Println(err)
		return
	}
	config := loader.Load("{\"port\": 8080}")
	fmt.Printf("Loaded %s config with port %d\n", config.GetFormat(), config.GetPort())
}
```

The factory hides the branching logic behind one call, and every caller gets back the same shape of object regardless of the original format.

Compare this to the notification example. There the variation lived in ongoing behavior. Here the variation lives in a one time construction step.

> **Spotting the difference**
> 
> Creational patterns answer "how do I build this correctly." Behavioral patterns answer "how do I let this act differently." Structural patterns answer "how do I connect or reshape these pieces." Keep those three verbs in mind: build, act, connect.

---

## 7. A Short Self-Check Before You Commit

Before writing the first line of a pattern implementation, run through a short checklist.

This takes less than a minute and catches most premature abstraction before it costs you anything.

#### The Checklist

1. Can I state the varying axis in one plain sentence
2. Have I seen this variation happen at least twice, or do I have strong evidence it will
3. Do I know whether the choice needs to change at runtime or only at deploy time
4. Does the quick reference table point me toward one family, not three
5. Would a plain function or a simple if statement genuinely be harder to maintain than the pattern

If you answer yes to most of these, you are picking a pattern for the right reasons.

If you are answering mostly no, it is worth writing the plain version first and revisiting the pattern once the variation actually shows up.

#### A Note on Refactoring Toward a Pattern

You rarely need to guess a pattern correctly on the first attempt.

A common and healthy workflow is to write the simplest working code, notice the variation repeating a second or third time, and only then refactor toward the matching pattern.

> **Refactor, do not predict**
> 
> It is easier and safer to refactor plain code into a pattern once the need is proven than to predict the need up front and guess wrong.

---

## 8. Common Mistakes When Picking a Pattern

Even with a framework, a few habits derail pattern selection. Watching for them is as useful as the framework itself.

![Diagram showing three common mistakes all leading to a wrong or premature abstraction](../images/pattern-selection-guidelines/1783499331273-441181224.png)

#### Forcing a Pattern to Fit

If you decide you want to use Observer before you understand what varies, you will bend the problem to fit the pattern instead of the other way around.

#### Confusing Structural Similarity With the Same Problem

Two problems can look similar on the surface, one object depending on another, while the actual variation differs completely. Always re-run the three questions per problem.

#### Applying Patterns to Code That Never Changes

If a piece of logic has been stable for years and has no realistic path to changing, wrapping it in a pattern only adds indirection.

**✅ Pros**

- A framework gives you a repeatable, shared vocabulary for design discussions
- Asking the three questions catches over-engineering before it is written
- Mapping problems to families narrows a large catalog down to a short list quickly

**❌ Cons**

- A framework can be applied too rigidly and treated as a checklist rather than judgment
- Some problems genuinely combine two families and will not sort neatly into one row
- Junior engineers may quote the framework without understanding the underlying trade-offs

## 9. How This Framework Connects to the Next Modules

Every pattern you meet from here forward will map back to one row in the quick reference table above.

When a module introduces Factory Method or Builder, revisit question one, what is varying, and confirm it matches the Creational description of flexible or staged construction.

When a module introduces Adapter or Composite, confirm the variation is really about structure or compatibility, not behavior.

When a module introduces Strategy, Observer, or State, confirm the variation is about behavior changing over time or across contexts.

> **How to use this while learning**
> 
> As you read each new pattern, pause and ask whether you would have found it using the three questions and the table on your own. If yes, the pattern will stick. If no, come back to this lesson and see which question you skipped.

This checking habit turns pattern learning from memorizing names into recognizing shapes, which is the actual skill worth keeping long after the names are forgotten.

## 10. Guidance, Not a Rigid Formula

One last caution before we move on. Everything in this lesson is a heuristic, not a proof.

Real systems occasionally blend families, or need a pattern that only makes sense once you see the deeper mechanics in its dedicated module.

Treat the three questions and the reference table as a first pass that gets you eighty percent of the way to the right idea, then let the depth of the upcoming modules refine the rest.

> Frameworks like this one exist to speed up judgment, not replace it.

With that mindset in place, we are ready to leave the introduction behind.

#### What Comes Next

The next module opens with Creational patterns, starting from the simplest object creation problems and building up to more flexible construction strategies.

You will meet Factory Method and Abstract Factory first, then Builder for staged construction, followed by Singleton and Prototype.

After that we move into Structural patterns, where the focus shifts to composing and adapting objects that already exist rather than creating new ones.

Adapter, Decorator, Composite, and Facade all live in that module, each solving a different flavor of the same underlying question, how do existing pieces fit together cleanly.

Finally we close with Behavioral patterns, covering the many ways objects can communicate and vary their responsibilities at runtime.

Strategy, Observer, Command, and State will each map directly back to the Behavioral row in the quick reference table from this lesson.

Keep this lesson bookmarked. You will likely reread it once or twice as each new pattern lands, and it will make more sense each time.

Good luck, and enjoy the deep dive ahead.
