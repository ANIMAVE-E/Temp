# Open/Closed Principle (OCP)

*Master Low Level Design › SOLID Principles*

Source: https://algorithmxlr8.io/lld/ocp

**Have you ever tried to add one new feature… and ended up rewriting half your codebase?**

You didn't break anything on purpose. You were careful. You tested. And yet something, somewhere, stopped working.

This is not bad luck. This is bad design.

And the principle being violated is called the **Open-Closed Principle (OCP).**

This chapter covers what OCP actually means, why touching existing code to add new behavior is always risky, how to build systems that grow without breaking, and the traps most developers fall into along the way.

---

##### 1. The Problem: A Notification System That Keeps Growing

You are building a notification system for a project management tool. At launch, you only need one thing email notifications.

Simple enough:

**javascript**

```javascript
class NotificationSender {
    public void sendEmailNotification(String message) {
        System.out.println("Sending email: " + message);
        // Email delivery logic
    }
}
```

**python**

```python
class NotificationSender:
    def send_email_notification(self, message):
        print(f"Sending email: {message}")
        # Email delivery logic


if __name__ == "__main__":
    sender = NotificationSender()
    sender.send_email_notification("Your task is overdue.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        NotificationSender sender = new NotificationSender();
        sender.sendEmailNotification("Your task is overdue.");
    }
}

class NotificationSender {
    public void sendEmailNotification(String message) {
        System.out.println("Sending email: " + message);
        // Email delivery logic
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class NotificationSender {
public:
    void sendEmailNotification(const string& message) {
        cout << "Sending email: " << message << endl;
        // Email delivery logic
    }
};

int main() {
    NotificationSender sender;
    sender.sendEmailNotification("Your task is overdue.");
    return 0;
}
```

**csharp**

```csharp
using System;

class NotificationSender
{
    public void SendEmailNotification(string message)
    {
        Console.WriteLine("Sending email: " + message);
    }
}

class Program
{
    static void Main(string[] args)
    {
        NotificationSender sender = new NotificationSender();
        sender.SendEmailNotification("Your task is overdue.");
    }
}
```

**go**

```go
package main

import "fmt"

type NotificationSender struct{}

func (s *NotificationSender) SendEmailNotification(message string) {
	fmt.Println("Sending email: " + message)
}

func main() {
	sender := &NotificationSender{}
	sender.SendEmailNotification("Your task is overdue.")
}

```

And your alert service calls it like this:

**javascript**

```javascript
class AlertService {
    public void notify(String message) {
        NotificationSender sender = new NotificationSender();
        sender.sendEmailNotification(message);
    }
}
```

**python**

```python
class NotificationSender:
    def send_email_notification(self, message):
        print(f"Sending email: {message}")
        # Email delivery logic


class AlertService:
    def notify(self, message):
        sender = NotificationSender()
        sender.send_email_notification(message)


if __name__ == "__main__":
    alert_service = AlertService()
    alert_service.notify("Your task is overdue.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        AlertService alertService = new AlertService();
        alertService.notify("Your task is overdue.");
    }
}

class NotificationSender {
    public void sendEmailNotification(String message) {
        System.out.println("Sending email: " + message);
        // Email delivery logic
    }
}

class AlertService {
    public void notify(String message) {
        NotificationSender sender = new NotificationSender();
        sender.sendEmailNotification(message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class NotificationSender {
public:
    void sendEmailNotification(const string& message) {
        cout << "Sending email: " << message << endl;
        // Email delivery logic
    }
};

class AlertService {
public:
    void notify(const string& message) {
        NotificationSender sender;
        sender.sendEmailNotification(message);
    }
};

int main() {
    AlertService alertService;
    alertService.notify("Your task is overdue.");
    return 0;
}
```

**csharp**

```csharp
using System;

class NotificationSender
{
    public void SendEmailNotification(string message)
    {
        Console.WriteLine("Sending email: " + message);
    }
}

class AlertService
{
    public void Notify(string message)
    {
        NotificationSender sender = new NotificationSender();
        sender.SendEmailNotification(message);
    }
}

class Program
{
    static void Main(string[] args)
    {
        AlertService alertService = new AlertService();
        alertService.Notify("Your task is overdue.");
    }
}
```

**go**

```go
package main

import "fmt"

type NotificationSender struct{}

func (s *NotificationSender) SendEmailNotification(message string) {
	fmt.Println("Sending email: " + message)
}

type AlertService struct{}

func (a *AlertService) Notify(message string) {
	sender := &NotificationSender{}
	sender.SendEmailNotification(message)
}

func main() {
	alertService := &AlertService{}
	alertService.Notify("Your task is overdue.")
}

```

Clean. Simple. Works perfectly.

Then your manager says *"Users want SMS alerts too."*

Fine. You crack open `NotificationSender` and add it:

**javascript**

```javascript
class NotificationSender {
    public void sendEmailNotification(String message) {
        System.out.println("Sending email: " + message);
    }

    public void sendSMSNotification(String message) {
        System.out.println("Sending SMS: " + message);
    }
}
```

**python**

```python
class NotificationSender:
    def send_email_notification(self, message):
        print(f"Sending email: {message}")

    def send_sms_notification(self, message):
        print(f"Sending SMS: {message}")


if __name__ == "__main__":
    sender = NotificationSender()
    sender.send_email_notification("Your task is overdue.")
    sender.send_sms_notification("Your task is overdue.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        NotificationSender sender = new NotificationSender();
        sender.sendEmailNotification("Your task is overdue.");
        sender.sendSMSNotification("Your task is overdue.");
    }
}

class NotificationSender {
    public void sendEmailNotification(String message) {
        System.out.println("Sending email: " + message);
    }

    public void sendSMSNotification(String message) {
        System.out.println("Sending SMS: " + message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class NotificationSender {
public:
    void sendEmailNotification(const string& message) {
        cout << "Sending email: " << message << endl;
    }

    void sendSMSNotification(const string& message) {
        cout << "Sending SMS: " << message << endl;
    }
};

int main() {
    NotificationSender sender;
    sender.sendEmailNotification("Your task is overdue.");
    sender.sendSMSNotification("Your task is overdue.");
    return 0;
}
```

**csharp**

```csharp
using System;

class NotificationSender
{
    public void SendEmailNotification(string message)
    {
        Console.WriteLine("Sending email: " + message);
    }

    public void SendSMSNotification(string message)
    {
        Console.WriteLine("Sending SMS: " + message);
    }
}

class Program
{
    static void Main(string[] args)
    {
        NotificationSender sender = new NotificationSender();
        sender.SendEmailNotification("Your task is overdue.");
        sender.SendSMSNotification("Your task is overdue.");
    }
}
```

**go**

```go
package main

import "fmt"

type NotificationSender struct{}

func (s *NotificationSender) SendEmailNotification(message string) {
	fmt.Println("Sending email: " + message)
}

func (s *NotificationSender) SendSMSNotification(message string) {
	fmt.Println("Sending SMS: " + message)
}

func main() {
	sender := &NotificationSender{}
	sender.SendEmailNotification("Your task is overdue.")
	sender.SendSMSNotification("Your task is overdue.")
}

```

And update`AlertService`to handle both:

**javascript**

```javascript
class AlertService {
    public void notify(String type, String message) {
        NotificationSender sender = new NotificationSender();

        if ("Email".equals(type)) {
            sender.sendEmailNotification(message);
        } else if ("SMS".equals(type)) {
            sender.sendSMSNotification(message);
        }
    }
}
```

**python**

```python
class NotificationSender:
    def send_email_notification(self, message):
        print(f"Sending email: {message}")

    def send_sms_notification(self, message):
        print(f"Sending SMS: {message}")


class AlertService:
    def notify(self, notification_type, message):
        sender = NotificationSender()

        if notification_type == "Email":
            sender.send_email_notification(message)
        elif notification_type == "SMS":
            sender.send_sms_notification(message)


if __name__ == "__main__":
    alert_service = AlertService()
    alert_service.notify("Email", "Your task is overdue.")
    alert_service.notify("SMS", "Your task is overdue.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        AlertService alertService = new AlertService();
        alertService.notify("Email", "Your task is overdue.");
        alertService.notify("SMS", "Your task is overdue.");
    }
}

class NotificationSender {
    public void sendEmailNotification(String message) {
        System.out.println("Sending email: " + message);
    }

    public void sendSMSNotification(String message) {
        System.out.println("Sending SMS: " + message);
    }
}

class AlertService {
    public void notify(String type, String message) {
        NotificationSender sender = new NotificationSender();

        if ("Email".equals(type)) {
            sender.sendEmailNotification(message);
        } else if ("SMS".equals(type)) {
            sender.sendSMSNotification(message);
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class NotificationSender {
public:
    void sendEmailNotification(const string& message) {
        cout << "Sending email: " << message << endl;
    }

    void sendSMSNotification(const string& message) {
        cout << "Sending SMS: " << message << endl;
    }
};

class AlertService {
public:
    void notify(const string& type, const string& message) {
        NotificationSender sender;

        if (type == "Email") {
            sender.sendEmailNotification(message);
        } else if (type == "SMS") {
            sender.sendSMSNotification(message);
        }
    }
};

int main() {
    AlertService alertService;
    alertService.notify("Email", "Your task is overdue.");
    alertService.notify("SMS", "Your task is overdue.");
    return 0;
}
```

**csharp**

```csharp
using System;

class NotificationSender
{
    public void SendEmailNotification(string message)
    {
        Console.WriteLine("Sending email: " + message);
    }

    public void SendSMSNotification(string message)
    {
        Console.WriteLine("Sending SMS: " + message);
    }
}

class AlertService
{
    public void Notify(string type, string message)
    {
        NotificationSender sender = new NotificationSender();

        if ("Email" == type)
        {
            sender.SendEmailNotification(message);
        }
        else if ("SMS" == type)
        {
            sender.SendSMSNotification(message);
        }
    }
}

class Program
{
    static void Main(string[] args)
    {
        AlertService alertService = new AlertService();
        alertService.Notify("Email", "Your task is overdue.");
        alertService.Notify("SMS", "Your task is overdue.");
    }
}
```

**go**

```go
package main

import "fmt"

type NotificationSender struct{}

func (s *NotificationSender) SendEmailNotification(message string) {
	fmt.Println("Sending email: " + message)
}

func (s *NotificationSender) SendSMSNotification(message string) {
	fmt.Println("Sending SMS: " + message)
}

type AlertService struct{}

func (a *AlertService) Notify(notificationType string, message string) {
	sender := &NotificationSender{}

	if notificationType == "Email" {
		sender.SendEmailNotification(message)
	} else if notificationType == "SMS" {
		sender.SendSMSNotification(message)
	}
}

func main() {
	alertService := &AlertService{}
	alertService.Notify("Email", "Your task is overdue.")
	alertService.Notify("SMS", "Your task is overdue.")
}

```

Then Slack integration gets requested. Then WhatsApp. Then push notifications.

Every single time you reopen the same class. You add another method. You add another `else if`. And every single time, you put everything that already works at risk.

---

## 1. Why This Hurts More Than You Think

**Bugs sneak in through the back door.** You are editing working, tested, production code. A misplaced variable or a copy-paste slip can silently break email notifications while you were only trying to add Slack support.

**Testing never ends.** Every change forces you to retest everything not just the new channel. Did email still work after the Slack update? Did SMS break when you added WhatsApp? You can never be sure without running it all again.

**The class becomes unreadable.** One massive class handling five different notification channels, full of branching logic, is a nightmare for anyone new to the codebase. Nobody knows where one responsibility ends and another begins.

**Growth becomes the enemy.** The more notification types you add, the more fragile and bloated the class becomes. What started as 10 lines is now 200 and growing.

This constant reopening and rewriting of existing code is exactly what the **Open-Closed Principle** exists to prevent.

## 2. Introducing the Open-Closed Principle (OCP)

> "Software entities should be open for extension, but closed for modification."

Let's break that down:

**Open for Extension:** When new requirements arrive like a new notification channel you should be able to add new behavior by writing new code, not rewriting old code.

**Closed for Modification:** Once a class is written, tested, and working, it should not need to be touched just because something new is being added.

Sounds impossible, right? How do you add new behavior without changing anything?

The answer is **abstraction.**

Instead of programming against concrete implementations, you program against **interfaces.** New behavior comes from new classes that implement the existing interface not from editing classes that already work.

The diagram below shows what an OCP-compliant notification system looks like. The `AlertService` depends on a `NotificationChannel` interface, and each concrete channel implements that interface.

Adding a new channel like `WhatsAppNotification` means creating one new class. Nothing existing is touched. Nothing existing can break.

![image.png](../images/ocp/1778245771476-1bb6a4a1.png)

Notice how `AlertService` only knows about the `NotificationChannel` interface. It has absolutely no idea whether it is sending an email, an SMS, a Slack message, or a WhatsApp alert.

Each concrete implementation plugs in freely and the core system never needs to change.

---

## 3. Why Does OCP Matter?

Before jumping into implementation, let's understand why this principle is actually worth the effort.

**Safer to maintain.** Adding new notification channels means writing new code, not editing old code. Your existing email and SMS logic stays untouched and trustworthy.

**Scales without pain.** Ten notification channels or twenty — it doesn't matter. Each one is its own isolated class. The core system never feels the weight of growth.

**Fewer regressions.** You cannot break what you don't touch. Since existing classes are never modified, already-working features stay working.

**Test once, trust forever.** New channels are tested in isolation. You don't need to rerun tests for email every time you add Slack support.

**Reusable by design.** A `NotificationChannel` interface that works in your project management tool today can plug straight into your CRM tomorrow.

Now let's build it.

---

## 4. Implementing OCP

Let's rebuild our `NotificationSender` the right way using abstraction to make it open for extension and closed for modification.

---

##### Step 1: Define an Interface

We create a `NotificationChannel` interface that sets the contract. Every notification type must implement a `send` method.

**javascript**

```javascript
interface NotificationChannel {
    void send(String message);
}
```

**python**

```python
from abc import ABC, abstractmethod


class NotificationChannel(ABC):
    @abstractmethod
    def send(self, message):
        pass


class EmailNotification(NotificationChannel):
    def send(self, message):
        print(f"Sending email: {message}")


if __name__ == "__main__":
    channel = EmailNotification()
    channel.send("Your task is overdue.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        NotificationChannel channel = new EmailNotification();
        channel.send("Your task is overdue.");
    }
}

interface NotificationChannel {
    void send(String message);
}

class EmailNotification implements NotificationChannel {
    public void send(String message) {
        System.out.println("Sending email: " + message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class NotificationChannel {
public:
    virtual void send(const string& message) = 0;
    virtual ~NotificationChannel() = default;
};

class EmailNotification : public NotificationChannel {
public:
    void send(const string& message) override {
        cout << "Sending email: " << message << endl;
    }
};

int main() {
    EmailNotification channel;
    channel.send("Your task is overdue.");
    return 0;
}
```

**csharp**

```csharp
using System;

interface INotificationChannel
{
    void Send(string message);
}

class EmailNotification : INotificationChannel
{
    public void Send(string message)
    {
        Console.WriteLine("Sending email: " + message);
    }
}

class Program
{
    static void Main(string[] args)
    {
        INotificationChannel channel = new EmailNotification();
        channel.Send("Your task is overdue.");
    }
}
```

**go**

```go
package main

import "fmt"

type NotificationChannel interface {
	Send(message string)
}

type EmailNotification struct{}

func (n *EmailNotification) Send(message string) {
	fmt.Println("Sending email: " + message)
}

func main() {
	var channel NotificationChannel = &EmailNotification{}
	channel.Send("Your task is overdue.")
}

```

##### Step 2: Implement Concrete Channels

Each notification type gets its own class. Each class is self-contained and knows only about its own delivery logic.

**javascript**

```javascript
class EmailNotification implements NotificationChannel {
    @Override
    public void send(String message) {
        System.out.println("Sending email: " + message);
        // Email delivery logic
    }
}

class SMSNotification implements NotificationChannel {
    @Override
    public void send(String message) {
        System.out.println("Sending SMS: " + message);
        // SMS delivery logic
    }
}

// Adding a new channel without touching anything existing!
class SlackNotification implements NotificationChannel {
    @Override
    public void send(String message) {
        System.out.println("Sending Slack message: " + message);
        // Slack API logic
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class NotificationChannel(ABC):
    @abstractmethod
    def send(self, message):
        pass


class EmailNotification(NotificationChannel):
    def send(self, message):
        print(f"Sending email: {message}")
        # Email delivery logic


class SMSNotification(NotificationChannel):
    def send(self, message):
        print(f"Sending SMS: {message}")
        # SMS delivery logic


# Adding a new channel without touching anything existing!
class SlackNotification(NotificationChannel):
    def send(self, message):
        print(f"Sending Slack message: {message}")
        # Slack API logic


if __name__ == "__main__":
    channels = [EmailNotification(), SMSNotification(), SlackNotification()]
    for channel in channels:
        channel.send("Your task is overdue.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        NotificationChannel[] channels = { new EmailNotification(), new SMSNotification(), new SlackNotification() };
        for (NotificationChannel channel : channels) {
            channel.send("Your task is overdue.");
        }
    }
}

interface NotificationChannel {
    void send(String message);
}

class EmailNotification implements NotificationChannel {
    @Override
    public void send(String message) {
        System.out.println("Sending email: " + message);
        // Email delivery logic
    }
}

class SMSNotification implements NotificationChannel {
    @Override
    public void send(String message) {
        System.out.println("Sending SMS: " + message);
        // SMS delivery logic
    }
}

// Adding a new channel without touching anything existing!
class SlackNotification implements NotificationChannel {
    @Override
    public void send(String message) {
        System.out.println("Sending Slack message: " + message);
        // Slack API logic
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>
using namespace std;

class NotificationChannel {
public:
    virtual void send(const string& message) = 0;
    virtual ~NotificationChannel() = default;
};

class EmailNotification : public NotificationChannel {
public:
    void send(const string& message) override {
        cout << "Sending email: " << message << endl;
        // Email delivery logic
    }
};

class SMSNotification : public NotificationChannel {
public:
    void send(const string& message) override {
        cout << "Sending SMS: " << message << endl;
        // SMS delivery logic
    }
};

// Adding a new channel without touching anything existing!
class SlackNotification : public NotificationChannel {
public:
    void send(const string& message) override {
        cout << "Sending Slack message: " << message << endl;
        // Slack API logic
    }
};

int main() {
    vector<unique_ptr<NotificationChannel>> channels;
    channels.push_back(make_unique<EmailNotification>());
    channels.push_back(make_unique<SMSNotification>());
    channels.push_back(make_unique<SlackNotification>());

    for (auto& channel : channels) {
        channel->send("Your task is overdue.");
    }
    return 0;
}
```

**csharp**

```csharp
using System;

interface INotificationChannel
{
    void Send(string message);
}

class EmailNotification : INotificationChannel
{
    public void Send(string message)
    {
        Console.WriteLine("Sending email: " + message);
    }
}

class SMSNotification : INotificationChannel
{
    public void Send(string message)
    {
        Console.WriteLine("Sending SMS: " + message);
    }
}

class SlackNotification : INotificationChannel
{
    public void Send(string message)
    {
        Console.WriteLine("Sending Slack message: " + message);
    }
}

class Program
{
    static void Main(string[] args)
    {
        INotificationChannel[] channels = { new EmailNotification(), new SMSNotification(), new SlackNotification() };
        foreach (INotificationChannel channel in channels)
        {
            channel.Send("Your task is overdue.");
        }
    }
}
```

**go**

```go
package main

import "fmt"

type NotificationChannel interface {
	Send(message string)
}

type EmailNotification struct{}

func (n *EmailNotification) Send(message string) {
	fmt.Println("Sending email: " + message)
}

type SMSNotification struct{}

func (n *SMSNotification) Send(message string) {
	fmt.Println("Sending SMS: " + message)
}

type SlackNotification struct{}

func (n *SlackNotification) Send(message string) {
	fmt.Println("Sending Slack message: " + message)
}

func main() {
	channels := []NotificationChannel{&EmailNotification{}, &SMSNotification{}, &SlackNotification{}}
	for _, channel := range channels {
		channel.Send("Your task is overdue.")
	}
}

```

##### Step 3: Refactor the Sender to Use the Abstraction

`NotificationSender` now depends on the interface not on any concrete channel. No `if-else`. No `switch`. No reason to ever change this class again.

**javascript**

```javascript
class NotificationSender {
    public void send(NotificationChannel channel, String message) {
        // Doesn't care if it's Email, SMS, Slack or WhatsApp
        // It just knows it can call send()
        channel.send(message);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class NotificationChannel(ABC):
    @abstractmethod
    def send(self, message):
        pass


class EmailNotification(NotificationChannel):
    def send(self, message):
        print(f"Sending email: {message}")


class NotificationSender:
    def send(self, channel, message):
        # Doesn't care if it's Email, SMS, Slack or WhatsApp
        # It just knows it can call send()
        channel.send(message)


if __name__ == "__main__":
    sender = NotificationSender()
    sender.send(EmailNotification(), "Your task is overdue.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        NotificationSender sender = new NotificationSender();
        sender.send(new EmailNotification(), "Your task is overdue.");
    }
}

interface NotificationChannel {
    void send(String message);
}

class EmailNotification implements NotificationChannel {
    public void send(String message) {
        System.out.println("Sending email: " + message);
    }
}

class NotificationSender {
    public void send(NotificationChannel channel, String message) {
        // Doesn't care if it's Email, SMS, Slack or WhatsApp
        // It just knows it can call send()
        channel.send(message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class NotificationChannel {
public:
    virtual void send(const string& message) = 0;
    virtual ~NotificationChannel() = default;
};

class EmailNotification : public NotificationChannel {
public:
    void send(const string& message) override {
        cout << "Sending email: " << message << endl;
    }
};

class NotificationSender {
public:
    void send(NotificationChannel& channel, const string& message) {
        // Doesn't care if it's Email, SMS, Slack or WhatsApp
        // It just knows it can call send()
        channel.send(message);
    }
};

int main() {
    NotificationSender sender;
    EmailNotification channel;
    sender.send(channel, "Your task is overdue.");
    return 0;
}
```

**csharp**

```csharp
using System;

interface INotificationChannel
{
    void Send(string message);
}

class EmailNotification : INotificationChannel
{
    public void Send(string message)
    {
        Console.WriteLine("Sending email: " + message);
    }
}

class NotificationSender
{
    public void Send(INotificationChannel channel, string message)
    {
        channel.Send(message);
    }
}

class Program
{
    static void Main(string[] args)
    {
        NotificationSender sender = new NotificationSender();
        sender.Send(new EmailNotification(), "Your task is overdue.");
    }
}
```

**go**

```go
package main

import "fmt"

type NotificationChannel interface {
	Send(message string)
}

type EmailNotification struct{}

func (n *EmailNotification) Send(message string) {
	fmt.Println("Sending email: " + message)
}

type NotificationSender struct{}

func (s *NotificationSender) Send(channel NotificationChannel, message string) {
	channel.Send(message)
}

func main() {
	sender := &NotificationSender{}
	sender.Send(&EmailNotification{}, "Your task is overdue.")
}

```

##### Step 4: Final Alert Service Implementation

`AlertService` simply passes the channel to the sender. It doesn't care which channel it is it just delegates.

**javascript**

```javascript
class AlertService {
    public void notify(NotificationChannel channel, String message) {
        NotificationSender sender = new NotificationSender();
        sender.send(channel, message);
    }
}

```

**python**

```python
from abc import ABC, abstractmethod


class NotificationChannel(ABC):
    @abstractmethod
    def send(self, message):
        pass


class EmailNotification(NotificationChannel):
    def send(self, message):
        print(f"Sending email: {message}")


class NotificationSender:
    def send(self, channel, message):
        channel.send(message)


class AlertService:
    def notify(self, channel, message):
        sender = NotificationSender()
        sender.send(channel, message)


if __name__ == "__main__":
    alert_service = AlertService()
    alert_service.notify(EmailNotification(), "Your task is overdue.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        AlertService alertService = new AlertService();
        alertService.notify(new EmailNotification(), "Your task is overdue.");
    }
}

interface NotificationChannel {
    void send(String message);
}

class EmailNotification implements NotificationChannel {
    public void send(String message) {
        System.out.println("Sending email: " + message);
    }
}

class NotificationSender {
    public void send(NotificationChannel channel, String message) {
        channel.send(message);
    }
}

class AlertService {
    public void notify(NotificationChannel channel, String message) {
        NotificationSender sender = new NotificationSender();
        sender.send(channel, message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class NotificationChannel {
public:
    virtual void send(const string& message) = 0;
    virtual ~NotificationChannel() = default;
};

class EmailNotification : public NotificationChannel {
public:
    void send(const string& message) override {
        cout << "Sending email: " << message << endl;
    }
};

class NotificationSender {
public:
    void send(NotificationChannel& channel, const string& message) {
        channel.send(message);
    }
};

class AlertService {
public:
    void notify(NotificationChannel& channel, const string& message) {
        NotificationSender sender;
        sender.send(channel, message);
    }
};

int main() {
    AlertService alertService;
    EmailNotification channel;
    alertService.notify(channel, "Your task is overdue.");
    return 0;
}
```

**csharp**

```csharp
using System;

interface INotificationChannel
{
    void Send(string message);
}

class EmailNotification : INotificationChannel
{
    public void Send(string message)
    {
        Console.WriteLine("Sending email: " + message);
    }
}

class NotificationSender
{
    public void Send(INotificationChannel channel, string message)
    {
        channel.Send(message);
    }
}

class AlertService
{
    public void Notify(INotificationChannel channel, string message)
    {
        NotificationSender sender = new NotificationSender();
        sender.Send(channel, message);
    }
}

class Program
{
    static void Main(string[] args)
    {
        AlertService alertService = new AlertService();
        alertService.Notify(new EmailNotification(), "Your task is overdue.");
    }
}
```

**go**

```go
package main

import "fmt"

type NotificationChannel interface {
	Send(message string)
}

type EmailNotification struct{}

func (n *EmailNotification) Send(message string) {
	fmt.Println("Sending email: " + message)
}

type NotificationSender struct{}

func (s *NotificationSender) Send(channel NotificationChannel, message string) {
	channel.Send(message)
}

type AlertService struct{}

func (a *AlertService) Notify(channel NotificationChannel, message string) {
	sender := &NotificationSender{}
	sender.Send(channel, message)
}

func main() {
	alertService := &AlertService{}
	alertService.Notify(&EmailNotification{}, "Your task is overdue.")
}

```

##### Step 5: Usage

**javascript**

```javascript
AlertService alert = new AlertService(); 

alert.notify(new EmailNotification(), "Your task is overdue."); 
alert.notify(new SMSNotification(), "Your task is overdue."); 
alert.notify(new SlackNotification(), "Your task is overdue.");
```

**python**

```python
from abc import ABC, abstractmethod


class NotificationChannel(ABC):
    @abstractmethod
    def send(self, message):
        pass


class EmailNotification(NotificationChannel):
    def send(self, message):
        print(f"Sending email: {message}")


class SMSNotification(NotificationChannel):
    def send(self, message):
        print(f"Sending SMS: {message}")


class SlackNotification(NotificationChannel):
    def send(self, message):
        print(f"Sending Slack message: {message}")


class NotificationSender:
    def send(self, channel, message):
        channel.send(message)


class AlertService:
    def notify(self, channel, message):
        sender = NotificationSender()
        sender.send(channel, message)


if __name__ == "__main__":
    alert = AlertService()

    alert.notify(EmailNotification(), "Your task is overdue.")
    alert.notify(SMSNotification(), "Your task is overdue.")
    alert.notify(SlackNotification(), "Your task is overdue.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        AlertService alert = new AlertService();

        alert.notify(new EmailNotification(), "Your task is overdue.");
        alert.notify(new SMSNotification(), "Your task is overdue.");
        alert.notify(new SlackNotification(), "Your task is overdue.");
    }
}

interface NotificationChannel {
    void send(String message);
}

class EmailNotification implements NotificationChannel {
    public void send(String message) {
        System.out.println("Sending email: " + message);
    }
}

class SMSNotification implements NotificationChannel {
    public void send(String message) {
        System.out.println("Sending SMS: " + message);
    }
}

class SlackNotification implements NotificationChannel {
    public void send(String message) {
        System.out.println("Sending Slack message: " + message);
    }
}

class NotificationSender {
    public void send(NotificationChannel channel, String message) {
        channel.send(message);
    }
}

class AlertService {
    public void notify(NotificationChannel channel, String message) {
        NotificationSender sender = new NotificationSender();
        sender.send(channel, message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class NotificationChannel {
public:
    virtual void send(const string& message) = 0;
    virtual ~NotificationChannel() = default;
};

class EmailNotification : public NotificationChannel {
public:
    void send(const string& message) override {
        cout << "Sending email: " << message << endl;
    }
};

class SMSNotification : public NotificationChannel {
public:
    void send(const string& message) override {
        cout << "Sending SMS: " << message << endl;
    }
};

class SlackNotification : public NotificationChannel {
public:
    void send(const string& message) override {
        cout << "Sending Slack message: " << message << endl;
    }
};

class NotificationSender {
public:
    void send(NotificationChannel& channel, const string& message) {
        channel.send(message);
    }
};

class AlertService {
public:
    void notify(NotificationChannel& channel, const string& message) {
        NotificationSender sender;
        sender.send(channel, message);
    }
};

int main() {
    AlertService alert;
    EmailNotification email;
    SMSNotification sms;
    SlackNotification slack;

    alert.notify(email, "Your task is overdue.");
    alert.notify(sms, "Your task is overdue.");
    alert.notify(slack, "Your task is overdue.");
    return 0;
}
```

**csharp**

```csharp
using System;

interface INotificationChannel
{
    void Send(string message);
}

class EmailNotification : INotificationChannel
{
    public void Send(string message)
    {
        Console.WriteLine("Sending email: " + message);
    }
}

class SMSNotification : INotificationChannel
{
    public void Send(string message)
    {
        Console.WriteLine("Sending SMS: " + message);
    }
}

class SlackNotification : INotificationChannel
{
    public void Send(string message)
    {
        Console.WriteLine("Sending Slack message: " + message);
    }
}

class NotificationSender
{
    public void Send(INotificationChannel channel, string message)
    {
        channel.Send(message);
    }
}

class AlertService
{
    public void Notify(INotificationChannel channel, string message)
    {
        NotificationSender sender = new NotificationSender();
        sender.Send(channel, message);
    }
}

class Program
{
    static void Main(string[] args)
    {
        AlertService alert = new AlertService();

        alert.Notify(new EmailNotification(), "Your task is overdue.");
        alert.Notify(new SMSNotification(), "Your task is overdue.");
        alert.Notify(new SlackNotification(), "Your task is overdue.");
    }
}
```

**go**

```go
package main

import "fmt"

type NotificationChannel interface {
	Send(message string)
}

type EmailNotification struct{}

func (n *EmailNotification) Send(message string) {
	fmt.Println("Sending email: " + message)
}

type SMSNotification struct{}

func (n *SMSNotification) Send(message string) {
	fmt.Println("Sending SMS: " + message)
}

type SlackNotification struct{}

func (n *SlackNotification) Send(message string) {
	fmt.Println("Sending Slack message: " + message)
}

type NotificationSender struct{}

func (s *NotificationSender) Send(channel NotificationChannel, message string) {
	channel.Send(message)
}

type AlertService struct{}

func (a *AlertService) Notify(channel NotificationChannel, message string) {
	sender := &NotificationSender{}
	sender.Send(channel, message)
}

func main() {
	alert := &AlertService{}

	alert.Notify(&EmailNotification{}, "Your task is overdue.")
	alert.Notify(&SMSNotification{}, "Your task is overdue.")
	alert.Notify(&SlackNotification{}, "Your task is overdue.")
}

```

Now the client wants WhatsApp notifications? Push notifications? In-app alerts?

Create a new class that implements `NotificationChannel`. Implement its `send` method. Done.

`NotificationSender` never changes. `AlertService` never changes. The entire existing system stays exactly as it was closed for modification, open for whatever comes next.

## 5. Common Pitfalls While Applying OCP

OCP sounds clean in theory. In practice, these are the mistakes developers make most often.

---

**Abstracting Everything Too Early**

Not every class needs an interface. If your app sends notifications via email only and there's no real chance that changes building a full `NotificationChannel` abstraction is wasted effort. Premature abstraction creates complexity without delivering any real benefit. Apply OCP where change is *likely*, not where it's *imaginable*.

---

**Thinking "Closed" Means Frozen**

"Closed for modification" does not mean the class is untouchable forever. If there's a bug, fix it. If the logic needs refactoring for clarity, refactor it. OCP only applies to *adding new behavior* not to correcting mistakes or improving existing code.

---

**Building Abstraction Layers Nobody Asked For**

Four interfaces, three abstract classes, and two factory patterns just to send a message. This is abstraction for abstraction's sake and it makes the code harder to read, harder to debug, and harder to onboard new developers. Clarity is the goal. Abstraction is just a tool to get there.

---

**Applying OCP Mechanically**

Slapping interfaces onto everything without understanding *why* produces code that looks OCP-compliant but isn't actually more maintainable. Always ask what is likely to change here? Who benefits from this extension point? OCP without that thinking is just extra boilerplate.

---

**Putting Extension Points in the Wrong Places**

This is the most costly mistake. You build a beautifully flexible notification system — but hardcode the business rules that actually change every sprint. OCP only helps when you identify the *right* places to leave open. That instinct comes from understanding your domain, not just the principle.

---

## 6. Common Questions About OCP

---

**"Does OCP mean I can never touch existing code?"**

Not at all. Bugs get fixed. Code gets refactored. OCP simply means you shouldn't have to reopen working, tested code just to *add something new*. Extension through new classes not edits to old ones is the goal.

---

**"Should I apply OCP to every class I write?"**

No. Start simple. Apply OCP in areas where you *genuinely anticipate variation* payment methods, notification channels, report formats, third-party integrations. Stable, low-change code doesn't need it. Forcing OCP everywhere is just over-engineering with extra steps.

---

**"Isn't creating a new class for every feature overkill?"**

It feels that way at first. But compare it to the alternative a bloated class full of branching logic that breaks every time you breathe near it. A few extra focused classes is a small price for a system that stays clean, testable, and safe to extend for years.
