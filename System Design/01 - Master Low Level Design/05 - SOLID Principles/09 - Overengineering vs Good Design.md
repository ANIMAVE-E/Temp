# Overengineering vs Good Design

*Master Low Level Design › SOLID Principles*

Source: https://algorithmxlr8.io/lld/overengineering-vs-good-design

**Have you ever opened a small codebase and found five interfaces, three factories, and a configuration system, all to support one feature that will probably never change?**

That feeling, where the code seems far more elaborate than the problem it solves, is overengineering. It is easy to justify in the moment. It rarely pays off later.

Good design and overengineered design can look similar on the surface. Both use abstractions, both talk about "flexibility," both cite principles like SOLID. The difference is whether that structure is earning its keep right now, or whether it is a bet on a future that may never arrive.

This chapter walks through what overengineering actually looks like, why it costs more than it seems to, how to spot it early, and a simple heuristic you can use before adding the next layer of abstraction.

---

> **Overengineering** is solving a problem you do not have yet, at the cost of a problem you do have now.

## 1. What Overengineering Actually Looks Like

Overengineering is not "too much code" in a vague sense. It has a specific shape: abstraction, indirection, or configurability added ahead of an actual, demonstrated need.

![Flow showing extra layers added for a single implementation that never changes, ending in wasted abstraction](../images/overengineering-vs-good-design/1783499275479-422431337.png)

It shows up as an interface built for a class that will only ever have one implementation. A factory built to construct an object that is created in exactly one place. A plugin system for a feature the product has never asked to vary.

#### The Common Thread

In every case, the extra structure is justified by a future that has not happened yet. **"What if we need to swap the database later?"** **"What if we add a second payment provider?"** These are reasonable questions to ask. They are not, by themselves, reasons to build the abstraction today.

The tell is simple: if you removed the abstraction right now, would anything in the current system break or become harder to use? If the answer is no, the abstraction is not serving the present, only a hypothetical.

#### It Is Not the Same as Bad Code

Overengineered code is often clean, well-named, and well-tested. That is what makes it dangerous. It reads as "good practice" while quietly making the system harder to work with. Messy code announces its problems. Overengineered code hides them behind good intentions.

---

## 2. How Overengineering Differs From Good Design

Good design also uses abstraction. So the question is never "does this code have interfaces and layers," it is "do those interfaces and layers correspond to something real."

![Contrast between abstraction added after a change happened twice versus abstraction added for an imagined future change](../images/overengineering-vs-good-design/1783499277589-982366893.png)

#### Good Design Responds to Actual Change

Good design tends to show up in response to something that has already happened at least once: two payment providers exist, three report formats are requested, a rule has changed twice in the last quarter. The abstraction pays for itself because the variation is real.

#### Overengineering Anticipates Change That May Never Come

Overengineering shows up in response to something that might happen: "we might add a second provider one day," "we might want to swap this out." The abstraction is a guess, and guesses about future requirements are wrong more often than engineers like to admit.

| Question | Good design | Overengineering |
|---|---|---|
| What triggered the abstraction | An actual, observed need | A hypothetical, imagined need |
| Who benefits today | Current readers and maintainers | No one, until the hypothetical arrives |
| Cost paid | Small, matched to real variation | Ongoing, for variation that may not exist |
| Removing it | Would break real usage | Would change nothing today |

> **A Useful Reframe**
> 
> Good design is not "the most flexible design." It is the design that matches the shape of the problem you actually have, today, with room to grow only where growth is likely.

---

## 3. The Real Cost of Overengineering

Extra abstraction is never free, even when it looks harmless. The cost shows up in three places: reading, changing, and maintaining.

![Hub and spoke diagram showing one extra abstraction layer creating three costs: harder to read, harder to change, more to maintain](../images/overengineering-vs-good-design/1783499279198-559647452.png)

#### Harder to Read

A new engineer opening the codebase has to trace through an interface, a factory, and a configuration object before finding the one line that actually does the work. Every layer is a detour. Multiply that by every file in the system, and onboarding slows down for no functional gain.

#### Harder to Change

Ironically, the abstraction sold as "flexible" often makes the codebase less flexible in practice. Changing behavior now means touching an interface, its one implementation, and whatever wiring connects them, instead of just editing the one place the logic lives.

#### More to Maintain

Every interface, factory, and config flag is code that has to be tested, documented, and kept consistent as the system evolves. If it exists to serve a need that never materializes, that maintenance cost is pure overhead with nothing to show for it.

> 🧪 **Two Teams, Same Feature**
> 
> Team A builds a direct `TaxCalculator` class with one method. Team B builds an `ITaxStrategy` interface, a `TaxStrategyFactory`, and a config file listing which strategy to load, even though only one tax rule exists. Six months later, the tax rule changes once. Team A edits one method. Team B has to update the interface, the one implementation, the factory branch, and the config schema, then re-test all four.

---

## 4. Signs You Are Overengineering

Overengineering rarely announces itself. It usually hides behind reasonable-sounding language. These are the patterns worth watching for.

![Decision flow for the gut check test: delete the interface and see whether anything breaks today](../images/overengineering-vs-good-design/1783499281195-621465912.png)

#### Signs to Watch For

- **An interface with exactly one implementation, and no second one on the horizon.** If nothing ever swaps in, the interface is not doing polymorphism, it is just extra indirection.
- **Configuration options nobody sets.** A flag that has had the same default value since it was added is not flexibility, it is unused surface area.
- **"In case we need it later" as the only justification.** If that is the whole argument, there is no current requirement driving the design, only speculation.
- **A factory that only ever produces one type of object.** Factories earn their cost when there is real branching logic to hide, not when they wrap a single constructor call.
- **Design patterns applied before a second use case exists.** Patterns solve recurring problems. Applying one to a problem that has occurred exactly once is solving for a pattern that has not shown up yet.
- **Layers that pass data through unchanged.** A service that calls a manager that calls a helper that calls the actual function, with no logic added at any layer, is indirection without purpose.

#### A Quick Gut Check

Ask: "If I deleted this interface and called the concrete class directly, what would I lose today?" If the honest answer is nothing, you have found overengineering.

---

## 5. A Concrete Example: Notification Sending

Suppose a system needs to send a welcome email when a user signs up. There is exactly one channel, email, and no other channel is planned or requested.

#### The Overengineered Version

Here, a notification "framework" is built for a single email call: an interface, a factory, and a registry, even though only one implementation will ever exist.

**javascript**

```javascript
// Overengineered: interface + factory + registry for ONE implementation
class INotificationSender {
  send(user, message) {
    throw new Error('send() must be implemented');
  }
}

class EmailNotificationSender extends INotificationSender {
  send(user, message) {
    console.log(`Emailing ${user.email}: ${message}`);
  }
}

class NotificationSenderFactory {
  static registry = { email: EmailNotificationSender };

  static create(channel) {
    const SenderClass = NotificationSenderFactory.registry[channel];
    if (!SenderClass) throw new Error('Unknown channel: ' + channel);
    return new SenderClass();
  }
}

function sendWelcomeMessage(user) {
  const sender = NotificationSenderFactory.create('email');
  sender.send(user, 'Welcome aboard!');
}
```

**python**

```python
from abc import ABC, abstractmethod


class User:
    def __init__(self, email):
        self.email = email


# Overengineered: interface + factory + registry for ONE implementation
class INotificationSender(ABC):
    @abstractmethod
    def send(self, user, message):
        raise NotImplementedError


class EmailNotificationSender(INotificationSender):
    def send(self, user, message):
        print(f"Emailing {user.email}: {message}")


class NotificationSenderFactory:
    _registry = {"email": EmailNotificationSender}

    @staticmethod
    def create(channel):
        sender_class = NotificationSenderFactory._registry.get(channel)
        if sender_class is None:
            raise ValueError("Unknown channel: " + channel)
        return sender_class()


class WelcomeNotifier:
    def send_welcome_message(self, user):
        sender = NotificationSenderFactory.create("email")
        sender.send(user, "Welcome aboard!")


if __name__ == "__main__":
    user = User("alice@example.com")
    notifier = WelcomeNotifier()
    notifier.send_welcome_message(user)

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        User user = new User("alice@example.com");
        WelcomeNotifier notifier = new WelcomeNotifier();
        notifier.sendWelcomeMessage(user);
    }
}

// Overengineered: interface + factory + registry for ONE implementation
interface INotificationSender {
    void send(User user, String message);
}

class EmailNotificationSender implements INotificationSender {
    public void send(User user, String message) {
        System.out.println("Emailing " + user.getEmail() + ": " + message);
    }
}

class NotificationSenderFactory {
    static INotificationSender create(String channel) {
        if (channel.equals("email")) {
            return new EmailNotificationSender();
        }
        throw new IllegalArgumentException("Unknown channel: " + channel);
    }
}

class WelcomeNotifier {
    void sendWelcomeMessage(User user) {
        INotificationSender sender = NotificationSenderFactory.create("email");
        sender.send(user, "Welcome aboard!");
    }
}

class User {
    private String email;
    User(String email) { this.email = email; }
    String getEmail() { return email; }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
#include <stdexcept>

class User {
public:
    explicit User(std::string email) : email_(std::move(email)) {}
    const std::string& getEmail() const { return email_; }
private:
    std::string email_;
};

// Overengineered: interface + factory + registry for ONE implementation
class INotificationSender {
public:
    virtual ~INotificationSender() = default;
    virtual void send(const User& user, const std::string& message) = 0;
};

class EmailNotificationSender : public INotificationSender {
public:
    void send(const User& user, const std::string& message) override {
        std::cout << "Emailing " << user.getEmail() << ": " << message << std::endl;
    }
};

class NotificationSenderFactory {
public:
    static std::unique_ptr<INotificationSender> create(const std::string& channel) {
        if (channel == "email") {
            return std::make_unique<EmailNotificationSender>();
        }
        throw std::invalid_argument("Unknown channel: " + channel);
    }
};

class WelcomeNotifier {
public:
    void sendWelcomeMessage(const User& user) {
        auto sender = NotificationSenderFactory::create("email");
        sender->send(user, "Welcome aboard!");
    }
};

int main() {
    User user("alice@example.com");
    WelcomeNotifier notifier;
    notifier.sendWelcomeMessage(user);
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        User user = new User("alice@example.com");
        WelcomeNotifier notifier = new WelcomeNotifier();
        notifier.SendWelcomeMessage(user);
    }
}

interface INotificationSender
{
    void Send(User user, string message);
}

class EmailNotificationSender : INotificationSender
{
    public void Send(User user, string message)
    {
        Console.WriteLine("Emailing " + user.Email + ": " + message);
    }
}

static class NotificationSenderFactory
{
    public static INotificationSender Create(string channel)
    {
        if (channel == "email")
        {
            return new EmailNotificationSender();
        }
        throw new ArgumentException("Unknown channel: " + channel);
    }
}

class WelcomeNotifier
{
    public void SendWelcomeMessage(User user)
    {
        INotificationSender sender = NotificationSenderFactory.Create("email");
        sender.Send(user, "Welcome aboard!");
    }
}

class User
{
    private readonly string email;

    public User(string email)
    {
        this.email = email;
    }

    public string Email
    {
        get { return email; }
    }
}

```

**go**

```go
package main

import "fmt"

type INotificationSender interface {
	Send(user *User, message string)
}

type EmailNotificationSender struct{}

func (e *EmailNotificationSender) Send(user *User, message string) {
	fmt.Println("Emailing " + user.GetEmail() + ": " + message)
}

type NotificationSenderFactory struct{}

func (NotificationSenderFactory) Create(channel string) INotificationSender {
	if channel == "email" {
		return &EmailNotificationSender{}
	}
	panic("Unknown channel: " + channel)
}

type WelcomeNotifier struct{}

func (w *WelcomeNotifier) SendWelcomeMessage(user *User) {
	sender := NotificationSenderFactory{}.Create("email")
	sender.Send(user, "Welcome aboard!")
}

type User struct {
	email string
}

func NewUser(email string) *User {
	return &User{email: email}
}

func (u *User) GetEmail() string {
	return u.email
}

func main() {
	user := NewUser("alice@example.com")
	notifier := &WelcomeNotifier{}
	notifier.SendWelcomeMessage(user)
}

```

#### The Simple, Direct Version

This version does exactly the same job, with no abstraction the code does not currently need. If a second channel ever becomes a real requirement, an interface can be introduced then, informed by what that second channel actually needs.

**javascript**

```javascript
// Simple and direct: does the one job the system actually needs
function sendWelcomeEmail(user) {
  console.log(`Emailing ${user.email}: Welcome aboard!`);
}
```

**python**

```python
class WelcomeNotifier:
    def send_welcome_email(self, user):
        print(f"Emailing {user.get_email()}: Welcome aboard!")


class User:
    def __init__(self, email):
        self._email = email

    def get_email(self):
        return self._email


def main():
    user = User("alice@example.com")
    notifier = WelcomeNotifier()
    notifier.send_welcome_email(user)


if __name__ == "__main__":
    main()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        User user = new User("alice@example.com");
        WelcomeNotifier notifier = new WelcomeNotifier();
        notifier.sendWelcomeEmail(user);
    }
}

// Simple and direct: does the one job the system actually needs
class WelcomeNotifier {
    void sendWelcomeEmail(User user) {
        System.out.println("Emailing " + user.getEmail() + ": Welcome aboard!");
    }
}

class User {
    private String email;
    User(String email) { this.email = email; }
    String getEmail() { return email; }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>

class User {
public:
    explicit User(std::string email) : email_(std::move(email)) {}
    const std::string& getEmail() const { return email_; }
private:
    std::string email_;
};

class WelcomeNotifier {
public:
    void sendWelcomeEmail(const User& user) {
        std::cout << "Emailing " << user.getEmail() << ": Welcome aboard!" << std::endl;
    }
};

int main() {
    User user("alice@example.com");
    WelcomeNotifier notifier;
    notifier.sendWelcomeEmail(user);
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        User user = new User("alice@example.com");
        WelcomeNotifier notifier = new WelcomeNotifier();
        notifier.SendWelcomeEmail(user);
    }
}

class WelcomeNotifier
{
    public void SendWelcomeEmail(User user)
    {
        Console.WriteLine("Emailing " + user.Email + ": Welcome aboard!");
    }
}

class User
{
    private readonly string email;

    public User(string email)
    {
        this.email = email;
    }

    public string Email
    {
        get { return email; }
    }
}

```

**go**

```go
package main

import "fmt"

type WelcomeNotifier struct{}

func (w *WelcomeNotifier) SendWelcomeEmail(user *User) {
	fmt.Println("Emailing " + user.GetEmail() + ": Welcome aboard!")
}

type User struct {
	email string
}

func NewUser(email string) *User {
	return &User{email: email}
}

func (u *User) GetEmail() string {
	return u.email
}

func main() {
	user := NewUser("alice@example.com")
	notifier := &WelcomeNotifier{}
	notifier.SendWelcomeEmail(user)
}

```

> **Why This Matters**
> 
> The direct version is not "less designed." It is scoped correctly to the one real requirement. When a second channel actually shows up, the refactor to introduce an interface takes minutes and is informed by real constraints instead of guesses.

---

## 6. Visualizing the Difference

The diagram below contrasts the two designs from the notification example. The simple design has one clear path from client to behavior. The overengineered design adds three layers that all exist to support a single, unchanging implementation.

![Simple direct design compared to an overengineered design with unnecessary factory and interface layers](../images/overengineering-vs-good-design/1783494214568-893602478.png)

Every extra box in that diagram is something a reader has to open, understand, and trust before they can be confident about what the code actually does. None of those boxes are earning their place, because there is still only one implementation behind them.

---

## 7. When SOLID Gets Chased for Its Own Sake

SOLID principles exist to solve real problems: fragile change, tangled responsibilities, brittle dependencies. Overengineering often happens when a principle is applied because it is a principle, not because the problem it solves is present.

#### Single Responsibility, Taken Too Far

Splitting a class because it has "more than one reason to change" is useful when those reasons actually change independently and often. Splitting a five-line class into three one-line classes because the name technically covers two nouns adds files and imports without adding clarity.

#### Open/Closed, Applied Prematurely

Open/Closed is valuable once a class has shown a pattern of similar extensions. Building strategy objects and extension points before the first variation has ever been requested is designing for extensibility nobody has asked to use.

#### Liskov Substitution, Invoked Without Substitutes

Liskov substitution matters when multiple subtypes genuinely stand in for a base type. Creating a base class and a single subclass "to respect Liskov" when no second subclass exists is applying the letter of the principle with none of its benefit.

#### Interface Segregation, Over-Sliced

Splitting one interface into five narrow interfaces is helpful when different clients genuinely need different slices. When every client uses every method anyway, the split adds files to navigate without reducing any real coupling.

#### Dependency Inversion, Without a Second Dependency

Depending on an abstraction instead of a concrete class is powerful when there is a real reason to swap implementations, such as testing with a fake or supporting two providers. Injecting an abstract dependency that has exactly one concrete implementation, forever, is ceremony without the payoff.

> **The Root Cause**
> 
> SOLID describes properties that emerge from solving real problems well. Treating it as a checklist to satisfy, rather than a set of tools to reach for when their specific problem shows up, is one of the most common paths into overengineering.

---

## 8. A Practical Heuristic for When Flexibility Is Worth It

You cannot avoid every judgment call, but a few concrete questions make the decision much less subjective.

![Rule of three flow showing progression from direct code through a second duplicate case to a confirmed pattern that justifies generalizing](../images/overengineering-vs-good-design/1783499282734-896010751.png)

#### Ask These Before Adding an Abstraction

1. Has this varied at least twice already, or is it varying based on a guess about the future?
2. If I skip the abstraction now, how expensive is it really to add later, once the second case shows up?
3. Is anyone asking for this flexibility today, or am I the only one imagining they might?
4. Does the abstraction make the current, single case harder to read for people who will touch it before the hypothetical case ever arrives?

#### The Rule of Three

A common, useful rule: wait until you have three real instances of a variation before generalizing it into an abstraction. One instance is a fact. Two instances might be a coincidence. Three instances is usually a pattern worth naming and supporting properly.

#### Prefer Cheap Reversibility Over Expensive Foresight

Instead of trying to predict every future requirement, favor code that is easy to change later: small functions, clear names, low coupling. That kind of simplicity is what actually makes future changes cheap, more reliably than a speculative abstraction layer built today.

**✅ Pros**

- Simple code is easy to refactor once a real second case appears
- Less code means less to read, test, and maintain in the meantime
- Abstractions introduced later are shaped by real requirements, not guesses

**❌ Cons**

- Occasionally you pay a small refactor cost when the second case does show up
- Requires discipline to resist adding "just in case" structure

> **Practical Heuristic**
> 
> Add flexibility when the cost of being wrong about needing it is low, and skip it when the cost of carrying unused structure is higher than the cost of refactoring later.

---

## 9. What Good Design Looks Like Once You Strip the Excess

Good design, once you take away unnecessary layers, usually looks almost boring. Classes have one clear reason to exist. Functions do what their name says and nothing more. There is no interface unless there are, or will very shortly be, at least two implementations.

#### It Still Uses Abstraction, Just Sparingly

This does not mean avoiding interfaces or patterns altogether. It means reaching for them when a real, current problem calls for them, such as needing to test against a fake dependency, or genuinely supporting two providers today.

#### It Reads Like the Problem, Not Like a Framework

A good sign of well-scoped design is that a new reader can describe what the code does using the same words used to describe the business problem, without first learning a private vocabulary of factories, providers, and strategies invented for a single case.

---

## 10. Bringing It Together

Overengineering and good design can both use the language of flexibility, patterns, and SOLID principles. What separates them is whether the structure is responding to something real, happening now, or to something imagined, that may never happen.

The cost of getting this wrong is not dramatic on any single day. It shows up slowly, in the extra minutes it takes to read a file, the extra files you have to touch for a one-line change, and the tests you have to keep green for behavior nobody actually uses.

The next time you reach for an interface, a factory, or a configuration flag, pause and ask what problem it solves today. If the honest answer is "none yet," write the simple version instead. You can always add the abstraction later, once the real need shows up, and by then you will know exactly what shape it should take.

> The best time to add an abstraction is right after you needed it a second time, not right before you might need it once.
