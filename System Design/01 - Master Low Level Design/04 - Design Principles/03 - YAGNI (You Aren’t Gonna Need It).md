# YAGNI (You Aren’t Gonna Need It)

*Master Low Level Design › Design Principles*

Source: https://algorithmxlr8.io/lld/yagni

## 1. What Is the YAGNI Principle?

*"Always implement things when you actually need them, never when you just foresee that you need them."* Ron Jeffries, co-founder of Extreme Programming

YAGNI is not about writing sloppy code. It is not about ignoring good design. It is about one simple discipline: **do not add something until a real requirement demands it.**

Every time you catch yourself thinking:

- *"We might need this later"*
- *"Let me make this flexible just in case"*
- *"What if the requirements change someday"*

That is YAGNI warning you to stop.

When the need actually arrives, you will have much better information about what to build and how to build it. Building it today based on a guess is almost always wrong.

---

## 2. The Real World Problem

Let's say you are building a feature for a food delivery app. The requirement is simple. A customer places an order, and the app sends them a confirmation message. That is it.

But then the thinking starts.

*What if we need to support email later? Better add a messaging interface. What if we add SMS? Better build a provider system. What if third party services want to plug in? Better create a factory.*

So instead of writing a simple notification sender, the developer builds this:

#### Without YAGNI

##### Step 1: Create an interface for all possible message types

**java**

```java
import java.util.Date;

public class Main {
    public static void main(String[] args) {
        IMessageProvider provider = new SmsMessageProvider();
        provider.sendMessage("user123", "Your order has been placed");
        provider.scheduleMessage("user123", "Your order is on the way", new Date(0));
        provider.cancelMessage("msg-1");
    }
}

interface IMessageProvider {
    void sendMessage(String userId, String text);
    void scheduleMessage(String userId, String text, Date time);
    void cancelMessage(String messageId);
}

class SmsMessageProvider implements IMessageProvider {
    public void sendMessage(String userId, String text) {
        System.out.println("SMS to " + userId + ": " + text);
    }

    public void scheduleMessage(String userId, String text, Date time) {
        System.out.println("Scheduled SMS to " + userId + ": " + text);
    }

    public void cancelMessage(String messageId) {
        System.out.println("Cancelled message " + messageId);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod
from datetime import datetime


class IMessageProvider(ABC):
    @abstractmethod
    def sendMessage(self, userId, text):
        pass

    @abstractmethod
    def scheduleMessage(self, userId, text, time):
        pass

    @abstractmethod
    def cancelMessage(self, messageId):
        pass


class SmsMessageProvider(IMessageProvider):
    def sendMessage(self, userId, text):
        print("SMS to " + userId + ": " + text)

    def scheduleMessage(self, userId, text, time):
        print("Scheduled SMS to " + userId + ": " + text)

    def cancelMessage(self, messageId):
        print("Cancelled message " + messageId)


def main():
    provider = SmsMessageProvider()
    provider.sendMessage("user123", "Your order has been placed")
    provider.scheduleMessage("user123", "Your order is on the way", datetime(1970, 1, 1))
    provider.cancelMessage("msg-1")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>

using namespace std;

struct Date {
    long long millis;
};

class IMessageProvider {
public:
    virtual void sendMessage(string userId, string text) = 0;
    virtual void scheduleMessage(string userId, string text, Date time) = 0;
    virtual void cancelMessage(string messageId) = 0;
    virtual ~IMessageProvider() = default;
};

class SmsMessageProvider : public IMessageProvider {
public:
    void sendMessage(string userId, string text) override {
        cout << "SMS to " << userId << ": " << text << endl;
    }

    void scheduleMessage(string userId, string text, Date time) override {
        cout << "Scheduled SMS to " << userId << ": " << text << endl;
    }

    void cancelMessage(string messageId) override {
        cout << "Cancelled message " << messageId << endl;
    }
};

int main() {
    SmsMessageProvider sms;
    IMessageProvider* provider = &sms;
    provider->sendMessage("user123", "Your order has been placed");
    provider->scheduleMessage("user123", "Your order is on the way", Date{0});
    provider->cancelMessage("msg-1");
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
        IMessageProvider provider = new SmsMessageProvider();
        provider.SendMessage("user123", "Your order has been placed");
        provider.ScheduleMessage("user123", "Your order is on the way", new DateTime(1970, 1, 1));
        provider.CancelMessage("msg-1");
    }
}

interface IMessageProvider
{
    void SendMessage(string userId, string text);
    void ScheduleMessage(string userId, string text, DateTime time);
    void CancelMessage(string messageId);
}

class SmsMessageProvider : IMessageProvider
{
    public void SendMessage(string userId, string text)
    {
        Console.WriteLine("SMS to " + userId + ": " + text);
    }

    public void ScheduleMessage(string userId, string text, DateTime time)
    {
        Console.WriteLine("Scheduled SMS to " + userId + ": " + text);
    }

    public void CancelMessage(string messageId)
    {
        Console.WriteLine("Cancelled message " + messageId);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type IMessageProvider interface {
	SendMessage(userId string, text string)
	ScheduleMessage(userId string, text string, sendAt time.Time)
	CancelMessage(messageId string)
}

type SmsMessageProvider struct{}

func (p *SmsMessageProvider) SendMessage(userId string, text string) {
	fmt.Println("SMS to " + userId + ": " + text)
}

func (p *SmsMessageProvider) ScheduleMessage(userId string, text string, sendAt time.Time) {
	fmt.Println("Scheduled SMS to " + userId + ": " + text)
}

func (p *SmsMessageProvider) CancelMessage(messageId string) {
	fmt.Println("Cancelled message " + messageId)
}

func main() {
	var provider IMessageProvider = &SmsMessageProvider{}
	provider.SendMessage("user123", "Your order has been placed")
	provider.ScheduleMessage("user123", "Your order is on the way", time.Unix(0, 0))
	provider.CancelMessage("msg-1")
}
```

##### Step 2: Create a factory to manage providers

**java**

```java
import java.util.Date;
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        MessageProviderFactory factory = new MessageProviderFactory();
        factory.register("sms", new SmsMessageProvider());
        factory.getProvider("sms").sendMessage("user123", "Your order has been placed");
        try {
            factory.getProvider("email");
        } catch (UnsupportedOperationException e) {
            System.out.println("Error: " + e.getMessage());
        }
    }
}

interface IMessageProvider {
    void sendMessage(String userId, String text);
    void scheduleMessage(String userId, String text, Date time);
    void cancelMessage(String messageId);
}

class SmsMessageProvider implements IMessageProvider {
    public void sendMessage(String userId, String text) {
        System.out.println("SMS to " + userId + ": " + text);
    }

    public void scheduleMessage(String userId, String text, Date time) {
        System.out.println("Scheduled SMS to " + userId + ": " + text);
    }

    public void cancelMessage(String messageId) {
        System.out.println("Cancelled message " + messageId);
    }
}

class MessageProviderFactory {
    private final Map<String, IMessageProvider> providers = new HashMap<>();

    public void register(String type, IMessageProvider provider) {
        providers.put(type, provider);
    }

    public IMessageProvider getProvider(String type) {
        IMessageProvider provider = providers.get(type);
        if (provider == null) {
            throw new UnsupportedOperationException(
                "No provider for type: " + type);
        }
        return provider;
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class IMessageProvider(ABC):
    @abstractmethod
    def sendMessage(self, userId, text):
        pass

    @abstractmethod
    def scheduleMessage(self, userId, text, time):
        pass

    @abstractmethod
    def cancelMessage(self, messageId):
        pass


class SmsMessageProvider(IMessageProvider):
    def sendMessage(self, userId, text):
        print("SMS to " + userId + ": " + text)

    def scheduleMessage(self, userId, text, time):
        print("Scheduled SMS to " + userId + ": " + text)

    def cancelMessage(self, messageId):
        print("Cancelled message " + messageId)


class MessageProviderFactory:
    def __init__(self):
        self.providers = {}

    def register(self, type, provider):
        self.providers[type] = provider

    def getProvider(self, type):
        provider = self.providers.get(type)
        if provider is None:
            raise NotImplementedError("No provider for type: " + type)
        return provider


def main():
    factory = MessageProviderFactory()
    factory.register("sms", SmsMessageProvider())
    factory.getProvider("sms").sendMessage("user123", "Your order has been placed")
    try:
        factory.getProvider("email")
    except NotImplementedError as e:
        print("Error: " + str(e))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>

using namespace std;

struct Date {
    long long millis;
};

class IMessageProvider {
public:
    virtual void sendMessage(string userId, string text) = 0;
    virtual void scheduleMessage(string userId, string text, Date time) = 0;
    virtual void cancelMessage(string messageId) = 0;
    virtual ~IMessageProvider() = default;
};

class SmsMessageProvider : public IMessageProvider {
public:
    void sendMessage(string userId, string text) override {
        cout << "SMS to " << userId << ": " << text << endl;
    }

    void scheduleMessage(string userId, string text, Date time) override {
        cout << "Scheduled SMS to " << userId << ": " << text << endl;
    }

    void cancelMessage(string messageId) override {
        cout << "Cancelled message " << messageId << endl;
    }
};

class MessageProviderFactory {
private:
    unordered_map<string, IMessageProvider*> providers;

public:
    void registerProvider(string type, IMessageProvider* provider) {
        providers[type] = provider;
    }

    IMessageProvider* getProvider(string type) {
        auto it = providers.find(type);
        if (it == providers.end()) {
            throw runtime_error("No provider for type: " + type);
        }
        return it->second;
    }
};

int main() {
    MessageProviderFactory factory;
    SmsMessageProvider sms;
    factory.registerProvider("sms", &sms);
    factory.getProvider("sms")->sendMessage("user123", "Your order has been placed");
    try {
        factory.getProvider("email");
    } catch (const runtime_error& e) {
        cout << "Error: " << e.what() << endl;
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
        MessageProviderFactory factory = new MessageProviderFactory();
        factory.Register("sms", new SmsMessageProvider());
        factory.GetProvider("sms").SendMessage("user123", "Your order has been placed");
        try
        {
            factory.GetProvider("email");
        }
        catch (NotSupportedException e)
        {
            Console.WriteLine("Error: " + e.Message);
        }
    }
}

interface IMessageProvider
{
    void SendMessage(string userId, string text);
    void ScheduleMessage(string userId, string text, DateTime time);
    void CancelMessage(string messageId);
}

class SmsMessageProvider : IMessageProvider
{
    public void SendMessage(string userId, string text)
    {
        Console.WriteLine("SMS to " + userId + ": " + text);
    }

    public void ScheduleMessage(string userId, string text, DateTime time)
    {
        Console.WriteLine("Scheduled SMS to " + userId + ": " + text);
    }

    public void CancelMessage(string messageId)
    {
        Console.WriteLine("Cancelled message " + messageId);
    }
}

class MessageProviderFactory
{
    private readonly Dictionary<string, IMessageProvider> providers = new Dictionary<string, IMessageProvider>();

    public void Register(string type, IMessageProvider provider)
    {
        providers[type] = provider;
    }

    public IMessageProvider GetProvider(string type)
    {
        IMessageProvider provider;
        if (!providers.TryGetValue(type, out provider))
        {
            throw new NotSupportedException("No provider for type: " + type);
        }
        return provider;
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"time"
)

type IMessageProvider interface {
	SendMessage(userId string, text string)
	ScheduleMessage(userId string, text string, sendAt time.Time)
	CancelMessage(messageId string)
}

type SmsMessageProvider struct{}

func (p *SmsMessageProvider) SendMessage(userId string, text string) {
	fmt.Println("SMS to " + userId + ": " + text)
}

func (p *SmsMessageProvider) ScheduleMessage(userId string, text string, sendAt time.Time) {
	fmt.Println("Scheduled SMS to " + userId + ": " + text)
}

func (p *SmsMessageProvider) CancelMessage(messageId string) {
	fmt.Println("Cancelled message " + messageId)
}

type MessageProviderFactory struct {
	providers map[string]IMessageProvider
}

func NewMessageProviderFactory() *MessageProviderFactory {
	return &MessageProviderFactory{providers: make(map[string]IMessageProvider)}
}

func (f *MessageProviderFactory) Register(providerType string, provider IMessageProvider) {
	f.providers[providerType] = provider
}

func (f *MessageProviderFactory) GetProvider(providerType string) (IMessageProvider, error) {
	provider, ok := f.providers[providerType]
	if !ok {
		return nil, errors.New("No provider for type: " + providerType)
	}
	return provider, nil
}

func main() {
	factory := NewMessageProviderFactory()
	factory.Register("sms", &SmsMessageProvider{})
	provider, _ := factory.GetProvider("sms")
	provider.SendMessage("user123", "Your order has been placed")
	if _, err := factory.GetProvider("email"); err != nil {
		fmt.Println("Error: " + err.Error())
	}
}
```

##### Step 3: Build an email adapter nobody asked for

**java**

```java
import java.util.Date;

public class Main {
    public static void main(String[] args) {
        IMessageProvider email = new EmailMessageAdapter();
        email.sendMessage("user123", "Your order has been placed");
        System.out.println("EmailMessageAdapter ran, nothing was sent");
    }
}

interface IMessageProvider {
    void sendMessage(String userId, String text);
    void scheduleMessage(String userId, String text, Date time);
    void cancelMessage(String messageId);
}

class EmailMessageAdapter implements IMessageProvider {
    public void sendMessage(String userId, String text) {
        // Email logic, not needed yet
    }

    public void scheduleMessage(String userId, String text, Date time) {
        // Not implemented, not needed
    }

    public void cancelMessage(String messageId) {
        // Not implemented, not needed
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class IMessageProvider(ABC):
    @abstractmethod
    def sendMessage(self, userId, text):
        pass

    @abstractmethod
    def scheduleMessage(self, userId, text, time):
        pass

    @abstractmethod
    def cancelMessage(self, messageId):
        pass


class EmailMessageAdapter(IMessageProvider):
    def sendMessage(self, userId, text):
        # Email logic, not needed yet
        pass

    def scheduleMessage(self, userId, text, time):
        # Not implemented, not needed
        pass

    def cancelMessage(self, messageId):
        # Not implemented, not needed
        pass


def main():
    email = EmailMessageAdapter()
    email.sendMessage("user123", "Your order has been placed")
    print("EmailMessageAdapter ran, nothing was sent")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>

using namespace std;

struct Date {
    long long millis;
};

class IMessageProvider {
public:
    virtual void sendMessage(string userId, string text) = 0;
    virtual void scheduleMessage(string userId, string text, Date time) = 0;
    virtual void cancelMessage(string messageId) = 0;
    virtual ~IMessageProvider() = default;
};

class EmailMessageAdapter : public IMessageProvider {
public:
    void sendMessage(string userId, string text) override {
        // Email logic, not needed yet
    }

    void scheduleMessage(string userId, string text, Date time) override {
        // Not implemented, not needed
    }

    void cancelMessage(string messageId) override {
        // Not implemented, not needed
    }
};

int main() {
    EmailMessageAdapter adapter;
    IMessageProvider* email = &adapter;
    email->sendMessage("user123", "Your order has been placed");
    cout << "EmailMessageAdapter ran, nothing was sent" << endl;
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
        IMessageProvider email = new EmailMessageAdapter();
        email.SendMessage("user123", "Your order has been placed");
        Console.WriteLine("EmailMessageAdapter ran, nothing was sent");
    }
}

interface IMessageProvider
{
    void SendMessage(string userId, string text);
    void ScheduleMessage(string userId, string text, DateTime time);
    void CancelMessage(string messageId);
}

class EmailMessageAdapter : IMessageProvider
{
    public void SendMessage(string userId, string text)
    {
        // Email logic, not needed yet
    }

    public void ScheduleMessage(string userId, string text, DateTime time)
    {
        // Not implemented, not needed
    }

    public void CancelMessage(string messageId)
    {
        // Not implemented, not needed
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"time"
)

type IMessageProvider interface {
	SendMessage(userId string, text string)
	ScheduleMessage(userId string, text string, sendAt time.Time)
	CancelMessage(messageId string)
}

type EmailMessageAdapter struct{}

func (a *EmailMessageAdapter) SendMessage(userId string, text string) {
	// Email logic, not needed yet
}

func (a *EmailMessageAdapter) ScheduleMessage(userId string, text string, sendAt time.Time) {
	// Not implemented, not needed
}

func (a *EmailMessageAdapter) CancelMessage(messageId string) {
	// Not implemented, not needed
}

func main() {
	var email IMessageProvider = &EmailMessageAdapter{}
	email.SendMessage("user123", "Your order has been placed")
	fmt.Println("EmailMessageAdapter ran, nothing was sent")
}
```

##### Step 4: Wire everything together in an engine

**java**

```java
import java.util.Date;
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        MessageProviderFactory factory = new MessageProviderFactory();
        factory.register("sms", new SmsMessageProvider());
        NotificationEngine engine = new NotificationEngine(factory);
        engine.notify("user123", "sms", "Your order has been placed");
    }
}

interface IMessageProvider {
    void sendMessage(String userId, String text);
    void scheduleMessage(String userId, String text, Date time);
    void cancelMessage(String messageId);
}

class SmsMessageProvider implements IMessageProvider {
    public void sendMessage(String userId, String text) {
        System.out.println("SMS to " + userId + ": " + text);
    }

    public void scheduleMessage(String userId, String text, Date time) {
        System.out.println("Scheduled SMS to " + userId + ": " + text);
    }

    public void cancelMessage(String messageId) {
        System.out.println("Cancelled message " + messageId);
    }
}

class MessageProviderFactory {
    private final Map<String, IMessageProvider> providers = new HashMap<>();

    public void register(String type, IMessageProvider provider) {
        providers.put(type, provider);
    }

    public IMessageProvider getProvider(String type) {
        IMessageProvider provider = providers.get(type);
        if (provider == null) {
            throw new UnsupportedOperationException(
                "No provider for type: " + type);
        }
        return provider;
    }
}

class NotificationEngine {
    private final MessageProviderFactory factory;

    public NotificationEngine(MessageProviderFactory factory) {
        this.factory = factory;
    }

    public void notify(String userId, String type, String text) {
        IMessageProvider provider = factory.getProvider(type);
        provider.sendMessage(userId, text);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class IMessageProvider(ABC):
    @abstractmethod
    def sendMessage(self, userId, text):
        pass

    @abstractmethod
    def scheduleMessage(self, userId, text, time):
        pass

    @abstractmethod
    def cancelMessage(self, messageId):
        pass


class SmsMessageProvider(IMessageProvider):
    def sendMessage(self, userId, text):
        print("SMS to " + userId + ": " + text)

    def scheduleMessage(self, userId, text, time):
        print("Scheduled SMS to " + userId + ": " + text)

    def cancelMessage(self, messageId):
        print("Cancelled message " + messageId)


class MessageProviderFactory:
    def __init__(self):
        self.providers = {}

    def register(self, type, provider):
        self.providers[type] = provider

    def getProvider(self, type):
        provider = self.providers.get(type)
        if provider is None:
            raise NotImplementedError("No provider for type: " + type)
        return provider


class NotificationEngine:
    def __init__(self, factory):
        self.factory = factory

    def notify(self, userId, type, text):
        provider = self.factory.getProvider(type)
        provider.sendMessage(userId, text)


def main():
    factory = MessageProviderFactory()
    factory.register("sms", SmsMessageProvider())
    engine = NotificationEngine(factory)
    engine.notify("user123", "sms", "Your order has been placed")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>

using namespace std;

struct Date {
    long long millis;
};

class IMessageProvider {
public:
    virtual void sendMessage(string userId, string text) = 0;
    virtual void scheduleMessage(string userId, string text, Date time) = 0;
    virtual void cancelMessage(string messageId) = 0;
    virtual ~IMessageProvider() = default;
};

class SmsMessageProvider : public IMessageProvider {
public:
    void sendMessage(string userId, string text) override {
        cout << "SMS to " << userId << ": " << text << endl;
    }

    void scheduleMessage(string userId, string text, Date time) override {
        cout << "Scheduled SMS to " << userId << ": " << text << endl;
    }

    void cancelMessage(string messageId) override {
        cout << "Cancelled message " << messageId << endl;
    }
};

class MessageProviderFactory {
private:
    unordered_map<string, IMessageProvider*> providers;

public:
    void registerProvider(string type, IMessageProvider* provider) {
        providers[type] = provider;
    }

    IMessageProvider* getProvider(string type) {
        auto it = providers.find(type);
        if (it == providers.end()) {
            throw runtime_error("No provider for type: " + type);
        }
        return it->second;
    }
};

class NotificationEngine {
private:
    MessageProviderFactory* factory;

public:
    NotificationEngine(MessageProviderFactory* factory) : factory(factory) {}

    void notify(string userId, string type, string text) {
        IMessageProvider* provider = factory->getProvider(type);
        provider->sendMessage(userId, text);
    }
};

int main() {
    MessageProviderFactory factory;
    SmsMessageProvider sms;
    factory.registerProvider("sms", &sms);
    NotificationEngine engine(&factory);
    engine.notify("user123", "sms", "Your order has been placed");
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
        MessageProviderFactory factory = new MessageProviderFactory();
        factory.Register("sms", new SmsMessageProvider());
        NotificationEngine engine = new NotificationEngine(factory);
        engine.Notify("user123", "sms", "Your order has been placed");
    }
}

interface IMessageProvider
{
    void SendMessage(string userId, string text);
    void ScheduleMessage(string userId, string text, DateTime time);
    void CancelMessage(string messageId);
}

class SmsMessageProvider : IMessageProvider
{
    public void SendMessage(string userId, string text)
    {
        Console.WriteLine("SMS to " + userId + ": " + text);
    }

    public void ScheduleMessage(string userId, string text, DateTime time)
    {
        Console.WriteLine("Scheduled SMS to " + userId + ": " + text);
    }

    public void CancelMessage(string messageId)
    {
        Console.WriteLine("Cancelled message " + messageId);
    }
}

class MessageProviderFactory
{
    private readonly Dictionary<string, IMessageProvider> providers = new Dictionary<string, IMessageProvider>();

    public void Register(string type, IMessageProvider provider)
    {
        providers[type] = provider;
    }

    public IMessageProvider GetProvider(string type)
    {
        IMessageProvider provider;
        if (!providers.TryGetValue(type, out provider))
        {
            throw new NotSupportedException("No provider for type: " + type);
        }
        return provider;
    }
}

class NotificationEngine
{
    private readonly MessageProviderFactory factory;

    public NotificationEngine(MessageProviderFactory factory)
    {
        this.factory = factory;
    }

    public void Notify(string userId, string type, string text)
    {
        IMessageProvider provider = factory.GetProvider(type);
        provider.SendMessage(userId, text);
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"time"
)

type IMessageProvider interface {
	SendMessage(userId string, text string)
	ScheduleMessage(userId string, text string, sendAt time.Time)
	CancelMessage(messageId string)
}

type SmsMessageProvider struct{}

func (p *SmsMessageProvider) SendMessage(userId string, text string) {
	fmt.Println("SMS to " + userId + ": " + text)
}

func (p *SmsMessageProvider) ScheduleMessage(userId string, text string, sendAt time.Time) {
	fmt.Println("Scheduled SMS to " + userId + ": " + text)
}

func (p *SmsMessageProvider) CancelMessage(messageId string) {
	fmt.Println("Cancelled message " + messageId)
}

type MessageProviderFactory struct {
	providers map[string]IMessageProvider
}

func NewMessageProviderFactory() *MessageProviderFactory {
	return &MessageProviderFactory{providers: make(map[string]IMessageProvider)}
}

func (f *MessageProviderFactory) Register(providerType string, provider IMessageProvider) {
	f.providers[providerType] = provider
}

func (f *MessageProviderFactory) GetProvider(providerType string) (IMessageProvider, error) {
	provider, ok := f.providers[providerType]
	if !ok {
		return nil, errors.New("No provider for type: " + providerType)
	}
	return provider, nil
}

type NotificationEngine struct {
	factory *MessageProviderFactory
}

func NewNotificationEngine(factory *MessageProviderFactory) *NotificationEngine {
	return &NotificationEngine{factory: factory}
}

func (e *NotificationEngine) Notify(userId string, providerType string, text string) error {
	provider, err := e.factory.GetProvider(providerType)
	if err != nil {
		return err
	}
	provider.SendMessage(userId, text)
	return nil
}

func main() {
	factory := NewMessageProviderFactory()
	factory.Register("sms", &SmsMessageProvider{})
	engine := NewNotificationEngine(factory)
	if err := engine.Notify("user123", "sms", "Your order has been placed"); err != nil {
		fmt.Println("Error: " + err.Error())
	}
}
```

The requirement was one thing: send a confirmation message. Instead we now have one interface, one factory, one empty adapter, and one engine. The email adapter has empty method bodies. The factory manages exactly one provider. Nothing here serves any real user.

#### With YAGNI

##### Step 1: Write one simple class that does the job

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderNotifier notifier = new OrderNotifier();
        notifier.sendConfirmation("user123", "2x Burger, 1x Fries");
    }
}

class OrderNotifier {
    public void sendConfirmation(String userId, String orderDetails) {
        String message = "Your order has been placed: " + orderDetails;
        System.out.println("Notifying " + userId + ": " + message);
    }
}
```

**python**

```python
class OrderNotifier:
    def sendConfirmation(self, userId, orderDetails):
        message = "Your order has been placed: " + orderDetails
        print("Notifying " + userId + ": " + message)


def main():
    notifier = OrderNotifier()
    notifier.sendConfirmation("user123", "2x Burger, 1x Fries")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>

using namespace std;

class OrderNotifier {
public:
    void sendConfirmation(string userId, string orderDetails) {
        string message = "Your order has been placed: " + orderDetails;
        cout << "Notifying " << userId << ": " << message << endl;
    }
};

int main() {
    OrderNotifier notifier;
    notifier.sendConfirmation("user123", "2x Burger, 1x Fries");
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
        OrderNotifier notifier = new OrderNotifier();
        notifier.SendConfirmation("user123", "2x Burger, 1x Fries");
    }
}

class OrderNotifier
{
    public void SendConfirmation(string userId, string orderDetails)
    {
        string message = "Your order has been placed: " + orderDetails;
        Console.WriteLine("Notifying " + userId + ": " + message);
    }
}
```

**go**

```go
package main

import "fmt"

type OrderNotifier struct{}

func (n *OrderNotifier) SendConfirmation(userId string, orderDetails string) {
	message := "Your order has been placed: " + orderDetails
	fmt.Println("Notifying " + userId + ": " + message)
}

func main() {
	notifier := &OrderNotifier{}
	notifier.SendConfirmation("user123", "2x Burger, 1x Fries")
}
```

##### Step 2: Use it directly

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderNotifier notifier = new OrderNotifier();
        notifier.sendConfirmation("user123", "2x Burger, 1x Fries");
    }
}

class OrderNotifier {
    public void sendConfirmation(String userId, String orderDetails) {
        String message = "Your order has been placed: " + orderDetails;
        System.out.println("Notifying " + userId + ": " + message);
    }
}
```

**python**

```python
class OrderNotifier:
    def sendConfirmation(self, userId, orderDetails):
        message = "Your order has been placed: " + orderDetails
        print("Notifying " + userId + ": " + message)


def main():
    notifier = OrderNotifier()
    notifier.sendConfirmation("user123", "2x Burger, 1x Fries")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>

using namespace std;

class OrderNotifier {
public:
    void sendConfirmation(string userId, string orderDetails) {
        string message = "Your order has been placed: " + orderDetails;
        cout << "Notifying " << userId << ": " << message << endl;
    }
};

int main() {
    OrderNotifier notifier;
    notifier.sendConfirmation("user123", "2x Burger, 1x Fries");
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
        OrderNotifier notifier = new OrderNotifier();
        notifier.SendConfirmation("user123", "2x Burger, 1x Fries");
    }
}

class OrderNotifier
{
    public void SendConfirmation(string userId, string orderDetails)
    {
        string message = "Your order has been placed: " + orderDetails;
        Console.WriteLine("Notifying " + userId + ": " + message);
    }
}
```

**go**

```go
package main

import "fmt"

type OrderNotifier struct{}

func (n *OrderNotifier) SendConfirmation(userId string, orderDetails string) {
	message := "Your order has been placed: " + orderDetails
	fmt.Println("Notifying " + userId + ": " + message)
}

func main() {
	notifier := &OrderNotifier{}
	notifier.SendConfirmation("user123", "2x Burger, 1x Fries")
}
```

That is it. Two steps. One class. Zero dead code. It meets today's requirement completely and can be extended the moment a real new requirement arrives.

## 3. Why Building Too Early Hurts

**Wastes time.** Every hour spent on speculative features is an hour not spent on what users actually need today.

**Adds confusion.** New developers see the factory and the interface and assume there is a reason for all that complexity. They are scared to remove it. Dead code becomes permanent by accident.

**Delays real value.** The simple version could have been done in an hour. The overengineered version took a day. Users waited longer for something nobody asked for.

**Creates hidden maintenance.** Even unused code needs updating when dependencies change. Dead code is not free. It is debt that quietly grows.

## 4. When It Is Okay to Plan Ahead

YAGNI has exceptions. But they all share one thing in common: the need is **real and known**, not imagined.

**Security and compliance.** If the law requires audit logs or encryption from day one, build them. That is not speculation. That is a requirement.

**Known long term constraints.** If you know from the start the system must handle millions of users, some architectural decisions must be made early. Retrofitting scale is expensive.

**Shared libraries.** If other teams depend on your code, API design needs more upfront thought. But even then, start minimal and expand based on real usage.

The rule is simple. If you **know** you need it, build it. If you are just **guessing**, wait.

---

## 5. How YAGNI Reinforces the Overengineering Lesson

YAGNI and overengineering are the same problem seen from two different angles. Overengineering is the diagnosis, the name for what a codebase looks like after too much speculative structure has been added. YAGNI is the discipline that prevents you from getting there in the first place.

#### Same Root Cause, Two Names

Every overengineered interface, factory, or plugin system started as a small decision to build for a future that had not arrived yet. That decision, made once, is a YAGNI violation. Made repeatedly across a codebase, the accumulated result is what the earlier lesson called overengineering. One is the moment, the other is the pattern that emerges when the moment repeats.

#### YAGNI Is the Daily Discipline, Overengineering Is the Failure Mode

Think of it as cause and effect. YAGNI is a question you ask yourself before writing a line of code: does a real requirement need this right now? Overengineering is what a codebase looks like when that question was skipped often enough that nobody remembers why the abstraction is there.

> **Callback to Overengineering vs Good Design**
> 
> The earlier lesson on overengineering introduced a heuristic before adding an abstraction, and the Rule of Three, which says wait for a third concrete use case before generalizing. Those same checks are YAGNI in practice. If you have not read that lesson yet, the two chapters are meant to be read together, one describes the discipline, the other describes what happens when it slips.

#### Where They Diverge

The distinction worth keeping is scope. YAGNI applies to a single decision, one method, one class, one config option, right now, should this exist. Overengineering describes the accumulated state of a system after many such decisions went the wrong way. You practice YAGNI to avoid ending up with an overengineered system.

| Concept | What It Describes | When You Notice It |
|---|---|---|
| YAGNI | A discipline applied at the moment of writing code | Before you add a feature, layer, or option |
| Overengineering | The resulting state of a codebase | Months later, when reading or extending the code |
| Relationship | Overengineering is what accumulates when YAGNI is ignored | Every time, not sometimes |

#### A Two Line Test

If you can answer both of these honestly, you are almost certainly fine. First, does a real, named requirement need this right now. Second, if I skip it today, is adding it later cheap. If the answer to the first is no and the answer to the second is yes, you are looking at a YAGNI violation waiting to happen.

## 6. Concrete Signs You Are Violating YAGNI

Some violations are obvious the day they are written. Most are not. They look reasonable in the moment and only reveal themselves as dead weight once you go looking for them. Here are the ones that show up most often in real codebases.

#### The Config Option Nobody Has Ever Changed

A settings file has a flag like **enableLegacyMode** or **maxRetryOverride**. Check the git blame. It was added two years ago, defaults to the same value in every environment, and has never once been changed by an operator or a config file. It is not configuration, it is an unused parameter dressed up as flexibility.

#### The Abstract Base Class With Exactly One Subclass

An interface or abstract class exists, and exactly one concrete class implements it, and has for the entire history of the project. There is no second implementation planned, no test double using a different implementation, nothing. The abstraction exists purely because someone thought there might one day be a second one.

#### The Generic Plugin System With No Plugins

A registration mechanism, a discovery layer, and a plugin interface were built for a product that ships with exactly one built in behavior and has never had a third party or even an internal team write a second plugin. The machinery to support extension costs real maintenance, and nothing has ever used it.

#### More Signs to Watch For

- A "strategy" interface where the factory always returns the same strategy
- A repository interface built to swap databases, when the database has never been swapped and there is no plan to
- A generic **Result<T, E>** wrapper introduced for one call site that never returns an error
- An event bus introduced so that "other parts of the system can react later," with exactly one subscriber
- A settings object with a dozen fields where two are read and the rest are copied from a template project
- A version field on an API payload that has never incremented, added in case the format changes someday

| Sign | What It Looks Like | Why It Happened |
|---|---|---|
| Untouched config flag | A toggle that has kept its default value since the day it was added | Someone wanted to look configurable rather than decide the actual behavior |
| One-subclass base class | An interface with a single implementation, for years | Fear that a second implementation might show up later |
| Empty plugin system | Registration, discovery, and a plugin interface, zero plugins | "What if third parties want to extend this" without an actual third party asking |
| Unused generalization | A generic type or wrapper used at exactly one call site | Copying a pattern from a different, genuinely generic, part of the codebase |

#### Why These Survive Code Review

None of these examples look wrong in isolation. A reviewer sees an interface and a factory and assumes good practice, not waste, because the shapes look like patterns from a textbook. The question a reviewer rarely asks out loud is the one that matters most, who else implements this, and if the honest answer is nobody, the abstraction has no job to do yet.

## 7. A Worked Example: The Report Exporter

A team is building a reporting feature for an internal dashboard. The actual requirement, confirmed by the product owner, is a single button that downloads the current table as a CSV file. Nothing else has been asked for.

#### Before: Speculative Flexibility

The developer reasons that reports will probably need other formats eventually, maybe XML for a partner integration, maybe PDF for print. So instead of writing the one thing that was asked for, they build a whole exporter framework.

**java**

```java
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        List<Row> rows = Arrays.asList(
            new Row("id", "name", "total"),
            new Row("1", "Asha", "450"),
            new Row("2", "Ravi", "120"));
        ReportExporterFactory factory = new ReportExporterFactory();
        byte[] csv = factory.get("csv").export(rows, new ExportOptions());
        System.out.print(new String(csv));
        for (String format : new String[] {"xml", "pdf"}) {
            try {
                factory.get(format).export(rows, new ExportOptions());
            } catch (UnsupportedOperationException e) {
                System.out.println("Error: " + e.getMessage());
            }
        }
    }
}

interface IReportExporter {
    byte[] export(List<Row> rows, ExportOptions options);
}

class ExportOptions {
    String delimiter = ",";
    String encoding = "UTF-8";
    boolean compress = false;
    boolean prettyPrint = false;
    String dateFormat = "yyyy-MM-dd";
}

class CsvReportExporter implements IReportExporter {
    public byte[] export(List<Row> rows, ExportOptions options) {
        StringBuilder sb = new StringBuilder();
        for (Row row : rows) {
            sb.append(row.toCsv(options.delimiter)).append("\n");
        }
        return sb.toString().getBytes();
    }
}

class XmlReportExporter implements IReportExporter {
    public byte[] export(List<Row> rows, ExportOptions options) {
        // Not implemented, no one has ever asked for XML export
        throw new UnsupportedOperationException("XML export not implemented");
    }
}

class PdfReportExporter implements IReportExporter {
    public byte[] export(List<Row> rows, ExportOptions options) {
        // Not implemented, no one has ever asked for PDF export
        throw new UnsupportedOperationException("PDF export not implemented");
    }
}

class ReportExporterFactory {
    private final Map<String, IReportExporter> exporters = new HashMap<>();

    public ReportExporterFactory() {
        exporters.put("csv", new CsvReportExporter());
        exporters.put("xml", new XmlReportExporter());
        exporters.put("pdf", new PdfReportExporter());
    }

    public IReportExporter get(String format) {
        IReportExporter exporter = exporters.get(format);
        if (exporter == null) {
            throw new IllegalArgumentException("Unknown format: " + format);
        }
        return exporter;
    }
}

class Row {
    private final List<String> values;

    Row(String... values) {
        this.values = Arrays.asList(values);
    }

    public String toCsv(String delimiter) {
        return String.join(delimiter, values);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Row:
    def __init__(self, *values):
        self.values = list(values)

    def toCsv(self, delimiter):
        return delimiter.join(self.values)


class IReportExporter(ABC):
    @abstractmethod
    def export(self, rows, options):
        pass


class ExportOptions:
    def __init__(self):
        self.delimiter = ","
        self.encoding = "UTF-8"
        self.compress = False
        self.prettyPrint = False
        self.dateFormat = "yyyy-MM-dd"


class CsvReportExporter(IReportExporter):
    def export(self, rows, options):
        sb = ""
        for row in rows:
            sb += row.toCsv(options.delimiter) + "\n"
        return sb.encode()


class XmlReportExporter(IReportExporter):
    def export(self, rows, options):
        # Not implemented, no one has ever asked for XML export
        raise NotImplementedError("XML export not implemented")


class PdfReportExporter(IReportExporter):
    def export(self, rows, options):
        # Not implemented, no one has ever asked for PDF export
        raise NotImplementedError("PDF export not implemented")


class ReportExporterFactory:
    def __init__(self):
        self.exporters = {}
        self.exporters["csv"] = CsvReportExporter()
        self.exporters["xml"] = XmlReportExporter()
        self.exporters["pdf"] = PdfReportExporter()

    def get(self, format):
        exporter = self.exporters.get(format)
        if exporter is None:
            raise ValueError("Unknown format: " + format)
        return exporter


def main():
    rows = [
        Row("id", "name", "total"),
        Row("1", "Asha", "450"),
        Row("2", "Ravi", "120"),
    ]
    factory = ReportExporterFactory()
    csv = factory.get("csv").export(rows, ExportOptions())
    print(csv.decode(), end="")
    for format in ["xml", "pdf"]:
        try:
            factory.get(format).export(rows, ExportOptions())
        except NotImplementedError as e:
            print("Error: " + str(e))


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>

using namespace std;

class Row {
private:
    vector<string> values;

public:
    Row(vector<string> values) : values(values) {}

    string toCsv(string delimiter) {
        string out;
        for (size_t i = 0; i < values.size(); i++) {
            if (i > 0) {
                out += delimiter;
            }
            out += values[i];
        }
        return out;
    }
};

class ExportOptions {
public:
    string delimiter = ",";
    string encoding = "UTF-8";
    bool compress = false;
    bool prettyPrint = false;
    string dateFormat = "yyyy-MM-dd";
};

class IReportExporter {
public:
    virtual vector<unsigned char> exportData(vector<Row> rows, ExportOptions options) = 0;
    virtual ~IReportExporter() = default;
};

class CsvReportExporter : public IReportExporter {
public:
    vector<unsigned char> exportData(vector<Row> rows, ExportOptions options) override {
        string sb;
        for (Row row : rows) {
            sb += row.toCsv(options.delimiter) + "\n";
        }
        return vector<unsigned char>(sb.begin(), sb.end());
    }
};

class XmlReportExporter : public IReportExporter {
public:
    vector<unsigned char> exportData(vector<Row> rows, ExportOptions options) override {
        // Not implemented, no one has ever asked for XML export
        throw runtime_error("XML export not implemented");
    }
};

class PdfReportExporter : public IReportExporter {
public:
    vector<unsigned char> exportData(vector<Row> rows, ExportOptions options) override {
        // Not implemented, no one has ever asked for PDF export
        throw runtime_error("PDF export not implemented");
    }
};

class ReportExporterFactory {
private:
    unordered_map<string, IReportExporter*> exporters;

public:
    ReportExporterFactory() {
        exporters["csv"] = new CsvReportExporter();
        exporters["xml"] = new XmlReportExporter();
        exporters["pdf"] = new PdfReportExporter();
    }

    IReportExporter* get(string format) {
        auto it = exporters.find(format);
        if (it == exporters.end()) {
            throw invalid_argument("Unknown format: " + format);
        }
        return it->second;
    }
};

int main() {
    vector<Row> rows = {
        Row({"id", "name", "total"}),
        Row({"1", "Asha", "450"}),
        Row({"2", "Ravi", "120"})
    };
    ReportExporterFactory factory;
    vector<unsigned char> csv = factory.get("csv")->exportData(rows, ExportOptions());
    cout << string(csv.begin(), csv.end());
    vector<string> formats = {"xml", "pdf"};
    for (string format : formats) {
        try {
            factory.get(format)->exportData(rows, ExportOptions());
        } catch (const runtime_error& e) {
            cout << "Error: " << e.what() << endl;
        }
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Text;

public class Program
{
    public static void Main(string[] args)
    {
        List<Row> rows = new List<Row>
        {
            new Row("id", "name", "total"),
            new Row("1", "Asha", "450"),
            new Row("2", "Ravi", "120")
        };
        ReportExporterFactory factory = new ReportExporterFactory();
        byte[] csv = factory.Get("csv").Export(rows, new ExportOptions());
        Console.Write(System.Text.Encoding.UTF8.GetString(csv));
        foreach (string format in new string[] { "xml", "pdf" })
        {
            try
            {
                factory.Get(format).Export(rows, new ExportOptions());
            }
            catch (NotImplementedException e)
            {
                Console.WriteLine("Error: " + e.Message);
            }
        }
    }
}

class Row
{
    private readonly List<string> values;

    public Row(params string[] values)
    {
        this.values = new List<string>(values);
    }

    public string ToCsv(string delimiter)
    {
        return string.Join(delimiter, values);
    }
}

interface IReportExporter
{
    byte[] Export(List<Row> rows, ExportOptions options);
}

class ExportOptions
{
    public string Delimiter = ",";
    public string Encoding = "UTF-8";
    public bool Compress = false;
    public bool PrettyPrint = false;
    public string DateFormat = "yyyy-MM-dd";
}

class CsvReportExporter : IReportExporter
{
    public byte[] Export(List<Row> rows, ExportOptions options)
    {
        StringBuilder sb = new StringBuilder();
        foreach (Row row in rows)
        {
            sb.Append(row.ToCsv(options.Delimiter)).Append("\n");
        }
        return System.Text.Encoding.UTF8.GetBytes(sb.ToString());
    }
}

class XmlReportExporter : IReportExporter
{
    public byte[] Export(List<Row> rows, ExportOptions options)
    {
        // Not implemented, no one has ever asked for XML export
        throw new NotImplementedException("XML export not implemented");
    }
}

class PdfReportExporter : IReportExporter
{
    public byte[] Export(List<Row> rows, ExportOptions options)
    {
        // Not implemented, no one has ever asked for PDF export
        throw new NotImplementedException("PDF export not implemented");
    }
}

class ReportExporterFactory
{
    private readonly Dictionary<string, IReportExporter> exporters = new Dictionary<string, IReportExporter>();

    public ReportExporterFactory()
    {
        exporters["csv"] = new CsvReportExporter();
        exporters["xml"] = new XmlReportExporter();
        exporters["pdf"] = new PdfReportExporter();
    }

    public IReportExporter Get(string format)
    {
        IReportExporter exporter;
        if (!exporters.TryGetValue(format, out exporter))
        {
            throw new ArgumentException("Unknown format: " + format);
        }
        return exporter;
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

type Row struct {
	values []string
}

func NewRow(values ...string) Row {
	return Row{values: values}
}

func (r Row) ToCsv(delimiter string) string {
	return strings.Join(r.values, delimiter)
}

type IReportExporter interface {
	Export(rows []Row, options ExportOptions) ([]byte, error)
}

type ExportOptions struct {
	Delimiter   string
	Encoding    string
	Compress    bool
	PrettyPrint bool
	DateFormat  string
}

func NewExportOptions() ExportOptions {
	return ExportOptions{
		Delimiter:   ",",
		Encoding:    "UTF-8",
		Compress:    false,
		PrettyPrint: false,
		DateFormat:  "yyyy-MM-dd",
	}
}

type CsvReportExporter struct{}

func (c *CsvReportExporter) Export(rows []Row, options ExportOptions) ([]byte, error) {
	var sb strings.Builder
	for _, row := range rows {
		sb.WriteString(row.ToCsv(options.Delimiter))
		sb.WriteString("\n")
	}
	return []byte(sb.String()), nil
}

type XmlReportExporter struct{}

func (x *XmlReportExporter) Export(rows []Row, options ExportOptions) ([]byte, error) {
	// Not implemented, no one has ever asked for XML export
	return nil, errors.New("XML export not implemented")
}

type PdfReportExporter struct{}

func (p *PdfReportExporter) Export(rows []Row, options ExportOptions) ([]byte, error) {
	// Not implemented, no one has ever asked for PDF export
	return nil, errors.New("PDF export not implemented")
}

type ReportExporterFactory struct {
	exporters map[string]IReportExporter
}

func NewReportExporterFactory() *ReportExporterFactory {
	f := &ReportExporterFactory{exporters: make(map[string]IReportExporter)}
	f.exporters["csv"] = &CsvReportExporter{}
	f.exporters["xml"] = &XmlReportExporter{}
	f.exporters["pdf"] = &PdfReportExporter{}
	return f
}

func (f *ReportExporterFactory) Get(format string) (IReportExporter, error) {
	exporter, ok := f.exporters[format]
	if !ok {
		return nil, errors.New("Unknown format: " + format)
	}
	return exporter, nil
}

func main() {
	rows := []Row{
		NewRow("id", "name", "total"),
		NewRow("1", "Asha", "450"),
		NewRow("2", "Ravi", "120"),
	}
	factory := NewReportExporterFactory()
	csvExporter, _ := factory.Get("csv")
	csv, _ := csvExporter.Export(rows, NewExportOptions())
	fmt.Print(string(csv))
	for _, format := range []string{"xml", "pdf"} {
		exporter, _ := factory.Get(format)
		if _, err := exporter.Export(rows, NewExportOptions()); err != nil {
			fmt.Println("Error: " + err.Error())
		}
	}
}
```

- Two of the three exporters throw exceptions because they were never implemented, they exist only to satisfy the interface
- The **ExportOptions** class has five fields, and only **delimiter** is ever read
- The factory has a single caller in the entire codebase, and it always passes "csv"
- A new engineer reading this code assumes XML and PDF export are supported features and wastes time trying to use them

#### After: Only What Today Needs

The fix is not a redesign, it is a deletion. Strip the interface, the factory, the unimplemented exporters, and the unused options, and keep the one thing that is actually called.

**java**

```java
import java.util.Arrays;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Row> rows = Arrays.asList(
            new Row("id", "name", "total"),
            new Row("1", "Asha", "450"),
            new Row("2", "Ravi", "120"));
        ReportExporter exporter = new ReportExporter();
        System.out.print(new String(exporter.toCsv(rows)));
    }
}

class ReportExporter {
    public byte[] toCsv(List<Row> rows) {
        StringBuilder sb = new StringBuilder();
        for (Row row : rows) {
            sb.append(row.toCsv(",")).append("\n");
        }
        return sb.toString().getBytes();
    }
}

class Row {
    private final List<String> values;

    Row(String... values) {
        this.values = Arrays.asList(values);
    }

    public String toCsv(String delimiter) {
        return String.join(delimiter, values);
    }
}
```

**python**

```python
class Row:
    def __init__(self, *values):
        self.values = list(values)

    def toCsv(self, delimiter):
        return delimiter.join(self.values)


class ReportExporter:
    def toCsv(self, rows):
        sb = ""
        for row in rows:
            sb += row.toCsv(",") + "\n"
        return sb.encode()


def main():
    rows = [
        Row("id", "name", "total"),
        Row("1", "Asha", "450"),
        Row("2", "Ravi", "120"),
    ]
    exporter = ReportExporter()
    print(exporter.toCsv(rows).decode(), end="")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>

using namespace std;

class Row {
private:
    vector<string> values;

public:
    Row(vector<string> values) : values(values) {}

    string toCsv(string delimiter) {
        string out;
        for (size_t i = 0; i < values.size(); i++) {
            if (i > 0) {
                out += delimiter;
            }
            out += values[i];
        }
        return out;
    }
};

class ReportExporter {
public:
    vector<unsigned char> toCsv(vector<Row> rows) {
        string sb;
        for (Row row : rows) {
            sb += row.toCsv(",") + "\n";
        }
        return vector<unsigned char>(sb.begin(), sb.end());
    }
};

int main() {
    vector<Row> rows = {
        Row({"id", "name", "total"}),
        Row({"1", "Asha", "450"}),
        Row({"2", "Ravi", "120"})
    };
    ReportExporter exporter;
    vector<unsigned char> csv = exporter.toCsv(rows);
    cout << string(csv.begin(), csv.end());
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Text;

public class Program
{
    public static void Main(string[] args)
    {
        List<Row> rows = new List<Row>
        {
            new Row("id", "name", "total"),
            new Row("1", "Asha", "450"),
            new Row("2", "Ravi", "120")
        };
        ReportExporter exporter = new ReportExporter();
        Console.Write(Encoding.UTF8.GetString(exporter.ToCsv(rows)));
    }
}

class Row
{
    private readonly List<string> values;

    public Row(params string[] values)
    {
        this.values = new List<string>(values);
    }

    public string ToCsv(string delimiter)
    {
        return string.Join(delimiter, values);
    }
}

class ReportExporter
{
    public byte[] ToCsv(List<Row> rows)
    {
        StringBuilder sb = new StringBuilder();
        foreach (Row row in rows)
        {
            sb.Append(row.ToCsv(",")).Append("\n");
        }
        return Encoding.UTF8.GetBytes(sb.ToString());
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type Row struct {
	values []string
}

func NewRow(values ...string) Row {
	return Row{values: values}
}

func (r Row) ToCsv(delimiter string) string {
	return strings.Join(r.values, delimiter)
}

type ReportExporter struct{}

func (r *ReportExporter) ToCsv(rows []Row) []byte {
	var sb strings.Builder
	for _, row := range rows {
		sb.WriteString(row.ToCsv(","))
		sb.WriteString("\n")
	}
	return []byte(sb.String())
}

func main() {
	rows := []Row{
		NewRow("id", "name", "total"),
		NewRow("1", "Asha", "450"),
		NewRow("2", "Ravi", "120"),
	}
	exporter := &ReportExporter{}
	fmt.Print(string(exporter.ToCsv(rows)))
}
```

One class, one method, no interface, no factory, no dead code paths. If XML export is ever actually requested, adding it later means adding one new class next to this one, not rewriting anything, because the existing code was never coupled to an abstraction it did not need.

> 🧪 **What Changed**
> 
> Five classes and one interface became one class. Two unimplemented methods that threw exceptions are gone. The config object with five fields nobody set became a single hardcoded delimiter, since that was the only value ever used. Nothing the product owner asked for was removed, only the parts nobody asked for.

#### How to Tell a Refactor Like This Is Safe

- Search the codebase for every call site of the interface, if there is exactly one, the interface is not doing any polymorphism work
- Check whether any test exercises the unimplemented branches, if the tests only ever pass "csv", the other branches are untested dead code
- Confirm with whoever requested the feature that no other format is on a roadmap, not "might be," but confirmed
- Delete first, keep the deleted code in version control, it is one revert away if it turns out to be needed

## 8. When a Little Anticipatory Design Is Actually Worth It

YAGNI does not mean never think ahead. It means do not build for a future you are only guessing at. There is a real difference between a vague someday and a near term requirement you already know is coming.

#### A Well Understood, Near Term Requirement

If the product roadmap, already approved, has PDF export scheduled for next sprint, and the ticket exists, that is not speculation, that is a known requirement with a delivery date. Shaping the current class so that adding the PDF path is a small, contained change is reasonable design, not a YAGNI violation. The difference between this and the plugin system built for a product with no plugins is that here the second use case is confirmed, not imagined.

#### Telling "Likely Next Sprint" Apart From "Maybe Someday"

A useful test is to ask who is asking for it. If a customer, a compliance requirement, or an approved roadmap item names the second use case with a rough timeframe, it is real. If the answer is "I think we might need this" with no one asking and no date attached, it is a guess, and YAGNI says wait.

- Real: a signed contract requires SSO login support shipping in Q3
- Real: the security team mandates audit logging before the compliance audit next month
- Guess: "some customer might eventually want a different database"
- Guess: "what if we go multi region someday"

#### A Small Example of Genuine Anticipatory Design

Say the PDF exporter from the report example above is genuinely on the roadmap, ticketed, with a delivery date next sprint. The reasonable move is not to build the PDF exporter early, it is to shape the one method that exists so a second implementation can be added without touching call sites.

**java**

```java
import java.util.Arrays;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Row> rows = Arrays.asList(
            new Row("id", "name", "total"),
            new Row("1", "Asha", "450"),
            new Row("2", "Ravi", "120"));
        ReportExporter exporter = new CsvReportExporter();
        System.out.print(new String(exporter.export(rows)));
    }
}

interface ReportExporter {
    byte[] export(List<Row> rows);
}

class CsvReportExporter implements ReportExporter {
    public byte[] export(List<Row> rows) {
        StringBuilder sb = new StringBuilder();
        for (Row row : rows) {
            sb.append(row.toCsv(",")).append("\n");
        }
        return sb.toString().getBytes();
    }
}

class Row {
    private final List<String> values;

    Row(String... values) {
        this.values = Arrays.asList(values);
    }

    public String toCsv(String delimiter) {
        return String.join(delimiter, values);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Row:
    def __init__(self, *values):
        self.values = list(values)

    def toCsv(self, delimiter):
        return delimiter.join(self.values)


class ReportExporter(ABC):
    @abstractmethod
    def export(self, rows):
        pass

class CsvReportExporter(ReportExporter):
    def export(self, rows):
        sb = ""
        for row in rows:
            sb += row.toCsv(",") + "\n"
        return sb.encode()


def main():
    rows = [
        Row("id", "name", "total"),
        Row("1", "Asha", "450"),
        Row("2", "Ravi", "120"),
    ]
    exporter = CsvReportExporter()
    print(exporter.export(rows).decode(), end="")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include <unordered_map>
#include <vector>

using namespace std;

class Row {
private:
    vector<string> values;

public:
    Row(vector<string> values) : values(values) {}

    string toCsv(string delimiter) {
        string out;
        for (size_t i = 0; i < values.size(); i++) {
            if (i > 0) {
                out += delimiter;
            }
            out += values[i];
        }
        return out;
    }
};

class ReportExporter {
public:
    virtual vector<unsigned char> exportData(vector<Row> rows) = 0;
    virtual ~ReportExporter() = default;
};

class CsvReportExporter : public ReportExporter {
public:
    vector<unsigned char> exportData(vector<Row> rows) override {
        string sb;
        for (Row row : rows) {
            sb += row.toCsv(",") + "\n";
        }
        return vector<unsigned char>(sb.begin(), sb.end());
    }
};

int main() {
    vector<Row> rows = {
        Row({"id", "name", "total"}),
        Row({"1", "Asha", "450"}),
        Row({"2", "Ravi", "120"})
    };
    CsvReportExporter csvExporter;
    ReportExporter* exporter = &csvExporter;
    vector<unsigned char> csv = exporter->exportData(rows);
    cout << string(csv.begin(), csv.end());
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Text;

public class Program
{
    public static void Main(string[] args)
    {
        List<Row> rows = new List<Row>
        {
            new Row("id", "name", "total"),
            new Row("1", "Asha", "450"),
            new Row("2", "Ravi", "120")
        };
        ReportExporter exporter = new CsvReportExporter();
        Console.Write(Encoding.UTF8.GetString(exporter.Export(rows)));
    }
}

class Row
{
    private readonly List<string> values;

    public Row(params string[] values)
    {
        this.values = new List<string>(values);
    }

    public string ToCsv(string delimiter)
    {
        return string.Join(delimiter, values);
    }
}

interface ReportExporter
{
    byte[] Export(List<Row> rows);
}

class CsvReportExporter : ReportExporter
{
    public byte[] Export(List<Row> rows)
    {
        StringBuilder sb = new StringBuilder();
        foreach (Row row in rows)
        {
            sb.Append(row.ToCsv(",")).Append("\n");
        }
        return Encoding.UTF8.GetBytes(sb.ToString());
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type Row struct {
	values []string
}

func NewRow(values ...string) Row {
	return Row{values: values}
}

func (r Row) ToCsv(delimiter string) string {
	return strings.Join(r.values, delimiter)
}

type ReportExporter interface {
	Export(rows []Row) []byte
}

type CsvReportExporter struct{}

func (c *CsvReportExporter) Export(rows []Row) []byte {
	var sb strings.Builder
	for _, row := range rows {
		sb.WriteString(row.ToCsv(","))
		sb.WriteString("\n")
	}
	return []byte(sb.String())
}

func main() {
	rows := []Row{
		NewRow("id", "name", "total"),
		NewRow("1", "Asha", "450"),
		NewRow("2", "Ravi", "120"),
	}
	var exporter ReportExporter = &CsvReportExporter{}
	fmt.Print(string(exporter.Export(rows)))
}
```

This is a one line difference from the fully simplified version, a single method interface instead of a bare class. It costs almost nothing today, and it is justified because the second implementation has a name and a date, not a maybe. Notice this is still far short of the original violation, there is still no factory, no unused options object, and no empty exporters waiting for a purpose.

> The cost of being wrong about a near term, confirmed requirement is small. The cost of being wrong about a someday requirement is the entire abstraction you built for it.

**✅ Pros**

- A confirmed, dated requirement lets you shape an interface boundary cheaply, before code depends on the wrong shape
- Known compliance or security requirements must exist from day one, retrofitting them later is far more expensive
- Designing a public API used by other teams warrants more upfront care, since changing it later breaks other people's code

**❌ Cons**

- Speculative flexibility for an unconfirmed future adds real code that must be read, tested, and maintained today
- Abstractions built for a guess are frequently the wrong shape once the real requirement finally arrives, so they get replaced anyway
- Every unused generalization increases the surface area a new engineer has to understand before touching the code

## 9. A Self-Check Before You Add Flexibility

Before introducing an interface, a config option, a factory, or a plugin point, run through a short checklist. It takes thirty seconds and saves the maintenance cost of guessing wrong.

1. Has a second concrete use case actually been requested, with a name attached, not imagined by me
2. If I do not build this now, how much work is it to add later, an hour, a day, or a rewrite
3. Am I building this because a real requirement demands it, or because it feels incomplete without it
4. Would I be embarrassed to explain to a teammate why this abstraction exists, given there is only one implementation
5. Is there a date or a name attached to the "future need," or is it just "someday"

| Question Answer | What It Means | What To Do |
|---|---|---|
| No second use case exists | This is speculation, the classic YAGNI trap | Write the simple version, add flexibility when the second case arrives |
| Adding it later costs an hour | Cheap reversibility, no need to build ahead | Skip it now |
| A dated, named requirement exists | Not speculation, a known near term need | Shape the boundary now, keep it minimal |

#### The Fast Version, One Question

If there is no time for the full checklist, one question captures most of it: has someone with a name and a deadline asked for this. If yes, a small amount of anticipatory design is reasonable. If the honest answer is nobody, you already have your answer, write the simple version.

---

## 10. Bringing YAGNI Back to Overengineering

Every overengineered codebase is the sum of individual moments where someone chose to build ahead of a real need. YAGNI is what stops that sum from accumulating. It does not ask you to write worse code, it asks you to write exactly as much code as today's requirement needs, no more.

> **Two Lessons, One Discipline**
> 
> Read together, this lesson and Overengineering vs Good Design describe the same failure from both ends. YAGNI is the check you run before you write the code. Overengineering is the name for what the codebase looks like when that check was skipped often enough. Practicing one is how you avoid the other.

The next time you catch yourself adding an interface, a config flag, or a plugin point for something that "might" be needed, stop and ask the same question this whole chapter has been circling: has anyone actually asked for this yet? If the answer is no, you already know what to do.
