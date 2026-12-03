# Mediator

*Master Low Level Design › Behavioral Design Patterns*

Source: https://algorithmxlr8.io/lld/mediator

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245818157-983451e6.png

Have you ever been in a group chat**?

Ten people talking directly to each other everyone messaging everyone. When someone changes their name, eight people need to update their contact. When someone leaves, everyone needs to know. The more people, the more chaos.

> Now imagine a **group admin**. Nobody talks to each other directly. Everyone sends their message to the admin, and the admin decides who gets notified and what happens next.

This is exactly what the **Mediator Pattern** does.

Without the pattern:

**javascript**

```javascript
// Components know about each other directly
textField.setLoginButton(button);
button.setDependencies(usernameField, passwordField, label);
```

**python**

```python
class TextField:
    def __init__(self):
        self.login_button = None

    def set_login_button(self, button):
        self.login_button = button


class Button:
    def set_dependencies(self, username_field, password_field, label):
        print("Button wired directly to username field, password field, and label")


class Label:
    pass


if __name__ == "__main__":
    text_field = TextField()
    username_field = TextField()
    password_field = TextField()
    label = Label()
    button = Button()

    # Components know about each other directly
    text_field.set_login_button(button)
    button.set_dependencies(username_field, password_field, label)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        TextField textField = new TextField();
        TextField usernameField = new TextField();
        TextField passwordField = new TextField();
        Label label = new Label();
        Button button = new Button();

        // Components know about each other directly
        textField.setLoginButton(button);
        button.setDependencies(usernameField, passwordField, label);
    }
}

class TextField {
    private Button loginButton;

    public void setLoginButton(Button button) {
        this.loginButton = button;
    }
}

class Button {
    public void setDependencies(TextField usernameField, TextField passwordField, Label label) {
        System.out.println("Button wired directly to username field, password field, and label");
    }
}

class Label {}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Button;

class TextField {
    Button* loginButton = nullptr;
public:
    void setLoginButton(Button* button) { loginButton = button; }
};

class Label {};

class Button {
public:
    void setDependencies(TextField& usernameField, TextField& passwordField, Label& label) {
        cout << "Button wired directly to username field, password field, and label" << endl;
    }
};

int main() {
    TextField textField;
    TextField usernameField;
    TextField passwordField;
    Label label;
    Button button;

    // Components know about each other directly
    textField.setLoginButton(&button);
    button.setDependencies(usernameField, passwordField, label);
    return 0;
}
```

**csharp**

```csharp
using System;

class TextField
{
    private Button loginButton;

    public void SetLoginButton(Button button)
    {
        this.loginButton = button;
    }
}

class Button
{
    public void SetDependencies(TextField usernameField, TextField passwordField, Label label)
    {
        Console.WriteLine("Button wired directly to username field, password field, and label");
    }
}

class Label {}

class Program
{
    static void Main(string[] args)
    {
        TextField textField = new TextField();
        TextField usernameField = new TextField();
        TextField passwordField = new TextField();
        Label label = new Label();
        Button button = new Button();

        textField.SetLoginButton(button);
        button.SetDependencies(usernameField, passwordField, label);
    }
}
```

**go**

```go
package main

import "fmt"

type TextField struct {
	loginButton *Button
}

func (t *TextField) SetLoginButton(button *Button) {
	t.loginButton = button
}

type Button struct{}

func (b *Button) SetDependencies(usernameField *TextField, passwordField *TextField, label *Label) {
	fmt.Println("Button wired directly to username field, password field, and label")
}

type Label struct{}

func main() {
	textField := &TextField{}
	usernameField := &TextField{}
	passwordField := &TextField{}
	label := &Label{}
	button := &Button{}

	textField.SetLoginButton(button)
	button.SetDependencies(usernameField, passwordField, label)
}
```

Every component is tangled with every other. Add one new component and you update everyone.

With Mediator:

**javascript**

```javascript
// Everyone only talks to the mediator
mediator.notify(this, "changed");
```

**python**

```python
class Mediator:
    def notify(self, sender, event):
        pass


class SimpleMediator(Mediator):
    def notify(self, sender, event):
        print(f"{type(sender).__name__} triggered event: {event}")


class Component:
    def __init__(self, mediator):
        self.mediator = mediator

    def change(self):
        # Everyone only talks to the mediator
        self.mediator.notify(self, "changed")


if __name__ == "__main__":
    mediator = SimpleMediator()
    component = Component(mediator)
    component.change()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Mediator mediator = new SimpleMediator();
        Component component = new Component(mediator);
        component.change();
    }
}

interface Mediator {
    void notify(Object sender, String event);
}

class SimpleMediator implements Mediator {
    @Override
    public void notify(Object sender, String event) {
        System.out.println(sender.getClass().getSimpleName() + " triggered event: " + event);
    }
}

class Component {
    private Mediator mediator;

    public Component(Mediator mediator) {
        this.mediator = mediator;
    }

    public void change() {
        // Everyone only talks to the mediator
        mediator.notify(this, "changed");
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Component;

class Mediator {
public:
    virtual void notify(Component& sender, const string& event) = 0;
    virtual ~Mediator() = default;
};

class Component {
    Mediator& mediator;
public:
    Component(Mediator& mediator) : mediator(mediator) {}

    void change() {
        // Everyone only talks to the mediator
        mediator.notify(*this, "changed");
    }
};

class SimpleMediator : public Mediator {
public:
    void notify(Component& sender, const string& event) override {
        cout << "Component triggered event: " << event << endl;
    }
};

int main() {
    SimpleMediator mediator;
    Component component(mediator);
    component.change();
    return 0;
}
```

**csharp**

```csharp
using System;

interface Mediator
{
    void Notify(object sender, string ev);
}

class SimpleMediator : Mediator
{
    public void Notify(object sender, string ev)
    {
        Console.WriteLine(sender.GetType().Name + " triggered event: " + ev);
    }
}

class Component
{
    private Mediator mediator;

    public Component(Mediator mediator)
    {
        this.mediator = mediator;
    }

    public void Change()
    {
        mediator.Notify(this, "changed");
    }
}

class Program
{
    static void Main(string[] args)
    {
        Mediator mediator = new SimpleMediator();
        Component component = new Component(mediator);
        component.Change();
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"reflect"
)

type Mediator interface {
	Notify(sender interface{}, event string)
}

type SimpleMediator struct{}

func (m *SimpleMediator) Notify(sender interface{}, event string) {
	fmt.Println(reflect.TypeOf(sender).Elem().Name() + " triggered event: " + event)
}

type Component struct {
	mediator Mediator
}

func NewComponent(mediator Mediator) *Component {
	return &Component{mediator: mediator}
}

func (c *Component) Change() {
	c.mediator.Notify(c, "changed")
}

func main() {
	var mediator Mediator = &SimpleMediator{}
	component := NewComponent(mediator)
	component.Change()
}
```

Components know only the mediator. The mediator knows the rules. Add a new component only the mediator needs updating.

It is useful when:

- Multiple components need to react to each other's changes.
- You want to centralize coordination logic in one place.
- You want components to be reusable without being hardwired to specific peers.

Let's walk through a real example and see how it works.

---

## 1. The Problem: Tightly Coupled Chat Room

Imagine you are building a chat room system. The room has several participants **Alice**, **Bob**, and **Charlie**. Each participant can send messages to others.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245818271-3330b504.png

In the naive approach each participant holds direct references to every other participant they want to talk to.

---

##### Naive Approach

**javascript**

```javascript
class ChatUser {
    private String name;
    private List<ChatUser> contacts = new ArrayList<>();

    public ChatUser(String name) {
        this.name = name;
    }

    public void addContact(ChatUser user) {
        contacts.add(user);
    }

    public void sendMessage(String message) {
        System.out.println(name + " sends: " + message);
        for (ChatUser contact : contacts) {
            contact.receiveMessage(name, message);
        }
    }

    public void receiveMessage(String from, String message) {
        System.out.println(name + " received from " + from + ": " + message);
    }
}

public class Main {
    public static void main(String[] args) {
        ChatUser alice   = new ChatUser("Alice");
        ChatUser bob     = new ChatUser("Bob");
        ChatUser charlie = new ChatUser("Charlie");

        // Everyone wired to everyone
        alice.addContact(bob);
        alice.addContact(charlie);
        bob.addContact(alice);
        bob.addContact(charlie);
        charlie.addContact(alice);
        charlie.addContact(bob);

        alice.sendMessage("Hey everyone!");
        bob.sendMessage("Hi Alice!");
    }
}
```

**python**

```python
class ChatUser:
    def __init__(self, name):
        self.name = name
        self.contacts = []

    def add_contact(self, user):
        self.contacts.append(user)

    def send_message(self, message):
        print(f"{self.name} sends: {message}")
        for contact in self.contacts:
            contact.receive_message(self.name, message)

    def receive_message(self, from_, message):
        print(f"{self.name} received from {from_}: {message}")


if __name__ == "__main__":
    alice = ChatUser("Alice")
    bob = ChatUser("Bob")
    charlie = ChatUser("Charlie")

    # Everyone wired to everyone
    alice.add_contact(bob)
    alice.add_contact(charlie)
    bob.add_contact(alice)
    bob.add_contact(charlie)
    charlie.add_contact(alice)
    charlie.add_contact(bob)

    alice.send_message("Hey everyone!")
    bob.send_message("Hi Alice!")
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        ChatUser alice   = new ChatUser("Alice");
        ChatUser bob     = new ChatUser("Bob");
        ChatUser charlie = new ChatUser("Charlie");

        // Everyone wired to everyone
        alice.addContact(bob);
        alice.addContact(charlie);
        bob.addContact(alice);
        bob.addContact(charlie);
        charlie.addContact(alice);
        charlie.addContact(bob);

        alice.sendMessage("Hey everyone!");
        bob.sendMessage("Hi Alice!");
    }
}

class ChatUser {
    private String name;
    private List<ChatUser> contacts = new ArrayList<>();

    public ChatUser(String name) {
        this.name = name;
    }

    public void addContact(ChatUser user) {
        contacts.add(user);
    }

    public void sendMessage(String message) {
        System.out.println(name + " sends: " + message);
        for (ChatUser contact : contacts) {
            contact.receiveMessage(name, message);
        }
    }

    public void receiveMessage(String from, String message) {
        System.out.println(name + " received from " + from + ": " + message);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class ChatUser {
    string name;
    vector<ChatUser*> contacts;
public:
    ChatUser(string name) : name(name) {}

    void addContact(ChatUser* user) { contacts.push_back(user); }

    void sendMessage(const string& message) {
        cout << name << " sends: " << message << endl;
        for (auto contact : contacts) {
            contact->receiveMessage(name, message);
        }
    }

    void receiveMessage(const string& from, const string& message) {
        cout << name << " received from " << from << ": " << message << endl;
    }
};

int main() {
    ChatUser alice("Alice");
    ChatUser bob("Bob");
    ChatUser charlie("Charlie");

    // Everyone wired to everyone
    alice.addContact(&bob);
    alice.addContact(&charlie);
    bob.addContact(&alice);
    bob.addContact(&charlie);
    charlie.addContact(&alice);
    charlie.addContact(&bob);

    alice.sendMessage("Hey everyone!");
    bob.sendMessage("Hi Alice!");
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class ChatUser
{
    private string name;
    private List<ChatUser> contacts = new List<ChatUser>();

    public ChatUser(string name)
    {
        this.name = name;
    }

    public void AddContact(ChatUser user)
    {
        contacts.Add(user);
    }

    public void SendMessage(string message)
    {
        Console.WriteLine(name + " sends: " + message);
        foreach (ChatUser contact in contacts)
        {
            contact.ReceiveMessage(name, message);
        }
    }

    public void ReceiveMessage(string from, string message)
    {
        Console.WriteLine(name + " received from " + from + ": " + message);
    }
}

class Program
{
    static void Main(string[] args)
    {
        ChatUser alice = new ChatUser("Alice");
        ChatUser bob = new ChatUser("Bob");
        ChatUser charlie = new ChatUser("Charlie");

        alice.AddContact(bob);
        alice.AddContact(charlie);
        bob.AddContact(alice);
        bob.AddContact(charlie);
        charlie.AddContact(alice);
        charlie.AddContact(bob);

        alice.SendMessage("Hey everyone!");
        bob.SendMessage("Hi Alice!");
    }
}
```

**go**

```go
package main

import "fmt"

type ChatUser struct {
	name     string
	contacts []*ChatUser
}

func NewChatUser(name string) *ChatUser {
	return &ChatUser{name: name}
}

func (u *ChatUser) AddContact(user *ChatUser) {
	u.contacts = append(u.contacts, user)
}

func (u *ChatUser) SendMessage(message string) {
	fmt.Println(u.name + " sends: " + message)
	for _, contact := range u.contacts {
		contact.ReceiveMessage(u.name, message)
	}
}

func (u *ChatUser) ReceiveMessage(from string, message string) {
	fmt.Println(u.name + " received from " + from + ": " + message)
}

func main() {
	alice := NewChatUser("Alice")
	bob := NewChatUser("Bob")
	charlie := NewChatUser("Charlie")

	alice.AddContact(bob)
	alice.AddContact(charlie)
	bob.AddContact(alice)
	bob.AddContact(charlie)
	charlie.AddContact(alice)
	charlie.AddContact(bob)

	alice.SendMessage("Hey everyone!")
	bob.SendMessage("Hi Alice!")
}
```

---

#### Why This Breaks Down

**1. Tight Coupling** Every participant directly references every other participant. Alice knows Bob and Charlie. Bob knows Alice and Charlie. Add a fourth user Dave and you must update every existing user to add Dave as a contact.

**2. Poor Scalability** With 3 users you need 6 connections. With 10 users you need 90 connections. The number of connections grows as N×(N-1) it explodes fast.

**3. No Central Control** Want to add a rule like "muted users cannot send messages" or "log every message"? You must add that logic to every single `ChatUser` class.

**4. No Reusability** `ChatUser` is hardwired to talk to other `ChatUser` objects directly. You cannot reuse it in a different context without dragging all its dependencies with it.

**5. Violates Single Responsibility** `ChatUser` manages its own data AND manages the coordination of who talks to whom. Two very different responsibilities in one class.

---

#### What We Really Need

- Each user should only know how to send and receive messages nothing else.
- All coordination logic who gets notified, who is muted, logging should live in one central place.
- Adding or removing a user should require zero changes to existing users.

This is exactly what the **Mediator Pattern** is designed to solve.

---

## 2. The Mediator Pattern

The Mediator Pattern promotes loose coupling by centralizing communication between objects. Instead of components referring to each other directly, they all communicate through a single mediator.

Two characteristics define it:

**1. Centralized communication** All interaction logic lives in one place the mediator. Components never call methods on each other. When a component changes, it notifies the mediator, and the mediator coordinates the response. The complex web of many-to-many connections gets replaced by a simple star topology with the mediator at the center.

**2. Loose coupling between components** Each component depends only on the mediator interface not on any other component. Components can be added, removed, or replaced without modifying each other. The mediator is the only class that knows the full set of participants and how they interact.

> **Note**
> 
> **Real-World Analogy**
> 
> Think about an **air traffic control tower**.
> 
> Planes approaching an airport do not talk to each other to negotiate landing order or runway assignments that would be chaos with dozens of planes in the air. Instead every pilot talks only to the control tower.
> 
> The tower knows the position, speed, and fuel status of every plane and coordinates them: "Flight 237, hold at 5,000 feet. Flight 412, cleared for runway 28L."
> 
> The tower is the mediator. Planes are the components. A new plane enters the airspace the tower handles it. A plane diverts the tower adjusts. The other planes never need to know.

**Class Diagram**

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245818364-bbb83b18.png

---

#### The Four Participants

**Mediator Interface `ChatMediator`** Declares the contract for communication `sendMessage()` and `addUser()`. Every component depends only on this interface, never on concrete components.

**Concrete Mediator `ChatRoom`** Implements `ChatMediator` and contains all coordination logic. Holds references to every user and decides who gets notified and how. This class is intentionally allowed to know about everyone it absorbs the coupling that would otherwise be spread across all components.

**Abstract Component `User`** Holds a reference to the mediator and provides `send()` and `receive()` methods. Never holds references to other users.

**Concrete Component `ChatUser`** Sends messages by calling `mediator.sendMessage()` and receives messages via `receive()`. Completely unaware of any other user in the room.

---

## 3. How It Works

![image.png](../images/mediator/1778245818553-059e7ef0.png)

**Step 1** The client creates a `ChatRoom` mediator and registers all users with it.

**Step 2** When Alice wants to send a message she calls `send()` on herself not on Bob or Charlie directly.

**Step 3** `send()` delegates to `mediator.sendMessage(message, this)`. Alice notifies the mediator that is all she does.

**Step 4** The `ChatRoom` mediator receives the message and loops through its user list. It calls `receive()` on every user except the sender.

**Step 5** Bob and Charlie receive the message without Alice ever knowing they exist. Adding a fourth user Dave means registering him with `ChatRoom`. Alice, Bob, and Charlie are completely unaffected.

---

## 4. Implementing Mediator Pattern

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245819183-67f3185e.png

Let's refactor the Chat Room system step by step.

##### Step 1: Define the Mediator Interface

**javascript**

```javascript
interface ChatMediator {
    void sendMessage(String message, User sender);
    void addUser(User user);
}
```

**python**

```python
from abc import ABC, abstractmethod


class ChatMediator(ABC):
    @abstractmethod
    def send_message(self, message, sender):
        pass

    @abstractmethod
    def add_user(self, user):
        pass


if __name__ == "__main__":
    print("ChatMediator interface defined.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("ChatMediator interface defined.");
    }
}

interface User {
    String getName();
}

interface ChatMediator {
    void sendMessage(String message, User sender);
    void addUser(User user);
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class User;

class ChatMediator {
public:
    virtual void sendMessage(const string& message, User* sender) = 0;
    virtual void addUser(User* user) = 0;
    virtual ~ChatMediator() = default;
};

int main() {
    cout << "ChatMediator interface defined." << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

interface ChatMediator
{
    void SendMessage(string message, User sender);
    void AddUser(User user);
}

interface User
{
    string GetName();
}

class Program
{
    static void Main(string[] args)
    {
        Console.WriteLine("ChatMediator interface defined.");
    }
}
```

**go**

```go
package main

import "fmt"

type User interface {
	GetName() string
}

type ChatMediator interface {
	SendMessage(message string, sender User)
	AddUser(user User)
}

func main() {
	fmt.Println("ChatMediator interface defined.")
}
```

##### Step 2: Define the Abstract Component

**javascript**

```javascript
abstract class User {
    protected ChatMediator mediator;
    protected String name;

    public User(ChatMediator mediator, String name) {
        this.mediator = mediator;
        this.name     = name;
    }

    public abstract void send(String message);
    public abstract void receive(String message, String from);
    public String getName() { return name; }
}
```

**python**

```python
from abc import ABC, abstractmethod


class ChatMediator(ABC):
    @abstractmethod
    def send_message(self, message, sender):
        pass

    @abstractmethod
    def add_user(self, user):
        pass


class User(ABC):
    def __init__(self, mediator, name):
        self.mediator = mediator
        self.name = name

    @abstractmethod
    def send(self, message):
        pass

    @abstractmethod
    def receive(self, message, from_):
        pass

    def get_name(self):
        return self.name


if __name__ == "__main__":
    print("User abstract class defined.")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("User abstract class defined.");
    }
}

interface ChatMediator {
    void sendMessage(String message, User sender);
    void addUser(User user);
}

abstract class User {
    protected ChatMediator mediator;
    protected String name;

    public User(ChatMediator mediator, String name) {
        this.mediator = mediator;
        this.name     = name;
    }

    public abstract void send(String message);
    public abstract void receive(String message, String from);
    public String getName() { return name; }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class User;

class ChatMediator {
public:
    virtual void sendMessage(const string& message, User* sender) = 0;
    virtual void addUser(User* user) = 0;
    virtual ~ChatMediator() = default;
};

class User {
protected:
    ChatMediator* mediator;
    string name;
public:
    User(ChatMediator* mediator, string name) : mediator(mediator), name(name) {}

    virtual void send(const string& message) = 0;
    virtual void receive(const string& message, const string& from) = 0;
    string getName() { return name; }
    virtual ~User() = default;
};

int main() {
    cout << "User abstract class defined." << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

interface ChatMediator
{
    void SendMessage(string message, User sender);
    void AddUser(User user);
}

abstract class User
{
    protected ChatMediator mediator;
    protected string name;

    public User(ChatMediator mediator, string name)
    {
        this.mediator = mediator;
        this.name = name;
    }

    public abstract void Send(string message);
    public abstract void Receive(string message, string from);
    public string GetName() { return name; }
}

class Program
{
    static void Main(string[] args)
    {
        Console.WriteLine("User abstract class defined.");
    }
}
```

**go**

```go
package main

import "fmt"

type ChatMediator interface {
	SendMessage(message string, sender User)
	AddUser(user User)
}

type User interface {
	Send(message string)
	Receive(message string, from string)
	GetName() string
}

type BaseUser struct {
	mediator ChatMediator
	name     string
}

func (u *BaseUser) GetName() string {
	return u.name
}

func main() {
	fmt.Println("User abstract class defined.")
}
```

##### Step 3: Implement Concrete Components

**javascript**

```javascript
class ChatUser extends User {
    public ChatUser(ChatMediator mediator, String name) {
        super(mediator, name);
    }

    @Override
    public void send(String message) {
        System.out.println(name + " sends: " + message);
        mediator.sendMessage(message, this);
    }

    @Override
    public void receive(String message, String from) {
        System.out.println(name + " receives from " + from + ": " + message);
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class ChatMediator(ABC):
    @abstractmethod
    def send_message(self, message, sender):
        pass

    @abstractmethod
    def add_user(self, user):
        pass


class User(ABC):
    def __init__(self, mediator, name):
        self.mediator = mediator
        self.name = name

    @abstractmethod
    def send(self, message):
        pass

    @abstractmethod
    def receive(self, message, from_):
        pass

    def get_name(self):
        return self.name


class ChatUser(User):
    def __init__(self, mediator, name):
        super().__init__(mediator, name)

    def send(self, message):
        print(f"{self.name} sends: {message}")
        self.mediator.send_message(message, self)

    def receive(self, message, from_):
        print(f"{self.name} receives from {from_}: {message}")


class DummyMediator(ChatMediator):
    def send_message(self, message, sender):
        pass

    def add_user(self, user):
        pass


if __name__ == "__main__":
    alice = ChatUser(DummyMediator(), "Alice")
    alice.send("Hello!")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        User alice = new ChatUser(new DummyMediator(), "Alice");
        alice.send("Hello!");
    }
}

interface ChatMediator {
    void sendMessage(String message, User sender);
    void addUser(User user);
}

abstract class User {
    protected ChatMediator mediator;
    protected String name;

    public User(ChatMediator mediator, String name) {
        this.mediator = mediator;
        this.name     = name;
    }

    public abstract void send(String message);
    public abstract void receive(String message, String from);
    public String getName() { return name; }
}

class ChatUser extends User {
    public ChatUser(ChatMediator mediator, String name) {
        super(mediator, name);
    }

    @Override
    public void send(String message) {
        System.out.println(name + " sends: " + message);
        mediator.sendMessage(message, this);
    }

    @Override
    public void receive(String message, String from) {
        System.out.println(name + " receives from " + from + ": " + message);
    }
}

class DummyMediator implements ChatMediator {
    @Override public void sendMessage(String message, User sender) {}
    @Override public void addUser(User user) {}
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class User;

class ChatMediator {
public:
    virtual void sendMessage(const string& message, User* sender) = 0;
    virtual void addUser(User* user) = 0;
    virtual ~ChatMediator() = default;
};

class User {
protected:
    ChatMediator* mediator;
    string name;
public:
    User(ChatMediator* mediator, string name) : mediator(mediator), name(name) {}

    virtual void send(const string& message) = 0;
    virtual void receive(const string& message, const string& from) = 0;
    string getName() { return name; }
    virtual ~User() = default;
};

class ChatUser : public User {
public:
    ChatUser(ChatMediator* mediator, string name) : User(mediator, name) {}

    void send(const string& message) override {
        cout << name << " sends: " << message << endl;
        mediator->sendMessage(message, this);
    }

    void receive(const string& message, const string& from) override {
        cout << name << " receives from " << from << ": " << message << endl;
    }
};

class DummyMediator : public ChatMediator {
public:
    void sendMessage(const string& message, User* sender) override {}
    void addUser(User* user) override {}
};

int main() {
    DummyMediator dummy;
    ChatUser alice(&dummy, "Alice");
    alice.send("Hello!");
    return 0;
}
```

**csharp**

```csharp
using System;

interface ChatMediator
{
    void SendMessage(string message, User sender);
    void AddUser(User user);
}

abstract class User
{
    protected ChatMediator mediator;
    protected string name;

    public User(ChatMediator mediator, string name)
    {
        this.mediator = mediator;
        this.name = name;
    }

    public abstract void Send(string message);
    public abstract void Receive(string message, string from);
    public string GetName() { return name; }
}

class ChatUser : User
{
    public ChatUser(ChatMediator mediator, string name) : base(mediator, name)
    {
    }

    public override void Send(string message)
    {
        Console.WriteLine(name + " sends: " + message);
        mediator.SendMessage(message, this);
    }

    public override void Receive(string message, string from)
    {
        Console.WriteLine(name + " receives from " + from + ": " + message);
    }
}

class DummyMediator : ChatMediator
{
    public void SendMessage(string message, User sender) {}
    public void AddUser(User user) {}
}

class Program
{
    static void Main(string[] args)
    {
        User alice = new ChatUser(new DummyMediator(), "Alice");
        alice.Send("Hello!");
    }
}
```

**go**

```go
package main

import "fmt"

type ChatMediator interface {
	SendMessage(message string, sender User)
	AddUser(user User)
}

type User interface {
	Send(message string)
	Receive(message string, from string)
	GetName() string
}

type BaseUser struct {
	mediator ChatMediator
	name     string
}

func (u *BaseUser) GetName() string {
	return u.name
}

type ChatUser struct {
	BaseUser
}

func NewChatUser(mediator ChatMediator, name string) *ChatUser {
	return &ChatUser{BaseUser{mediator: mediator, name: name}}
}

func (c *ChatUser) Send(message string) {
	fmt.Println(c.name + " sends: " + message)
	c.mediator.SendMessage(message, c)
}

func (c *ChatUser) Receive(message string, from string) {
	fmt.Println(c.name + " receives from " + from + ": " + message)
}

type DummyMediator struct{}

func (d *DummyMediator) SendMessage(message string, sender User) {}

func (d *DummyMediator) AddUser(user User) {}

func main() {
	var alice User = NewChatUser(&DummyMediator{}, "Alice")
	alice.Send("Hello!")
}
```

##### Step 4: Implement the Concrete Mediator

`ChatRoom` is the only class that knows about all users. It absorbs all the coordination logic so components stay clean.

**javascript**

```javascript
import java.util.ArrayList;
import java.util.List;

class ChatRoom implements ChatMediator {
    private final List<User> users = new ArrayList<>();

    @Override
    public void addUser(User user) {
        users.add(user);
        System.out.println(user.getName() + " joined the chat.");
    }

    @Override
    public void sendMessage(String message, User sender) {
        for (User user : users) {
            if (user != sender) {
                user.receive(message, sender.getName());
            }
        }
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class ChatMediator(ABC):
    @abstractmethod
    def send_message(self, message, sender):
        pass

    @abstractmethod
    def add_user(self, user):
        pass


class User(ABC):
    def __init__(self, mediator, name):
        self.mediator = mediator
        self.name = name

    @abstractmethod
    def send(self, message):
        pass

    @abstractmethod
    def receive(self, message, from_):
        pass

    def get_name(self):
        return self.name


class ChatUser(User):
    def __init__(self, mediator, name):
        super().__init__(mediator, name)

    def send(self, message):
        print(f"{self.name} sends: {message}")
        self.mediator.send_message(message, self)

    def receive(self, message, from_):
        print(f"{self.name} receives from {from_}: {message}")


class ChatRoom(ChatMediator):
    def __init__(self):
        self.users = []

    def add_user(self, user):
        self.users.append(user)
        print(f"{user.get_name()} joined the chat.")

    def send_message(self, message, sender):
        for user in self.users:
            if user is not sender:
                user.receive(message, sender.get_name())


if __name__ == "__main__":
    chat_room = ChatRoom()
    alice = ChatUser(chat_room, "Alice")
    chat_room.add_user(alice)
    alice.send("Hello!")
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        ChatRoom chatRoom = new ChatRoom();
        User alice = new ChatUser(chatRoom, "Alice");
        chatRoom.addUser(alice);
        alice.send("Hello!");
    }
}

interface ChatMediator {
    void sendMessage(String message, User sender);
    void addUser(User user);
}

abstract class User {
    protected ChatMediator mediator;
    protected String name;

    public User(ChatMediator mediator, String name) {
        this.mediator = mediator;
        this.name     = name;
    }

    public abstract void send(String message);
    public abstract void receive(String message, String from);
    public String getName() { return name; }
}

class ChatUser extends User {
    public ChatUser(ChatMediator mediator, String name) {
        super(mediator, name);
    }

    @Override
    public void send(String message) {
        System.out.println(name + " sends: " + message);
        mediator.sendMessage(message, this);
    }

    @Override
    public void receive(String message, String from) {
        System.out.println(name + " receives from " + from + ": " + message);
    }
}

class ChatRoom implements ChatMediator {
    private final List<User> users = new ArrayList<>();

    @Override
    public void addUser(User user) {
        users.add(user);
        System.out.println(user.getName() + " joined the chat.");
    }

    @Override
    public void sendMessage(String message, User sender) {
        for (User user : users) {
            if (user != sender) {
                user.receive(message, sender.getName());
            }
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class User;

class ChatMediator {
public:
    virtual void sendMessage(const string& message, User* sender) = 0;
    virtual void addUser(User* user) = 0;
    virtual ~ChatMediator() = default;
};

class User {
protected:
    ChatMediator* mediator;
    string name;
public:
    User(ChatMediator* mediator, string name) : mediator(mediator), name(name) {}

    virtual void send(const string& message) = 0;
    virtual void receive(const string& message, const string& from) = 0;
    string getName() { return name; }
    virtual ~User() = default;
};

class ChatUser : public User {
public:
    ChatUser(ChatMediator* mediator, string name) : User(mediator, name) {}

    void send(const string& message) override {
        cout << name << " sends: " << message << endl;
        mediator->sendMessage(message, this);
    }

    void receive(const string& message, const string& from) override {
        cout << name << " receives from " << from << ": " << message << endl;
    }
};

class ChatRoom : public ChatMediator {
    vector<User*> users;
public:
    void addUser(User* user) override {
        users.push_back(user);
        cout << user->getName() << " joined the chat." << endl;
    }

    void sendMessage(const string& message, User* sender) override {
        for (auto user : users) {
            if (user != sender) {
                user->receive(message, sender->getName());
            }
        }
    }
};

int main() {
    ChatRoom chatRoom;
    ChatUser alice(&chatRoom, "Alice");
    chatRoom.addUser(&alice);
    alice.send("Hello!");
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

interface ChatMediator
{
    void SendMessage(string message, User sender);
    void AddUser(User user);
}

abstract class User
{
    protected ChatMediator mediator;
    protected string name;

    public User(ChatMediator mediator, string name)
    {
        this.mediator = mediator;
        this.name = name;
    }

    public abstract void Send(string message);
    public abstract void Receive(string message, string from);
    public string GetName() { return name; }
}

class ChatUser : User
{
    public ChatUser(ChatMediator mediator, string name) : base(mediator, name)
    {
    }

    public override void Send(string message)
    {
        Console.WriteLine(name + " sends: " + message);
        mediator.SendMessage(message, this);
    }

    public override void Receive(string message, string from)
    {
        Console.WriteLine(name + " receives from " + from + ": " + message);
    }
}

class ChatRoom : ChatMediator
{
    private readonly List<User> users = new List<User>();

    public void AddUser(User user)
    {
        users.Add(user);
        Console.WriteLine(user.GetName() + " joined the chat.");
    }

    public void SendMessage(string message, User sender)
    {
        foreach (User user in users)
        {
            if (user != sender)
            {
                user.Receive(message, sender.GetName());
            }
        }
    }
}

class Program
{
    static void Main(string[] args)
    {
        ChatRoom chatRoom = new ChatRoom();
        User alice = new ChatUser(chatRoom, "Alice");
        chatRoom.AddUser(alice);
        alice.Send("Hello!");
    }
}
```

**go**

```go
package main

import "fmt"

type ChatMediator interface {
	SendMessage(message string, sender User)
	AddUser(user User)
}

type User interface {
	Send(message string)
	Receive(message string, from string)
	GetName() string
}

type BaseUser struct {
	mediator ChatMediator
	name     string
}

func (u *BaseUser) GetName() string {
	return u.name
}

type ChatUser struct {
	BaseUser
}

func NewChatUser(mediator ChatMediator, name string) *ChatUser {
	return &ChatUser{BaseUser{mediator: mediator, name: name}}
}

func (c *ChatUser) Send(message string) {
	fmt.Println(c.name + " sends: " + message)
	c.mediator.SendMessage(message, c)
}

func (c *ChatUser) Receive(message string, from string) {
	fmt.Println(c.name + " receives from " + from + ": " + message)
}

type ChatRoom struct {
	users []User
}

func NewChatRoom() *ChatRoom {
	return &ChatRoom{}
}

func (r *ChatRoom) AddUser(user User) {
	r.users = append(r.users, user)
	fmt.Println(user.GetName() + " joined the chat.")
}

func (r *ChatRoom) SendMessage(message string, sender User) {
	for _, user := range r.users {
		if user != sender {
			user.Receive(message, sender.GetName())
		}
	}
}

func main() {
	chatRoom := NewChatRoom()
	var alice User = NewChatUser(chatRoom, "Alice")
	chatRoom.AddUser(alice)
	alice.Send("Hello!")
}
```

##### Step 5: Client Code

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {
        ChatRoom chatRoom = new ChatRoom();

        User alice   = new ChatUser(chatRoom, "Alice");
        User bob     = new ChatUser(chatRoom, "Bob");
        User charlie = new ChatUser(chatRoom, "Charlie");

        chatRoom.addUser(alice);
        chatRoom.addUser(bob);
        chatRoom.addUser(charlie);

        System.out.println();
        alice.send("Hey everyone!");

        System.out.println();
        bob.send("Hi Alice!");

        System.out.println("\n--- Dave joins ---");
        User dave = new ChatUser(chatRoom, "Dave");
        chatRoom.addUser(dave);
        dave.send("Hello all!");
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class ChatMediator(ABC):
    @abstractmethod
    def send_message(self, message, sender):
        pass

    @abstractmethod
    def add_user(self, user):
        pass


class User(ABC):
    def __init__(self, mediator, name):
        self.mediator = mediator
        self.name = name

    @abstractmethod
    def send(self, message):
        pass

    @abstractmethod
    def receive(self, message, from_):
        pass

    def get_name(self):
        return self.name


class ChatUser(User):
    def __init__(self, mediator, name):
        super().__init__(mediator, name)

    def send(self, message):
        print(f"{self.name} sends: {message}")
        self.mediator.send_message(message, self)

    def receive(self, message, from_):
        print(f"{self.name} receives from {from_}: {message}")


class ChatRoom(ChatMediator):
    def __init__(self):
        self.users = []

    def add_user(self, user):
        self.users.append(user)
        print(f"{user.get_name()} joined the chat.")

    def send_message(self, message, sender):
        for user in self.users:
            if user is not sender:
                user.receive(message, sender.get_name())


if __name__ == "__main__":
    chat_room = ChatRoom()

    alice = ChatUser(chat_room, "Alice")
    bob = ChatUser(chat_room, "Bob")
    charlie = ChatUser(chat_room, "Charlie")

    chat_room.add_user(alice)
    chat_room.add_user(bob)
    chat_room.add_user(charlie)

    print()
    alice.send("Hey everyone!")

    print()
    bob.send("Hi Alice!")

    print("\n--- Dave joins ---")
    dave = ChatUser(chat_room, "Dave")
    chat_room.add_user(dave)
    dave.send("Hello all!")
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        ChatRoom chatRoom = new ChatRoom();

        User alice   = new ChatUser(chatRoom, "Alice");
        User bob     = new ChatUser(chatRoom, "Bob");
        User charlie = new ChatUser(chatRoom, "Charlie");

        chatRoom.addUser(alice);
        chatRoom.addUser(bob);
        chatRoom.addUser(charlie);

        System.out.println();
        alice.send("Hey everyone!");

        System.out.println();
        bob.send("Hi Alice!");

        System.out.println("\n--- Dave joins ---");
        User dave = new ChatUser(chatRoom, "Dave");
        chatRoom.addUser(dave);
        dave.send("Hello all!");
    }
}

interface ChatMediator {
    void sendMessage(String message, User sender);
    void addUser(User user);
}

abstract class User {
    protected ChatMediator mediator;
    protected String name;

    public User(ChatMediator mediator, String name) {
        this.mediator = mediator;
        this.name     = name;
    }

    public abstract void send(String message);
    public abstract void receive(String message, String from);
    public String getName() { return name; }
}

class ChatUser extends User {
    public ChatUser(ChatMediator mediator, String name) {
        super(mediator, name);
    }

    @Override
    public void send(String message) {
        System.out.println(name + " sends: " + message);
        mediator.sendMessage(message, this);
    }

    @Override
    public void receive(String message, String from) {
        System.out.println(name + " receives from " + from + ": " + message);
    }
}

class ChatRoom implements ChatMediator {
    private final List<User> users = new ArrayList<>();

    @Override
    public void addUser(User user) {
        users.add(user);
        System.out.println(user.getName() + " joined the chat.");
    }

    @Override
    public void sendMessage(String message, User sender) {
        for (User user : users) {
            if (user != sender) {
                user.receive(message, sender.getName());
            }
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class User;

class ChatMediator {
public:
    virtual void sendMessage(const string& message, User* sender) = 0;
    virtual void addUser(User* user) = 0;
    virtual ~ChatMediator() = default;
};

class User {
protected:
    ChatMediator* mediator;
    string name;
public:
    User(ChatMediator* mediator, string name) : mediator(mediator), name(name) {}

    virtual void send(const string& message) = 0;
    virtual void receive(const string& message, const string& from) = 0;
    string getName() { return name; }
    virtual ~User() = default;
};

class ChatUser : public User {
public:
    ChatUser(ChatMediator* mediator, string name) : User(mediator, name) {}

    void send(const string& message) override {
        cout << name << " sends: " << message << endl;
        mediator->sendMessage(message, this);
    }

    void receive(const string& message, const string& from) override {
        cout << name << " receives from " << from << ": " << message << endl;
    }
};

class ChatRoom : public ChatMediator {
    vector<User*> users;
public:
    void addUser(User* user) override {
        users.push_back(user);
        cout << user->getName() << " joined the chat." << endl;
    }

    void sendMessage(const string& message, User* sender) override {
        for (auto user : users) {
            if (user != sender) {
                user->receive(message, sender->getName());
            }
        }
    }
};

int main() {
    ChatRoom chatRoom;

    ChatUser alice(&chatRoom, "Alice");
    ChatUser bob(&chatRoom, "Bob");
    ChatUser charlie(&chatRoom, "Charlie");

    chatRoom.addUser(&alice);
    chatRoom.addUser(&bob);
    chatRoom.addUser(&charlie);

    cout << endl;
    alice.send("Hey everyone!");

    cout << endl;
    bob.send("Hi Alice!");

    cout << endl << "--- Dave joins ---" << endl;
    ChatUser dave(&chatRoom, "Dave");
    chatRoom.addUser(&dave);
    dave.send("Hello all!");

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

interface ChatMediator
{
    void SendMessage(string message, User sender);
    void AddUser(User user);
}

abstract class User
{
    protected ChatMediator mediator;
    protected string name;

    public User(ChatMediator mediator, string name)
    {
        this.mediator = mediator;
        this.name = name;
    }

    public abstract void Send(string message);
    public abstract void Receive(string message, string from);
    public string GetName() { return name; }
}

class ChatUser : User
{
    public ChatUser(ChatMediator mediator, string name) : base(mediator, name)
    {
    }

    public override void Send(string message)
    {
        Console.WriteLine(name + " sends: " + message);
        mediator.SendMessage(message, this);
    }

    public override void Receive(string message, string from)
    {
        Console.WriteLine(name + " receives from " + from + ": " + message);
    }
}

class ChatRoom : ChatMediator
{
    private readonly List<User> users = new List<User>();

    public void AddUser(User user)
    {
        users.Add(user);
        Console.WriteLine(user.GetName() + " joined the chat.");
    }

    public void SendMessage(string message, User sender)
    {
        foreach (User user in users)
        {
            if (user != sender)
            {
                user.Receive(message, sender.GetName());
            }
        }
    }
}

class Program
{
    static void Main(string[] args)
    {
        ChatRoom chatRoom = new ChatRoom();

        User alice = new ChatUser(chatRoom, "Alice");
        User bob = new ChatUser(chatRoom, "Bob");
        User charlie = new ChatUser(chatRoom, "Charlie");

        chatRoom.AddUser(alice);
        chatRoom.AddUser(bob);
        chatRoom.AddUser(charlie);

        Console.WriteLine();
        alice.Send("Hey everyone!");

        Console.WriteLine();
        bob.Send("Hi Alice!");

        Console.WriteLine("\n--- Dave joins ---");
        User dave = new ChatUser(chatRoom, "Dave");
        chatRoom.AddUser(dave);
        dave.Send("Hello all!");
    }
}
```

**go**

```go
package main

import "fmt"

type ChatMediator interface {
	SendMessage(message string, sender User)
	AddUser(user User)
}

type User interface {
	Send(message string)
	Receive(message string, from string)
	GetName() string
}

type BaseUser struct {
	mediator ChatMediator
	name     string
}

func (u *BaseUser) GetName() string {
	return u.name
}

type ChatUser struct {
	BaseUser
}

func NewChatUser(mediator ChatMediator, name string) *ChatUser {
	return &ChatUser{BaseUser{mediator: mediator, name: name}}
}

func (c *ChatUser) Send(message string) {
	fmt.Println(c.name + " sends: " + message)
	c.mediator.SendMessage(message, c)
}

func (c *ChatUser) Receive(message string, from string) {
	fmt.Println(c.name + " receives from " + from + ": " + message)
}

type ChatRoom struct {
	users []User
}

func NewChatRoom() *ChatRoom {
	return &ChatRoom{}
}

func (r *ChatRoom) AddUser(user User) {
	r.users = append(r.users, user)
	fmt.Println(user.GetName() + " joined the chat.")
}

func (r *ChatRoom) SendMessage(message string, sender User) {
	for _, user := range r.users {
		if user != sender {
			user.Receive(message, sender.GetName())
		}
	}
}

func main() {
	chatRoom := NewChatRoom()

	var alice User = NewChatUser(chatRoom, "Alice")
	var bob User = NewChatUser(chatRoom, "Bob")
	var charlie User = NewChatUser(chatRoom, "Charlie")

	chatRoom.AddUser(alice)
	chatRoom.AddUser(bob)
	chatRoom.AddUser(charlie)

	fmt.Println()
	alice.Send("Hey everyone!")

	fmt.Println()
	bob.Send("Hi Alice!")

	fmt.Println("\n--- Dave joins ---")
	var dave User = NewChatUser(chatRoom, "Dave")
	chatRoom.AddUser(dave)
	dave.Send("Hello all!")
}
```

Output

**java**

```java
Alice joined the chat.
Bob joined the chat.
Charlie joined the chat.

Alice sends: Hey everyone!
Bob receives from Alice: Hey everyone!
Charlie receives from Alice: Hey everyone!

Bob sends: Hi Alice!
Alice receives from Bob: Hi Alice!
Charlie receives from Bob: Hi Alice!

--- Dave joins ---
Dave joined the chat.
Dave sends: Hello all!
Alice receives from Dave: Hello all!
Bob receives from Dave: Hello all!
Charlie receives from Dave: Hello all!
```

Notice how adding Dave required zero changes to Alice, Bob, or Charlie. No user holds a reference to any other user. All coordination lives in`ChatRoom`.

If we want to add a rule like "muted users cannot send" or "log every message" we change only`ChatRoom`.

---

#### What We Achieved

**Loose Coupling** No user holds a reference to any other user. Every user only knows the mediator. Alice has no idea Bob or Charlie exist and does not need to.

**Centralized Coordination** All routing logic lives in `ChatRoom`. Want to add "muted users cannot send" or "log every message"? Change only `ChatRoom` zero changes to any user class.

**Easy to Extend** Adding Dave required registering one new user with the mediator. Alice, Bob, and Charlie were completely untouched. This is the Open/Closed Principle in action.

**Scales Cleanly** The naive approach needed N×(N-1) direct connections. With the mediator every user needs exactly one connection to `ChatRoom`. Ten users means ten connections instead of ninety.

**Reusable Components** `ChatUser` is no longer hardwired to specific peers. The same class works in any chat room, any context, with any set of participants because it depends only on the `ChatMediator` interface.

**Separation of Concerns** Each user focuses only on sending and receiving. The mediator focuses only on coordination. Neither bleeds into the other's responsibility.
