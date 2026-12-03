# Bridge

*Master Low Level Design › Structural Design Patterns*

Source: https://algorithmxlr8.io/lld/bridge

The Bridge Design Pattern is a structural pattern that lets you separate an abstraction from its implementation, allowing both sides to evolve independently without affecting each other.

> The **Bridge Design Pattern **is a structural pattern that **separates an abstraction from its implementation**, so **both can change independently without affecting each other**.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245783288-c16baf34.png

- Your classes grow across two independent dimensions (e.g., vehicle vs. engine type, notification vs. delivery channel).
- You want to escape an ever-growing inheritance tree that keeps multiplying with every new combination.
- You need to swap different implementations at runtime without rewriting your core logic.

The Bridge Pattern divides your design into two focused hierarchies:

- One for the abstraction (e.g., remote control, payment gateway)
- One for the implementation (e.g., device, payment processor)

These two hierarchies are connected through composition (not inheritance) giving you the freedom to mix and match either side without touching the other.

---

## 1. The Problem: Sending Notifications

Imagine you're building a notification system for an app. It needs to send alerts to users through different delivery channels:

- Email: for formal, detailed messaging
- SMS: for short, instant alerts

Now, you need to handle:

- Sending different notification types (e.g., `AlertNotification`, `ReminderNotification`)
- Supporting multiple channels (e.g., `EmailSender`, `SmsSender`)

---

##### Basic Approach: Creating a Subclass for Every Combination

The first instinct might be to just subclass everything:

**javascript**

```javascript
abstract class Notification {
    public abstract void send();
}

// Alert variants
class EmailAlert extends Notification {
    public void send() {
        System.out.println("Sending Alert via EMAIL");
    }
}

class SmsAlert extends Notification {
    public void send() {
        System.out.println("Sending Alert via SMS");
    }
}

// Reminder variants
class EmailReminder extends Notification {
    public void send() {
        System.out.println("Sending Reminder via EMAIL");
    }
}

class SmsReminder extends Notification {
    public void send() {
        System.out.println("Sending Reminder via SMS");
    }
}
```

**python**

```python
class Notification:
    def send(self):
        raise NotImplementedError


# Alert variants
class EmailAlert(Notification):
    def send(self):
        print("Sending Alert via EMAIL")


class SmsAlert(Notification):
    def send(self):
        print("Sending Alert via SMS")


# Reminder variants
class EmailReminder(Notification):
    def send(self):
        print("Sending Reminder via EMAIL")


class SmsReminder(Notification):
    def send(self):
        print("Sending Reminder via SMS")


if __name__ == "__main__":
    notifications = [EmailAlert(), SmsAlert(), EmailReminder(), SmsReminder()]
    for n in notifications:
        n.send()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Notification[] notifications = {
            new EmailAlert(), new SmsAlert(), new EmailReminder(), new SmsReminder()
        };
        for (Notification n : notifications) {
            n.send();
        }
    }
}

abstract class Notification {
    public abstract void send();
}

// Alert variants
class EmailAlert extends Notification {
    public void send() {
        System.out.println("Sending Alert via EMAIL");
    }
}

class SmsAlert extends Notification {
    public void send() {
        System.out.println("Sending Alert via SMS");
    }
}

// Reminder variants
class EmailReminder extends Notification {
    public void send() {
        System.out.println("Sending Reminder via EMAIL");
    }
}

class SmsReminder extends Notification {
    public void send() {
        System.out.println("Sending Reminder via SMS");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <memory>

class Notification {
public:
    virtual void send() const = 0;
    virtual ~Notification() = default;
};

// Alert variants
class EmailAlert : public Notification {
public:
    void send() const override {
        std::cout << "Sending Alert via EMAIL" << std::endl;
    }
};

class SmsAlert : public Notification {
public:
    void send() const override {
        std::cout << "Sending Alert via SMS" << std::endl;
    }
};

// Reminder variants
class EmailReminder : public Notification {
public:
    void send() const override {
        std::cout << "Sending Reminder via EMAIL" << std::endl;
    }
};

class SmsReminder : public Notification {
public:
    void send() const override {
        std::cout << "Sending Reminder via SMS" << std::endl;
    }
};

int main() {
    std::vector<std::unique_ptr<Notification>> notifications;
    notifications.push_back(std::make_unique<EmailAlert>());
    notifications.push_back(std::make_unique<SmsAlert>());
    notifications.push_back(std::make_unique<EmailReminder>());
    notifications.push_back(std::make_unique<SmsReminder>());

    for (const auto& n : notifications) {
        n->send();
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
    public static void Main(string[] args)
    {
        List<Notification> notifications = new List<Notification>
        {
            new EmailAlert(), new SmsAlert(), new EmailReminder(), new SmsReminder()
        };
        foreach (Notification n in notifications)
        {
            n.Send();
        }
    }
}

public abstract class Notification
{
    public abstract void Send();
}

public class EmailAlert : Notification
{
    public override void Send()
    {
        Console.WriteLine("Sending Alert via EMAIL");
    }
}

public class SmsAlert : Notification
{
    public override void Send()
    {
        Console.WriteLine("Sending Alert via SMS");
    }
}

public class EmailReminder : Notification
{
    public override void Send()
    {
        Console.WriteLine("Sending Reminder via EMAIL");
    }
}

public class SmsReminder : Notification
{
    public override void Send()
    {
        Console.WriteLine("Sending Reminder via SMS");
    }
}
```

**go**

```go
package main

import "fmt"

type Notification interface {
	Send()
}

type EmailAlert struct{}

func (e EmailAlert) Send() {
	fmt.Println("Sending Alert via EMAIL")
}

type SmsAlert struct{}

func (s SmsAlert) Send() {
	fmt.Println("Sending Alert via SMS")
}

type EmailReminder struct{}

func (e EmailReminder) Send() {
	fmt.Println("Sending Reminder via EMAIL")
}

type SmsReminder struct{}

func (s SmsReminder) Send() {
	fmt.Println("Sending Reminder via SMS")
}

func main() {
	notifications := []Notification{
		EmailAlert{}, SmsAlert{}, EmailReminder{}, SmsReminder{},
	}
	for _, n := range notifications {
		n.Send()
	}
}
```

Here is what this class hierarchy looks like:

![image.png](../images/bridge/1778245783376-2841787b.png)

Every node here is doing two jobs at once it knows what kind of notification it is AND how to deliver it. That's already a red flag, and we only have 2 types with 2 channels.

---

#### Where This Design Starts to Hurt

**1. Class Explosion**

The number of classes grows with every new addition:

- 2 types × 2 channels = 4 classes
- Introduce `PushNotification` as a third channel? That's 6 classes
- Add `WarningNotification` or `PromoNotification`? The count keeps multiplying

Maintaining this becomes a full-time job.

**2. Tight Coupling**

The notification logic and the delivery logic are glued together inside every subclass. There's no way to reuse the SMS sending behavior without it being tied to a specific notification type.

**3. Violates Open/Closed Principle**

Every time a new delivery channel is introduced, you have to go back and create a new subclass for each and every existing notification type. Nothing is truly reusable or extensible.

---

#### What a Better Design Looks Like

The ideal solution should:

- Keep `Notification` and `Sender` as two separate, independent hierarchies
- Allow new channels to plug in without touching notification classes
- Allow new notification types without copy-pasting any delivery logic
- Scale cleanly as the system grows in both dimensions

This is exactly the gap the Bridge Pattern fills.

---

## 2. What is the Bridge Pattern?

The Bridge Pattern lets you cut a class into two separate hierarchies one for the abstraction, one for the implementation so both sides can grow without getting in each other's way.

Two core ideas define it:

**1. Independent Variation** The abstraction side (notification types) and the implementation side (delivery channels) evolve on their own terms. Adding a new notification type doesn't touch any channel logic. Adding a new channel doesn't touch any notification class.

**2. Composition over Inheritance** Instead of inheriting behavior, the abstraction holds a reference to an implementor and delegates work to it at runtime. This keeps both hierarchies lean and easy to extend.

> **Note**
> 
> Think of a smartphone and a wireless speaker. The phone is the abstraction it has controls for play, pause, and volume. The speaker is the implementation it contains the actual hardware that produces sound. You can connect the same phone to a JBL or a Sony speaker without changing anything on the phone. You can control a JBL with an iPhone or an Android without changing anything on the speaker. The two sides vary completely independently, linked only by the Bluetooth connection between them. That connection is the bridge.

![image.png](../images/bridge/1778245783476-1575c9e5.png)

#### 

#### The Four Moving Parts

**1. Abstraction `Notification`** The front-facing layer your app talks to. It holds a reference to a `Sender` object and defines `notify(msg)` in domain terms. It knows *what* to communicate not *how* to deliver it.

**2. RefinedAbstraction `Alert`, `Reminder`** Concrete subclasses that bring their own purpose and urgency. `Alert` handles critical messages, `Reminder` handles scheduled nudges. Neither one touches delivery logic they just call the `Sender` and let it do its job.

**3. Implementor `Sender`** The interface on the other side of the bridge. It declares the `send(msg)` contract that every delivery channel must fulfill. This is what keeps the two hierarchies loosely connected without being tangled.

**4. ConcreteImplementors `Email`, `SMS`** The actual workers. `Email` formats and dispatches an email. `SMS` fires off a text message. Neither knows whether it was triggered by an `Alert` or a `Reminder` that's not their concern.

![image.png](../images/bridge/1778245784114-26320d5a.png)

## 3. How It Works

**Step 1: Create a concrete implementor** The client instantiates a specific delivery channel for example `EmailSender`. This object knows exactly how to deliver a message via email. That is the only thing it knows.

**Step 2: Pass it to the abstraction** The client creates an `Alert` and injects the `EmailSender` through its constructor. The `Alert`stores this reference internally. It does not know or care what kind of sender it received.

**Step 3: Call the high-level operation** The client calls `alert.notify(msg)`. This is a domain-level operation: "send this notification." The client thinks in terms of notifications, not delivery channels.

**Step 4: Abstraction delegates to implementor** Inside `notify()`, the `Alert` calls `sender.send(msg)`. It translates the high-level intent ("notify someone") into a low-level instruction ("deliver this message") and hands it off to the implementor.

**Step 5: Implementor executes** The `EmailSender` runs its own delivery logic and dispatches the email. It has no idea it was triggered by an `Alert`. It simply received a message and did its job.

---

## 4. Implementing the Bridge Pattern

Let's build the notification system step by step, decoupling the notification type from the delivery channel.

---

##### Step 1: Define the Implementor Interface `Sender`

This interface declares the delivery contract. Every concrete channel must implement it.

**javascript**

```javascript
interface Sender {
    void sendMessage(String message);
}
```

**python**

```python
from abc import ABC, abstractmethod


class Sender(ABC):
    @abstractmethod
    def send_message(self, message):
        """Deliver a message through a concrete channel."""


if __name__ == "__main__":
    # A minimal inline implementation just to prove the interface works.
    class SampleSender(Sender):
        def send_message(self, message):
            print(f"Sending: {message}")

    SampleSender().send_message("Hello, Bridge!")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // A minimal inline implementation just to prove the interface works.
        Sender sender = message -> System.out.println("Sending: " + message);
        sender.sendMessage("Hello, Bridge!");
    }
}

interface Sender {
    void sendMessage(String message);
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class Sender {
public:
    virtual void sendMessage(const std::string& message) const = 0;
    virtual ~Sender() = default;
};

class SampleSender : public Sender {
public:
    void sendMessage(const std::string& message) const override {
        std::cout << "Sending: " << message << std::endl;
    }
};

int main() {
    // A minimal inline implementation just to prove the interface works.
    SampleSender sender;
    sender.sendMessage("Hello, Bridge!");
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
        Sender sender = new SampleSender();
        sender.SendMessage("Hello, Bridge!");
    }
}

public interface Sender
{
    void SendMessage(string message);
}

public class SampleSender : Sender
{
    public void SendMessage(string message)
    {
        Console.WriteLine("Sending: " + message);
    }
}
```

**go**

```go
package main

import "fmt"

type Sender interface {
	SendMessage(message string)
}

type SampleSender struct{}

func (s SampleSender) SendMessage(message string) {
	fmt.Println("Sending: " + message)
}

func main() {
	var sender Sender = SampleSender{}
	sender.SendMessage("Hello, Bridge!")
}
```

##### Step 2: Create Concrete Implementors

**EmailSender**

**javascript**

```javascript
class EmailSender implements Sender {
    @Override
    public void sendMessage(String message) {
        System.out.println("Sending via EMAIL: " + message);
    }
}
```

**python**

```python
class Sender:
    def send_message(self, message):
        raise NotImplementedError


class EmailSender(Sender):
    def send_message(self, message):
        print(f"Sending via EMAIL: {message}")


if __name__ == "__main__":
    email = EmailSender()
    email.send_message("Server is down!")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Sender email = new EmailSender();
        email.sendMessage("Server is down!");
    }
}

interface Sender {
    void sendMessage(String message);
}

class EmailSender implements Sender {
    @Override
    public void sendMessage(String message) {
        System.out.println("Sending via EMAIL: " + message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class Sender {
public:
    virtual void sendMessage(const std::string& message) const = 0;
    virtual ~Sender() = default;
};

class EmailSender : public Sender {
public:
    void sendMessage(const std::string& message) const override {
        std::cout << "Sending via EMAIL: " << message << std::endl;
    }
};

int main() {
    EmailSender email;
    email.sendMessage("Server is down!");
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
        Sender email = new EmailSender();
        email.SendMessage("Server is down!");
    }
}

public interface Sender
{
    void SendMessage(string message);
}

public class EmailSender : Sender
{
    public void SendMessage(string message)
    {
        Console.WriteLine("Sending via EMAIL: " + message);
    }
}
```

**go**

```go
package main

import "fmt"

type Sender interface {
	SendMessage(message string)
}

type EmailSender struct{}

func (s EmailSender) SendMessage(message string) {
	fmt.Println("Sending via EMAIL: " + message)
}

func main() {
	var email Sender = EmailSender{}
	email.SendMessage("Server is down!")
}
```

**SmsSender**

**javascript**

```javascript
class SmsSender implements Sender {
    @Override
    public void sendMessage(String message) {
        System.out.println("Sending via SMS: " + message);
    }
}
```

**python**

```python
class Sender:
    def send_message(self, message):
        raise NotImplementedError


class SmsSender(Sender):
    def send_message(self, message):
        print(f"Sending via SMS: {message}")


if __name__ == "__main__":
    sms = SmsSender()
    sms.send_message("Server is down!")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Sender sms = new SmsSender();
        sms.sendMessage("Server is down!");
    }
}

interface Sender {
    void sendMessage(String message);
}

class SmsSender implements Sender {
    @Override
    public void sendMessage(String message) {
        System.out.println("Sending via SMS: " + message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class Sender {
public:
    virtual void sendMessage(const std::string& message) const = 0;
    virtual ~Sender() = default;
};

class SmsSender : public Sender {
public:
    void sendMessage(const std::string& message) const override {
        std::cout << "Sending via SMS: " << message << std::endl;
    }
};

int main() {
    SmsSender sms;
    sms.sendMessage("Server is down!");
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
        Sender sms = new SmsSender();
        sms.SendMessage("Server is down!");
    }
}

public interface Sender
{
    void SendMessage(string message);
}

public class SmsSender : Sender
{
    public void SendMessage(string message)
    {
        Console.WriteLine("Sending via SMS: " + message);
    }
}
```

**go**

```go
package main

import "fmt"

type Sender interface {
	SendMessage(message string)
}

type SmsSender struct{}

func (s SmsSender) SendMessage(message string) {
	fmt.Println("Sending via SMS: " + message)
}

func main() {
	var sms Sender = SmsSender{}
	sms.SendMessage("Server is down!")
}
```

##### Step 3: Define the Abstraction `Notification`

Holds a reference to a `Sender` and declares the `notify()` method. It knows *what* to send, not *how*.

**javascript**

```javascript
abstract class Notification {
    protected Sender sender;

    public Notification(Sender sender) {
        this.sender = sender;
    }

    public abstract void notify(String message);
}
```

**python**

```python
class Sender:
    def send_message(self, message):
        raise NotImplementedError


class Notification:
    def __init__(self, sender):
        self.sender = sender

    def notify(self, message):
        raise NotImplementedError


if __name__ == "__main__":
    # A minimal inline implementation just to prove the abstraction works.
    class EmailSender(Sender):
        def send_message(self, message):
            print(f"Sending via EMAIL: {message}")

    class NoticeNotification(Notification):
        def notify(self, message):
            self.sender.send_message(f"[NOTICE] {message}")

    notification = NoticeNotification(EmailSender())
    notification.notify("Server is down!")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // A minimal inline implementation just to prove the abstraction works.
        Sender email = message -> System.out.println("Sending via EMAIL: " + message);
        Notification notification = new Notification(email) {
            @Override
            public void notify(String message) {
                sender.sendMessage("[NOTICE] " + message);
            }
        };
        notification.notify("Server is down!");
    }
}

interface Sender {
    void sendMessage(String message);
}

abstract class Notification {
    protected Sender sender;

    public Notification(Sender sender) {
        this.sender = sender;
    }

    public abstract void notify(String message);
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class Sender {
public:
    virtual void sendMessage(const std::string& message) const = 0;
    virtual ~Sender() = default;
};

class Notification {
protected:
    std::shared_ptr<Sender> sender;

public:
    explicit Notification(std::shared_ptr<Sender> sender) : sender(std::move(sender)) {}
    virtual void notify(const std::string& message) = 0;
    virtual ~Notification() = default;
};

class EmailSender : public Sender {
public:
    void sendMessage(const std::string& message) const override {
        std::cout << "Sending via EMAIL: " << message << std::endl;
    }
};

class NoticeNotification : public Notification {
public:
    explicit NoticeNotification(std::shared_ptr<Sender> sender) : Notification(std::move(sender)) {}

    void notify(const std::string& message) override {
        sender->sendMessage("[NOTICE] " + message);
    }
};

int main() {
    // A minimal inline implementation just to prove the abstraction works.
    NoticeNotification notification(std::make_shared<EmailSender>());
    notification.notify("Server is down!");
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
        Sender email = new EmailSender();
        Notification notification = new NoticeNotification(email);
        notification.Notify("Server is down!");
    }
}

public interface Sender
{
    void SendMessage(string message);
}

public abstract class Notification
{
    protected Sender sender;

    public Notification(Sender sender)
    {
        this.sender = sender;
    }

    public abstract void Notify(string message);
}

public class EmailSender : Sender
{
    public void SendMessage(string message)
    {
        Console.WriteLine("Sending via EMAIL: " + message);
    }
}

public class NoticeNotification : Notification
{
    public NoticeNotification(Sender sender) : base(sender)
    {
    }

    public override void Notify(string message)
    {
        sender.SendMessage("[NOTICE] " + message);
    }
}
```

**go**

```go
package main

import "fmt"

type Sender interface {
	SendMessage(message string)
}

type Notification interface {
	Notify(message string)
}

type BaseNotification struct {
	sender Sender
}

type EmailSender struct{}

func (e EmailSender) SendMessage(message string) {
	fmt.Println("Sending via EMAIL: " + message)
}

type NoticeNotification struct {
	BaseNotification
}

func NewNoticeNotification(sender Sender) *NoticeNotification {
	return &NoticeNotification{BaseNotification{sender: sender}}
}

func (n *NoticeNotification) Notify(message string) {
	n.sender.SendMessage("[NOTICE] " + message)
}

func main() {
	var email Sender = EmailSender{}
	var notification Notification = NewNoticeNotification(email)
	notification.Notify("Server is down!")
}
```

##### Step 4: Create Concrete Notifications

**AlertNotification**

**javascript**

```javascript
class AlertNotification extends Notification {

    public AlertNotification(Sender sender) {
        super(sender);
    }

    @Override
    public void notify(String message) {
        sender.sendMessage("[ALERT] " + message);
    }
}
```

**python**

```python
class Sender:
    def send_message(self, message):
        raise NotImplementedError


class Notification:
    def __init__(self, sender):
        self.sender = sender

    def notify(self, message):
        raise NotImplementedError


class EmailSender(Sender):
    def send_message(self, message):
        print(f"Sending via EMAIL: {message}")


class AlertNotification(Notification):
    def notify(self, message):
        self.sender.send_message(f"[ALERT] {message}")


if __name__ == "__main__":
    alert = AlertNotification(EmailSender())
    alert.notify("Server is down!")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Notification alert = new AlertNotification(new EmailSender());
        alert.notify("Server is down!");
    }
}

interface Sender {
    void sendMessage(String message);
}

abstract class Notification {
    protected Sender sender;

    public Notification(Sender sender) {
        this.sender = sender;
    }

    public abstract void notify(String message);
}

class EmailSender implements Sender {
    @Override
    public void sendMessage(String message) {
        System.out.println("Sending via EMAIL: " + message);
    }
}

class AlertNotification extends Notification {

    public AlertNotification(Sender sender) {
        super(sender);
    }

    @Override
    public void notify(String message) {
        sender.sendMessage("[ALERT] " + message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class Sender {
public:
    virtual void sendMessage(const std::string& message) const = 0;
    virtual ~Sender() = default;
};

class Notification {
protected:
    std::shared_ptr<Sender> sender;

public:
    explicit Notification(std::shared_ptr<Sender> sender) : sender(std::move(sender)) {}
    virtual void notify(const std::string& message) = 0;
    virtual ~Notification() = default;
};

class EmailSender : public Sender {
public:
    void sendMessage(const std::string& message) const override {
        std::cout << "Sending via EMAIL: " << message << std::endl;
    }
};

class AlertNotification : public Notification {
public:
    explicit AlertNotification(std::shared_ptr<Sender> sender) : Notification(std::move(sender)) {}

    void notify(const std::string& message) override {
        sender->sendMessage("[ALERT] " + message);
    }
};

int main() {
    AlertNotification alert(std::make_shared<EmailSender>());
    alert.notify("Server is down!");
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
        Notification alert = new AlertNotification(new EmailSender());
        alert.Notify("Server is down!");
    }
}

public interface Sender
{
    void SendMessage(string message);
}

public class EmailSender : Sender
{
    public void SendMessage(string message)
    {
        Console.WriteLine("Sending via EMAIL: " + message);
    }
}

public abstract class Notification
{
    protected Sender sender;

    public Notification(Sender sender)
    {
        this.sender = sender;
    }

    public abstract void Notify(string message);
}

public class AlertNotification : Notification
{
    public AlertNotification(Sender sender) : base(sender)
    {
    }

    public override void Notify(string message)
    {
        sender.SendMessage("[ALERT] " + message);
    }
}
```

**go**

```go
package main

import "fmt"

type Sender interface {
	SendMessage(message string)
}

type EmailSender struct{}

func (s EmailSender) SendMessage(message string) {
	fmt.Println("Sending via EMAIL: " + message)
}

type Notification interface {
	Notify(message string)
}

type BaseNotification struct {
	sender Sender
}

type AlertNotification struct {
	BaseNotification
}

func NewAlertNotification(sender Sender) *AlertNotification {
	return &AlertNotification{BaseNotification{sender: sender}}
}

func (n *AlertNotification) Notify(message string) {
	n.sender.SendMessage("[ALERT] " + message)
}

func main() {
	var alert Notification = NewAlertNotification(EmailSender{})
	alert.Notify("Server is down!")
}
```

**ReminderNotification**

**javascript**

```javascript
class ReminderNotification extends Notification {

    public ReminderNotification(Sender sender) {
        super(sender);
    }

    @Override
    public void notify(String message) {
        sender.sendMessage("[REMINDER] " + message);
    }
}
```

**python**

```python
class Sender:
    def send_message(self, message):
        raise NotImplementedError


class Notification:
    def __init__(self, sender):
        self.sender = sender

    def notify(self, message):
        raise NotImplementedError


class SmsSender(Sender):
    def send_message(self, message):
        print(f"Sending via SMS: {message}")


class ReminderNotification(Notification):
    def notify(self, message):
        self.sender.send_message(f"[REMINDER] {message}")


if __name__ == "__main__":
    reminder = ReminderNotification(SmsSender())
    reminder.notify("Team meeting at 3pm.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Notification reminder = new ReminderNotification(new SmsSender());
        reminder.notify("Team meeting at 3pm.");
    }
}

interface Sender {
    void sendMessage(String message);
}

abstract class Notification {
    protected Sender sender;

    public Notification(Sender sender) {
        this.sender = sender;
    }

    public abstract void notify(String message);
}

class SmsSender implements Sender {
    @Override
    public void sendMessage(String message) {
        System.out.println("Sending via SMS: " + message);
    }
}

class ReminderNotification extends Notification {

    public ReminderNotification(Sender sender) {
        super(sender);
    }

    @Override
    public void notify(String message) {
        sender.sendMessage("[REMINDER] " + message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class Sender {
public:
    virtual void sendMessage(const std::string& message) const = 0;
    virtual ~Sender() = default;
};

class Notification {
protected:
    std::shared_ptr<Sender> sender;

public:
    explicit Notification(std::shared_ptr<Sender> sender) : sender(std::move(sender)) {}
    virtual void notify(const std::string& message) = 0;
    virtual ~Notification() = default;
};

class SmsSender : public Sender {
public:
    void sendMessage(const std::string& message) const override {
        std::cout << "Sending via SMS: " << message << std::endl;
    }
};

class ReminderNotification : public Notification {
public:
    explicit ReminderNotification(std::shared_ptr<Sender> sender) : Notification(std::move(sender)) {}

    void notify(const std::string& message) override {
        sender->sendMessage("[REMINDER] " + message);
    }
};

int main() {
    ReminderNotification reminder(std::make_shared<SmsSender>());
    reminder.notify("Team meeting at 3pm.");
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
        Notification reminder = new ReminderNotification(new SmsSender());
        reminder.Notify("Team meeting at 3pm.");
    }
}

public interface Sender
{
    void SendMessage(string message);
}

public class SmsSender : Sender
{
    public void SendMessage(string message)
    {
        Console.WriteLine("Sending via SMS: " + message);
    }
}

public abstract class Notification
{
    protected Sender sender;

    public Notification(Sender sender)
    {
        this.sender = sender;
    }

    public abstract void Notify(string message);
}

public class ReminderNotification : Notification
{
    public ReminderNotification(Sender sender) : base(sender)
    {
    }

    public override void Notify(string message)
    {
        sender.SendMessage("[REMINDER] " + message);
    }
}
```

**go**

```go
package main

import "fmt"

type Sender interface {
	SendMessage(message string)
}

type SmsSender struct{}

func (s SmsSender) SendMessage(message string) {
	fmt.Println("Sending via SMS: " + message)
}

type Notification interface {
	Notify(message string)
}

type BaseNotification struct {
	sender Sender
}

type ReminderNotification struct {
	BaseNotification
}

func NewReminderNotification(sender Sender) *ReminderNotification {
	return &ReminderNotification{BaseNotification{sender: sender}}
}

func (n *ReminderNotification) Notify(message string) {
	n.sender.SendMessage("[REMINDER] " + message)
}

func main() {
	var reminder Notification = NewReminderNotification(SmsSender{})
	reminder.Notify("Team meeting at 3pm.")
}
```

##### Step 5: Client Code

Mix and match any notification type with any delivery channel at runtime no new classes needed.

**javascript**

```javascript
public class BridgeDemo {
    public static void main(String[] args) {
        Sender email = new EmailSender();
        Sender sms = new SmsSender();

        Notification alert1 = new AlertNotification(email);
        Notification alert2 = new AlertNotification(sms);

        Notification reminder1 = new ReminderNotification(email);
        Notification reminder2 = new ReminderNotification(sms);

        alert1.notify("Server is down!");
        alert2.notify("Server is down!");
        reminder1.notify("Team meeting at 3pm.");
        reminder2.notify("Team meeting at 3pm.");
    }
}
```

**python**

```python
class Sender:
    def send_message(self, message):
        raise NotImplementedError


class EmailSender(Sender):
    def send_message(self, message):
        print(f"Sending via EMAIL: {message}")


class SmsSender(Sender):
    def send_message(self, message):
        print(f"Sending via SMS: {message}")


class Notification:
    def __init__(self, sender):
        self.sender = sender

    def notify(self, message):
        raise NotImplementedError


class AlertNotification(Notification):
    def notify(self, message):
        self.sender.send_message(f"[ALERT] {message}")


class ReminderNotification(Notification):
    def notify(self, message):
        self.sender.send_message(f"[REMINDER] {message}")


if __name__ == "__main__":
    email = EmailSender()
    sms = SmsSender()

    alert1 = AlertNotification(email)
    alert2 = AlertNotification(sms)

    reminder1 = ReminderNotification(email)
    reminder2 = ReminderNotification(sms)

    alert1.notify("Server is down!")
    alert2.notify("Server is down!")
    reminder1.notify("Team meeting at 3pm.")
    reminder2.notify("Team meeting at 3pm.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Sender email = new EmailSender();
        Sender sms = new SmsSender();

        Notification alert1 = new AlertNotification(email);
        Notification alert2 = new AlertNotification(sms);

        Notification reminder1 = new ReminderNotification(email);
        Notification reminder2 = new ReminderNotification(sms);

        alert1.notify("Server is down!");
        alert2.notify("Server is down!");
        reminder1.notify("Team meeting at 3pm.");
        reminder2.notify("Team meeting at 3pm.");
    }
}

interface Sender {
    void sendMessage(String message);
}

class EmailSender implements Sender {
    @Override
    public void sendMessage(String message) {
        System.out.println("Sending via EMAIL: " + message);
    }
}

class SmsSender implements Sender {
    @Override
    public void sendMessage(String message) {
        System.out.println("Sending via SMS: " + message);
    }
}

abstract class Notification {
    protected Sender sender;

    public Notification(Sender sender) {
        this.sender = sender;
    }

    public abstract void notify(String message);
}

class AlertNotification extends Notification {

    public AlertNotification(Sender sender) {
        super(sender);
    }

    @Override
    public void notify(String message) {
        sender.sendMessage("[ALERT] " + message);
    }
}

class ReminderNotification extends Notification {

    public ReminderNotification(Sender sender) {
        super(sender);
    }

    @Override
    public void notify(String message) {
        sender.sendMessage("[REMINDER] " + message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class Sender {
public:
    virtual void sendMessage(const std::string& message) const = 0;
    virtual ~Sender() = default;
};

class EmailSender : public Sender {
public:
    void sendMessage(const std::string& message) const override {
        std::cout << "Sending via EMAIL: " << message << std::endl;
    }
};

class SmsSender : public Sender {
public:
    void sendMessage(const std::string& message) const override {
        std::cout << "Sending via SMS: " << message << std::endl;
    }
};

class Notification {
protected:
    std::shared_ptr<Sender> sender;

public:
    explicit Notification(std::shared_ptr<Sender> sender) : sender(std::move(sender)) {}
    virtual void notify(const std::string& message) = 0;
    virtual ~Notification() = default;
};

class AlertNotification : public Notification {
public:
    explicit AlertNotification(std::shared_ptr<Sender> sender) : Notification(std::move(sender)) {}

    void notify(const std::string& message) override {
        sender->sendMessage("[ALERT] " + message);
    }
};

class ReminderNotification : public Notification {
public:
    explicit ReminderNotification(std::shared_ptr<Sender> sender) : Notification(std::move(sender)) {}

    void notify(const std::string& message) override {
        sender->sendMessage("[REMINDER] " + message);
    }
};

int main() {
    auto email = std::make_shared<EmailSender>();
    auto sms = std::make_shared<SmsSender>();

    AlertNotification alert1(email);
    AlertNotification alert2(sms);

    ReminderNotification reminder1(email);
    ReminderNotification reminder2(sms);

    alert1.notify("Server is down!");
    alert2.notify("Server is down!");
    reminder1.notify("Team meeting at 3pm.");
    reminder2.notify("Team meeting at 3pm.");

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
        Sender email = new EmailSender();
        Sender sms = new SmsSender();

        Notification alert1 = new AlertNotification(email);
        Notification alert2 = new AlertNotification(sms);

        Notification reminder1 = new ReminderNotification(email);
        Notification reminder2 = new ReminderNotification(sms);

        alert1.Notify("Server is down!");
        alert2.Notify("Server is down!");
        reminder1.Notify("Team meeting at 3pm.");
        reminder2.Notify("Team meeting at 3pm.");
    }
}

public interface Sender
{
    void SendMessage(string message);
}

public class EmailSender : Sender
{
    public void SendMessage(string message)
    {
        Console.WriteLine("Sending via EMAIL: " + message);
    }
}

public class SmsSender : Sender
{
    public void SendMessage(string message)
    {
        Console.WriteLine("Sending via SMS: " + message);
    }
}

public abstract class Notification
{
    protected Sender sender;

    public Notification(Sender sender)
    {
        this.sender = sender;
    }

    public abstract void Notify(string message);
}

public class AlertNotification : Notification
{
    public AlertNotification(Sender sender) : base(sender)
    {
    }

    public override void Notify(string message)
    {
        sender.SendMessage("[ALERT] " + message);
    }
}

public class ReminderNotification : Notification
{
    public ReminderNotification(Sender sender) : base(sender)
    {
    }

    public override void Notify(string message)
    {
        sender.SendMessage("[REMINDER] " + message);
    }
}
```

**go**

```go
package main

import "fmt"

type Sender interface {
	SendMessage(message string)
}

type EmailSender struct{}

func (s EmailSender) SendMessage(message string) {
	fmt.Println("Sending via EMAIL: " + message)
}

type SmsSender struct{}

func (s SmsSender) SendMessage(message string) {
	fmt.Println("Sending via SMS: " + message)
}

type Notification interface {
	Notify(message string)
}

type BaseNotification struct {
	sender Sender
}

type AlertNotification struct {
	BaseNotification
}

func NewAlertNotification(sender Sender) *AlertNotification {
	return &AlertNotification{BaseNotification{sender: sender}}
}

func (n *AlertNotification) Notify(message string) {
	n.sender.SendMessage("[ALERT] " + message)
}

type ReminderNotification struct {
	BaseNotification
}

func NewReminderNotification(sender Sender) *ReminderNotification {
	return &ReminderNotification{BaseNotification{sender: sender}}
}

func (n *ReminderNotification) Notify(message string) {
	n.sender.SendMessage("[REMINDER] " + message)
}

func main() {
	var email Sender = EmailSender{}
	var sms Sender = SmsSender{}

	var alert1 Notification = NewAlertNotification(email)
	var alert2 Notification = NewAlertNotification(sms)

	var reminder1 Notification = NewReminderNotification(email)
	var reminder2 Notification = NewReminderNotification(sms)

	alert1.Notify("Server is down!")
	alert2.Notify("Server is down!")
	reminder1.Notify("Team meeting at 3pm.")
	reminder2.Notify("Team meeting at 3pm.")
}
```

Output:

**javascript**

```javascript
Sending via EMAIL: [ALERT] Server is down!
Sending via SMS: [ALERT] Server is down!
Sending via EMAIL: [REMINDER] Team meeting at 3pm.
Sending via SMS: [REMINDER] Team meeting at 3pm.
```

#### 

#### What We Achieved

- **Decoupled both sides** Notification types and delivery channels grow independently
- **Open/Closed compliance** Add new channels or notification types without touching existing code
- **No class explosion** 2 types + 2 channels = 4 classes, not 4 subclasses per combination
- **Runtime flexibility** Swap any delivery channel on the fly based on user preference
- **Single responsibility** Each class does exactly one thing and does it well

---

## 5. Practical Example: Smart Home App and Appliances

To make Bridge click beyond the notification example, let's build something different: a smart home app controlling household appliances. The abstraction is the app control (basic control, advanced control), and the implementation is the appliance (AC, washing machine).

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245784269-af87cbf8.png

**javascript**

```javascript
// Implementor
interface Appliance {
    boolean isRunning();
    void turnOn();
    void turnOff();
    int getIntensity();
    void setIntensity(int level);
}

// ConcreteImplementor: AC
class AC implements Appliance {
    private boolean running = false;
    private int intensity = 5;

    @Override
    public boolean isRunning() { return running; }

    @Override
    public void turnOn() {
        running = true;
        System.out.println("AC: Turned ON");
    }

    @Override
    public void turnOff() {
        running = false;
        System.out.println("AC: Turned OFF");
    }

    @Override
    public int getIntensity() { return intensity; }

    @Override
    public void setIntensity(int level) {
        this.intensity = Math.max(1, Math.min(10, level));
        System.out.println("AC: Intensity set to " + this.intensity);
    }
}

// ConcreteImplementor: WashingMachine
class WashingMachine implements Appliance {
    private boolean running = false;
    private int intensity = 3;

    @Override
    public boolean isRunning() { return running; }

    @Override
    public void turnOn() {
        running = true;
        System.out.println("WashingMachine: Started");
    }

    @Override
    public void turnOff() {
        running = false;
        System.out.println("WashingMachine: Stopped");
    }

    @Override
    public int getIntensity() { return intensity; }

    @Override
    public void setIntensity(int level) {
        this.intensity = Math.max(1, Math.min(10, level));
        System.out.println("WashingMachine: Speed set to " + this.intensity);
    }
}

// Abstraction
abstract class AppControl {
    protected Appliance appliance;

    public AppControl(Appliance appliance) {
        this.appliance = appliance;
    }

    public void togglePower() {
        if (appliance.isRunning()) {
            appliance.turnOff();
        } else {
            appliance.turnOn();
        }
    }

    public void increaseIntensity() {
        appliance.setIntensity(appliance.getIntensity() + 1);
    }

    public void decreaseIntensity() {
        appliance.setIntensity(appliance.getIntensity() - 1);
    }
}

// RefinedAbstraction: BasicControl
class BasicControl extends AppControl {
    public BasicControl(Appliance appliance) {
        super(appliance);
    }
}

// RefinedAbstraction: AdvancedControl
class AdvancedControl extends AppControl {
    public AdvancedControl(Appliance appliance) {
        super(appliance);
    }

    public void schedule() {
        System.out.println("AdvancedControl: Appliance scheduled for later.");
    }
}

public class SmartHomeDemo {
    public static void main(String[] args) {
        System.out.println("--- Basic Control with AC ---");
        Appliance ac = new AC();
        AppControl basicControl = new BasicControl(ac);
        basicControl.togglePower();
        basicControl.increaseIntensity();
        basicControl.increaseIntensity();
        basicControl.decreaseIntensity();

        System.out.println("\n--- Advanced Control with Washing Machine ---");
        Appliance washer = new WashingMachine();
        AdvancedControl advancedControl = new AdvancedControl(washer);
        advancedControl.togglePower();
        advancedControl.increaseIntensity();
        advancedControl.schedule();

        System.out.println("\n--- Advanced Control with AC ---");
        AdvancedControl acAdvanced = new AdvancedControl(ac);
        acAdvanced.increaseIntensity();
        acAdvanced.schedule();
    }
}

```

**python**

```python
# Implementor
class Appliance:
    def is_running(self):
        raise NotImplementedError

    def turn_on(self):
        raise NotImplementedError

    def turn_off(self):
        raise NotImplementedError

    def get_intensity(self):
        raise NotImplementedError

    def set_intensity(self, level):
        raise NotImplementedError


# ConcreteImplementor: AC
class AC(Appliance):
    def __init__(self):
        self._running = False
        self._intensity = 5

    def is_running(self):
        return self._running

    def turn_on(self):
        self._running = True
        print("AC: Turned ON")

    def turn_off(self):
        self._running = False
        print("AC: Turned OFF")

    def get_intensity(self):
        return self._intensity

    def set_intensity(self, level):
        self._intensity = max(1, min(10, level))
        print(f"AC: Intensity set to {self._intensity}")


# ConcreteImplementor: WashingMachine
class WashingMachine(Appliance):
    def __init__(self):
        self._running = False
        self._intensity = 3

    def is_running(self):
        return self._running

    def turn_on(self):
        self._running = True
        print("WashingMachine: Started")

    def turn_off(self):
        self._running = False
        print("WashingMachine: Stopped")

    def get_intensity(self):
        return self._intensity

    def set_intensity(self, level):
        self._intensity = max(1, min(10, level))
        print(f"WashingMachine: Speed set to {self._intensity}")


# Abstraction
class AppControl:
    def __init__(self, appliance):
        self.appliance = appliance

    def toggle_power(self):
        if self.appliance.is_running():
            self.appliance.turn_off()
        else:
            self.appliance.turn_on()

    def increase_intensity(self):
        self.appliance.set_intensity(self.appliance.get_intensity() + 1)

    def decrease_intensity(self):
        self.appliance.set_intensity(self.appliance.get_intensity() - 1)


# RefinedAbstraction: BasicControl
class BasicControl(AppControl):
    pass


# RefinedAbstraction: AdvancedControl
class AdvancedControl(AppControl):
    def schedule(self):
        print("AdvancedControl: Appliance scheduled for later.")


if __name__ == "__main__":
    print("--- Basic Control with AC ---")
    ac = AC()
    basic_control = BasicControl(ac)
    basic_control.toggle_power()
    basic_control.increase_intensity()
    basic_control.increase_intensity()
    basic_control.decrease_intensity()

    print("\n--- Advanced Control with Washing Machine ---")
    washer = WashingMachine()
    advanced_control = AdvancedControl(washer)
    advanced_control.toggle_power()
    advanced_control.increase_intensity()
    advanced_control.schedule()

    print("\n--- Advanced Control with AC ---")
    ac_advanced = AdvancedControl(ac)
    ac_advanced.increase_intensity()
    ac_advanced.schedule()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("--- Basic Control with AC ---");
        Appliance ac = new AC();
        AppControl basicControl = new BasicControl(ac);
        basicControl.togglePower();
        basicControl.increaseIntensity();
        basicControl.increaseIntensity();
        basicControl.decreaseIntensity();

        System.out.println("\n--- Advanced Control with Washing Machine ---");
        Appliance washer = new WashingMachine();
        AdvancedControl advancedControl = new AdvancedControl(washer);
        advancedControl.togglePower();
        advancedControl.increaseIntensity();
        advancedControl.schedule();

        System.out.println("\n--- Advanced Control with AC ---");
        AdvancedControl acAdvanced = new AdvancedControl(ac);
        acAdvanced.increaseIntensity();
        acAdvanced.schedule();
    }
}

// Implementor
interface Appliance {
    boolean isRunning();
    void turnOn();
    void turnOff();
    int getIntensity();
    void setIntensity(int level);
}

// ConcreteImplementor: AC
class AC implements Appliance {
    private boolean running = false;
    private int intensity = 5;

    @Override
    public boolean isRunning() { return running; }

    @Override
    public void turnOn() {
        running = true;
        System.out.println("AC: Turned ON");
    }

    @Override
    public void turnOff() {
        running = false;
        System.out.println("AC: Turned OFF");
    }

    @Override
    public int getIntensity() { return intensity; }

    @Override
    public void setIntensity(int level) {
        this.intensity = Math.max(1, Math.min(10, level));
        System.out.println("AC: Intensity set to " + this.intensity);
    }
}

// ConcreteImplementor: WashingMachine
class WashingMachine implements Appliance {
    private boolean running = false;
    private int intensity = 3;

    @Override
    public boolean isRunning() { return running; }

    @Override
    public void turnOn() {
        running = true;
        System.out.println("WashingMachine: Started");
    }

    @Override
    public void turnOff() {
        running = false;
        System.out.println("WashingMachine: Stopped");
    }

    @Override
    public int getIntensity() { return intensity; }

    @Override
    public void setIntensity(int level) {
        this.intensity = Math.max(1, Math.min(10, level));
        System.out.println("WashingMachine: Speed set to " + this.intensity);
    }
}

// Abstraction
abstract class AppControl {
    protected Appliance appliance;

    public AppControl(Appliance appliance) {
        this.appliance = appliance;
    }

    public void togglePower() {
        if (appliance.isRunning()) {
            appliance.turnOff();
        } else {
            appliance.turnOn();
        }
    }

    public void increaseIntensity() {
        appliance.setIntensity(appliance.getIntensity() + 1);
    }

    public void decreaseIntensity() {
        appliance.setIntensity(appliance.getIntensity() - 1);
    }
}

// RefinedAbstraction: BasicControl
class BasicControl extends AppControl {
    public BasicControl(Appliance appliance) {
        super(appliance);
    }
}

// RefinedAbstraction: AdvancedControl
class AdvancedControl extends AppControl {
    public AdvancedControl(Appliance appliance) {
        super(appliance);
    }

    public void schedule() {
        System.out.println("AdvancedControl: Appliance scheduled for later.");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <algorithm>

// Implementor
class Appliance {
public:
    virtual bool isRunning() const = 0;
    virtual void turnOn() = 0;
    virtual void turnOff() = 0;
    virtual int getIntensity() const = 0;
    virtual void setIntensity(int level) = 0;
    virtual ~Appliance() = default;
};

// ConcreteImplementor: AC
class AC : public Appliance {
private:
    bool running = false;
    int intensity = 5;

public:
    bool isRunning() const override { return running; }

    void turnOn() override {
        running = true;
        std::cout << "AC: Turned ON" << std::endl;
    }

    void turnOff() override {
        running = false;
        std::cout << "AC: Turned OFF" << std::endl;
    }

    int getIntensity() const override { return intensity; }

    void setIntensity(int level) override {
        intensity = std::max(1, std::min(10, level));
        std::cout << "AC: Intensity set to " << intensity << std::endl;
    }
};

// ConcreteImplementor: WashingMachine
class WashingMachine : public Appliance {
private:
    bool running = false;
    int intensity = 3;

public:
    bool isRunning() const override { return running; }

    void turnOn() override {
        running = true;
        std::cout << "WashingMachine: Started" << std::endl;
    }

    void turnOff() override {
        running = false;
        std::cout << "WashingMachine: Stopped" << std::endl;
    }

    int getIntensity() const override { return intensity; }

    void setIntensity(int level) override {
        intensity = std::max(1, std::min(10, level));
        std::cout << "WashingMachine: Speed set to " << intensity << std::endl;
    }
};

// Abstraction
class AppControl {
protected:
    Appliance& appliance;

public:
    explicit AppControl(Appliance& appliance) : appliance(appliance) {}
    virtual ~AppControl() = default;

    void togglePower() {
        if (appliance.isRunning()) {
            appliance.turnOff();
        } else {
            appliance.turnOn();
        }
    }

    void increaseIntensity() {
        appliance.setIntensity(appliance.getIntensity() + 1);
    }

    void decreaseIntensity() {
        appliance.setIntensity(appliance.getIntensity() - 1);
    }
};

// RefinedAbstraction: BasicControl
class BasicControl : public AppControl {
public:
    explicit BasicControl(Appliance& appliance) : AppControl(appliance) {}
};

// RefinedAbstraction: AdvancedControl
class AdvancedControl : public AppControl {
public:
    explicit AdvancedControl(Appliance& appliance) : AppControl(appliance) {}

    void schedule() {
        std::cout << "AdvancedControl: Appliance scheduled for later." << std::endl;
    }
};

int main() {
    std::cout << "--- Basic Control with AC ---" << std::endl;
    AC ac;
    BasicControl basicControl(ac);
    basicControl.togglePower();
    basicControl.increaseIntensity();
    basicControl.increaseIntensity();
    basicControl.decreaseIntensity();

    std::cout << "\n--- Advanced Control with Washing Machine ---" << std::endl;
    WashingMachine washer;
    AdvancedControl advancedControl(washer);
    advancedControl.togglePower();
    advancedControl.increaseIntensity();
    advancedControl.schedule();

    std::cout << "\n--- Advanced Control with AC ---" << std::endl;
    AdvancedControl acAdvanced(ac);
    acAdvanced.increaseIntensity();
    acAdvanced.schedule();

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
        Console.WriteLine("--- Basic Control with AC ---");
        Appliance ac = new AC();
        AppControl basicControl = new BasicControl(ac);
        basicControl.TogglePower();
        basicControl.IncreaseIntensity();
        basicControl.IncreaseIntensity();
        basicControl.DecreaseIntensity();

        Console.WriteLine("\n--- Advanced Control with Washing Machine ---");
        Appliance washer = new WashingMachine();
        AdvancedControl advancedControl = new AdvancedControl(washer);
        advancedControl.TogglePower();
        advancedControl.IncreaseIntensity();
        advancedControl.Schedule();

        Console.WriteLine("\n--- Advanced Control with AC ---");
        AdvancedControl acAdvanced = new AdvancedControl(ac);
        acAdvanced.IncreaseIntensity();
        acAdvanced.Schedule();
    }
}

public interface Appliance
{
    bool IsRunning();
    void TurnOn();
    void TurnOff();
    int GetIntensity();
    void SetIntensity(int level);
}

public class AC : Appliance
{
    private bool running = false;
    private int intensity = 5;

    public bool IsRunning() { return running; }

    public void TurnOn()
    {
        running = true;
        Console.WriteLine("AC: Turned ON");
    }

    public void TurnOff()
    {
        running = false;
        Console.WriteLine("AC: Turned OFF");
    }

    public int GetIntensity() { return intensity; }

    public void SetIntensity(int level)
    {
        intensity = Math.Max(1, Math.Min(10, level));
        Console.WriteLine("AC: Intensity set to " + intensity);
    }
}

public class WashingMachine : Appliance
{
    private bool running = false;
    private int intensity = 3;

    public bool IsRunning() { return running; }

    public void TurnOn()
    {
        running = true;
        Console.WriteLine("WashingMachine: Started");
    }

    public void TurnOff()
    {
        running = false;
        Console.WriteLine("WashingMachine: Stopped");
    }

    public int GetIntensity() { return intensity; }

    public void SetIntensity(int level)
    {
        intensity = Math.Max(1, Math.Min(10, level));
        Console.WriteLine("WashingMachine: Speed set to " + intensity);
    }
}

public abstract class AppControl
{
    protected Appliance appliance;

    public AppControl(Appliance appliance)
    {
        this.appliance = appliance;
    }

    public void TogglePower()
    {
        if (appliance.IsRunning())
        {
            appliance.TurnOff();
        }
        else
        {
            appliance.TurnOn();
        }
    }

    public void IncreaseIntensity()
    {
        appliance.SetIntensity(appliance.GetIntensity() + 1);
    }

    public void DecreaseIntensity()
    {
        appliance.SetIntensity(appliance.GetIntensity() - 1);
    }
}

public class BasicControl : AppControl
{
    public BasicControl(Appliance appliance) : base(appliance)
    {
    }
}

public class AdvancedControl : AppControl
{
    public AdvancedControl(Appliance appliance) : base(appliance)
    {
    }

    public void Schedule()
    {
        Console.WriteLine("AdvancedControl: Appliance scheduled for later.");
    }
}
```

**go**

```go
package main

import "fmt"

type Appliance interface {
	IsRunning() bool
	TurnOn()
	TurnOff()
	GetIntensity() int
	SetIntensity(level int)
}

func maxInt(a, b int) int {
	if a > b {
		return a
	}
	return b
}

func minInt(a, b int) int {
	if a < b {
		return a
	}
	return b
}

type AC struct {
	running   bool
	intensity int
}

func NewAC() *AC {
	return &AC{running: false, intensity: 5}
}

func (a *AC) IsRunning() bool { return a.running }

func (a *AC) TurnOn() {
	a.running = true
	fmt.Println("AC: Turned ON")
}

func (a *AC) TurnOff() {
	a.running = false
	fmt.Println("AC: Turned OFF")
}

func (a *AC) GetIntensity() int { return a.intensity }

func (a *AC) SetIntensity(level int) {
	a.intensity = maxInt(1, minInt(10, level))
	fmt.Printf("AC: Intensity set to %d\n", a.intensity)
}

type WashingMachine struct {
	running   bool
	intensity int
}

func NewWashingMachine() *WashingMachine {
	return &WashingMachine{running: false, intensity: 3}
}

func (w *WashingMachine) IsRunning() bool { return w.running }

func (w *WashingMachine) TurnOn() {
	w.running = true
	fmt.Println("WashingMachine: Started")
}

func (w *WashingMachine) TurnOff() {
	w.running = false
	fmt.Println("WashingMachine: Stopped")
}

func (w *WashingMachine) GetIntensity() int { return w.intensity }

func (w *WashingMachine) SetIntensity(level int) {
	w.intensity = maxInt(1, minInt(10, level))
	fmt.Printf("WashingMachine: Speed set to %d\n", w.intensity)
}

type AppControl struct {
	appliance Appliance
}

func (c *AppControl) TogglePower() {
	if c.appliance.IsRunning() {
		c.appliance.TurnOff()
	} else {
		c.appliance.TurnOn()
	}
}

func (c *AppControl) IncreaseIntensity() {
	c.appliance.SetIntensity(c.appliance.GetIntensity() + 1)
}

func (c *AppControl) DecreaseIntensity() {
	c.appliance.SetIntensity(c.appliance.GetIntensity() - 1)
}

type BasicControl struct {
	AppControl
}

func NewBasicControl(appliance Appliance) *BasicControl {
	return &BasicControl{AppControl{appliance: appliance}}
}

type AdvancedControl struct {
	AppControl
}

func NewAdvancedControl(appliance Appliance) *AdvancedControl {
	return &AdvancedControl{AppControl{appliance: appliance}}
}

func (c *AdvancedControl) Schedule() {
	fmt.Println("AdvancedControl: Appliance scheduled for later.")
}

func main() {
	fmt.Println("--- Basic Control with AC ---")
	var ac Appliance = NewAC()
	basicControl := NewBasicControl(ac)
	basicControl.TogglePower()
	basicControl.IncreaseIntensity()
	basicControl.IncreaseIntensity()
	basicControl.DecreaseIntensity()

	fmt.Println("\n--- Advanced Control with Washing Machine ---")
	var washer Appliance = NewWashingMachine()
	advancedControl := NewAdvancedControl(washer)
	advancedControl.TogglePower()
	advancedControl.IncreaseIntensity()
	advancedControl.Schedule()

	fmt.Println("\n--- Advanced Control with AC ---")
	acAdvanced := NewAdvancedControl(ac)
	acAdvanced.IncreaseIntensity()
	acAdvanced.Schedule()
}
```

**javascript**

```javascript

--- Basic Control with AC ---
AC: Turned ON
AC: Intensity set to 6
AC: Intensity set to 7
AC: Intensity set to 6

--- Advanced Control with Washing Machine ---
WashingMachine: Started
WashingMachine: Speed set to 4
AdvancedControl: Appliance scheduled for later.

--- Advanced Control with AC ---
AC: Intensity set to 7
AdvancedControl: Appliance scheduled for later.
```

**python**

```python
# Program output:

--- Basic Control with AC ---
AC: Turned ON
AC: Intensity set to 6
AC: Intensity set to 7
AC: Intensity set to 6

--- Advanced Control with Washing Machine ---
WashingMachine: Started
WashingMachine: Speed set to 4
AdvancedControl: Appliance scheduled for later.

--- Advanced Control with AC ---
AC: Intensity set to 7
AdvancedControl: Appliance scheduled for later.
```

**cpp**

```cpp
// Program output:

--- Basic Control with AC ---
AC: Turned ON
AC: Intensity set to 6
AC: Intensity set to 7
AC: Intensity set to 6

--- Advanced Control with Washing Machine ---
WashingMachine: Started
WashingMachine: Speed set to 4
AdvancedControl: Appliance scheduled for later.

--- Advanced Control with AC ---
AC: Intensity set to 7
AdvancedControl: Appliance scheduled for later.
```

Notice how the same`AC`object works with both`BasicControl`and`AdvancedControl`. Adding a`Speaker`appliance means writing one new class. Adding a`VoiceControl`means writing one new class. Neither side knows or cares about the other.
