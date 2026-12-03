# Command

*Master Low Level Design › Behavioral Design Patterns*

Source: https://algorithmxlr8.io/lld/command

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245808804-9703c8e9.png

> You typed something, deleted it, and then hit undo and it came back. How does the app know what to undo? It does not just remember the result. It remembers the **action itself** as an object.

That is exactly what the **Command Pattern** does.

Instead of calling a method directly, you wrap the request in an object a command. That command knows what to do, who to do it to, and how to undo it.

Without Command Pattern:

**javascript**

```javascript
// Sender directly calls receiver - tightly coupled
textEditor.bold();
textEditor.italic();
textEditor.delete();
```

**python**

```python
class TextEditor:
    def bold(self):
        print("Applying bold formatting")

    def italic(self):
        print("Applying italic formatting")

    def delete(self):
        print("Deleting selected text")


if __name__ == "__main__":
    text_editor = TextEditor()

    # Sender directly calls receiver - tightly coupled
    text_editor.bold()
    text_editor.italic()
    text_editor.delete()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        TextEditor textEditor = new TextEditor();

        // Sender directly calls receiver - tightly coupled
        textEditor.bold();
        textEditor.italic();
        textEditor.delete();
    }
}

class TextEditor {
    public void bold() {
        System.out.println("Applying bold formatting");
    }

    public void italic() {
        System.out.println("Applying italic formatting");
    }

    public void delete() {
        System.out.println("Deleting selected text");
    }
}

```

**cpp**

```cpp
#include <iostream>
using namespace std;

class TextEditor {
public:
    void bold() { cout << "Applying bold formatting" << endl; }
    void italic() { cout << "Applying italic formatting" << endl; }
    void deleteText() { cout << "Deleting selected text" << endl; }
};

int main() {
    TextEditor textEditor;

    // Sender directly calls receiver - tightly coupled
    textEditor.bold();
    textEditor.italic();
    textEditor.deleteText();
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
        TextEditor textEditor = new TextEditor();

        textEditor.Bold();
        textEditor.Italic();
        textEditor.Delete();
    }
}

class TextEditor
{
    public void Bold()
    {
        Console.WriteLine("Applying bold formatting");
    }

    public void Italic()
    {
        Console.WriteLine("Applying italic formatting");
    }

    public void Delete()
    {
        Console.WriteLine("Deleting selected text");
    }
}

```

**go**

```go
package main

import "fmt"

type TextEditor struct{}

func (t *TextEditor) Bold() {
	fmt.Println("Applying bold formatting")
}

func (t *TextEditor) Italic() {
	fmt.Println("Applying italic formatting")
}

func (t *TextEditor) Delete() {
	fmt.Println("Deleting selected text")
}

func main() {
	textEditor := &TextEditor{}

	textEditor.Bold()
	textEditor.Italic()
	textEditor.Delete()
}

```

The sender has to know everything about the receiver. Want to undo? Add undo logic everywhere. Want to queue actions? No way. Want to log every action? Good luck.

With Command Pattern:

**javascript**

```javascript
// Each action is an object
Command bold   = new BoldCommand(textEditor);
Command italic = new ItalicCommand(textEditor);

// Execute
bold.execute();

// Undo
bold.undo();

// Queue for later
queue.add(italic);
```

**python**

```python
class TextEditor:
    def bold(self):
        print("Applying bold formatting")

    def italic(self):
        print("Applying italic formatting")

    def unbold(self):
        print("Removing bold formatting")


from abc import ABC, abstractmethod


class Command(ABC):
    @abstractmethod
    def execute(self):
        pass

    @abstractmethod
    def undo(self):
        pass


class BoldCommand(Command):
    def __init__(self, text_editor):
        self.text_editor = text_editor

    def execute(self):
        self.text_editor.bold()

    def undo(self):
        self.text_editor.unbold()


class ItalicCommand(Command):
    def __init__(self, text_editor):
        self.text_editor = text_editor

    def execute(self):
        self.text_editor.italic()

    def undo(self):
        print("Removing italic formatting")


if __name__ == "__main__":
    text_editor = TextEditor()
    queue = []

    # Each action is an object
    bold = BoldCommand(text_editor)
    italic = ItalicCommand(text_editor)

    # Execute
    bold.execute()

    # Undo
    bold.undo()

    # Queue for later
    queue.append(italic)

```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        TextEditor textEditor = new TextEditor();
        List<Command> queue = new ArrayList<>();

        // Each action is an object
        Command bold   = new BoldCommand(textEditor);
        Command italic = new ItalicCommand(textEditor);

        // Execute
        bold.execute();

        // Undo
        bold.undo();

        // Queue for later
        queue.add(italic);
    }
}

class TextEditor {
    public void bold() {
        System.out.println("Applying bold formatting");
    }

    public void italic() {
        System.out.println("Applying italic formatting");
    }

    public void unbold() {
        System.out.println("Removing bold formatting");
    }
}

interface Command {
    void execute();
    void undo();
}

class BoldCommand implements Command {
    private final TextEditor textEditor;

    public BoldCommand(TextEditor textEditor) {
        this.textEditor = textEditor;
    }

    @Override
    public void execute() { textEditor.bold(); }

    @Override
    public void undo() { textEditor.unbold(); }
}

class ItalicCommand implements Command {
    private final TextEditor textEditor;

    public ItalicCommand(TextEditor textEditor) {
        this.textEditor = textEditor;
    }

    @Override
    public void execute() { textEditor.italic(); }

    @Override
    public void undo() { System.out.println("Removing italic formatting"); }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

class TextEditor {
public:
    void bold() { cout << "Applying bold formatting" << endl; }
    void italic() { cout << "Applying italic formatting" << endl; }
    void unbold() { cout << "Removing bold formatting" << endl; }
};

class Command {
public:
    virtual void execute() = 0;
    virtual void undo() = 0;
    virtual ~Command() = default;
};

class BoldCommand : public Command {
    TextEditor& textEditor;
public:
    BoldCommand(TextEditor& textEditor) : textEditor(textEditor) {}

    void execute() override { textEditor.bold(); }
    void undo() override { textEditor.unbold(); }
};

class ItalicCommand : public Command {
    TextEditor& textEditor;
public:
    ItalicCommand(TextEditor& textEditor) : textEditor(textEditor) {}

    void execute() override { textEditor.italic(); }
    void undo() override { cout << "Removing italic formatting" << endl; }
};

int main() {
    TextEditor textEditor;
    vector<Command*> queue;

    // Each action is an object
    BoldCommand bold(textEditor);
    ItalicCommand italic(textEditor);

    // Execute
    bold.execute();

    // Undo
    bold.undo();

    // Queue for later
    queue.push_back(&italic);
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
        TextEditor textEditor = new TextEditor();
        List<Command> queue = new List<Command>();

        Command bold = new BoldCommand(textEditor);
        Command italic = new ItalicCommand(textEditor);

        bold.Execute();

        bold.Undo();

        queue.Add(italic);
    }
}

class TextEditor
{
    public void Bold()
    {
        Console.WriteLine("Applying bold formatting");
    }

    public void Italic()
    {
        Console.WriteLine("Applying italic formatting");
    }

    public void Unbold()
    {
        Console.WriteLine("Removing bold formatting");
    }
}

interface Command
{
    void Execute();
    void Undo();
}

class BoldCommand : Command
{
    private readonly TextEditor textEditor;

    public BoldCommand(TextEditor textEditor)
    {
        this.textEditor = textEditor;
    }

    public void Execute() { textEditor.Bold(); }

    public void Undo() { textEditor.Unbold(); }
}

class ItalicCommand : Command
{
    private readonly TextEditor textEditor;

    public ItalicCommand(TextEditor textEditor)
    {
        this.textEditor = textEditor;
    }

    public void Execute() { textEditor.Italic(); }

    public void Undo() { Console.WriteLine("Removing italic formatting"); }
}

```

**go**

```go
package main

import "fmt"

type TextEditor struct{}

func (t *TextEditor) Bold() {
	fmt.Println("Applying bold formatting")
}

func (t *TextEditor) Italic() {
	fmt.Println("Applying italic formatting")
}

func (t *TextEditor) Unbold() {
	fmt.Println("Removing bold formatting")
}

type Command interface {
	Execute()
	Undo()
}

type BoldCommand struct {
	textEditor *TextEditor
}

func NewBoldCommand(textEditor *TextEditor) *BoldCommand {
	return &BoldCommand{textEditor: textEditor}
}

func (c *BoldCommand) Execute() { c.textEditor.Bold() }

func (c *BoldCommand) Undo() { c.textEditor.Unbold() }

type ItalicCommand struct {
	textEditor *TextEditor
}

func NewItalicCommand(textEditor *TextEditor) *ItalicCommand {
	return &ItalicCommand{textEditor: textEditor}
}

func (c *ItalicCommand) Execute() { c.textEditor.Italic() }

func (c *ItalicCommand) Undo() { fmt.Println("Removing italic formatting") }

func main() {
	textEditor := &TextEditor{}
	queue := []Command{}

	var bold Command = NewBoldCommand(textEditor)
	var italic Command = NewItalicCommand(textEditor)

	bold.Execute()

	bold.Undo()

	queue = append(queue, italic)
	_ = queue
}

```

Each action is now a self-contained object. You can execute it, undo it, queue it, log it, or replay it without the sender knowing anything about the receiver.

It is useful when:

- You need undo and redo functionality.
- You want to queue or schedule actions.
- You want to log every operation that happens.
- You want to decouple who triggers an action from who performs it.

Let's walk through a real example and see how it works.

---

## 1. The Problem: Tightly Coupled Restaurant Order System

Imagine you are building a restaurant management system. The system needs to send orders to different stations the kitchen, the bar, and the dessert counter.

---

#### Naive Implementation

**javascript**

```javascript
class Kitchen {
    public void cookMeal(String meal) {
        System.out.println("Kitchen: Cooking " + meal);
    }

    public void cancelMeal(String meal) {
        System.out.println("Kitchen: Cancelling " + meal);
    }
}

class Bar {
    public void prepareDrink(String drink) {
        System.out.println("Bar: Preparing " + drink);
    }

    public void cancelDrink(String drink) {
        System.out.println("Bar: Cancelling " + drink);
    }
}

class DessertCounter {
    public void prepareDessert(String dessert) {
        System.out.println("Dessert: Preparing " + dessert);
    }
}

class WaiterNaive {
    private final Kitchen kitchen;
    private final Bar bar;
    private final DessertCounter dessert;

    public WaiterNaive(Kitchen kitchen, Bar bar, DessertCounter dessert) {
        this.kitchen = kitchen;
        this.bar     = bar;
        this.dessert = dessert;
    }

    public void placeKitchenOrder(String meal) {
        kitchen.cookMeal(meal);
    }

    public void placeBarOrder(String drink) {
        bar.prepareDrink(drink);
    }

    public void placeDessertOrder(String item) {
        dessert.prepareDessert(item);
    }
}

public class Main {
    public static void main(String[] args) {
        Kitchen kitchen = new Kitchen();
        Bar bar         = new Bar();
        DessertCounter dessert = new DessertCounter();

        WaiterNaive waiter = new WaiterNaive(kitchen, bar, dessert);
        waiter.placeKitchenOrder("Pasta");
        waiter.placeBarOrder("Juice");
        waiter.placeDessertOrder("Cake");
    }
}
```

**python**

```python
class Kitchen:
    def cook_meal(self, meal):
        print(f"Kitchen: Cooking {meal}")

    def cancel_meal(self, meal):
        print(f"Kitchen: Cancelling {meal}")


class Bar:
    def prepare_drink(self, drink):
        print(f"Bar: Preparing {drink}")

    def cancel_drink(self, drink):
        print(f"Bar: Cancelling {drink}")


class DessertCounter:
    def prepare_dessert(self, dessert):
        print(f"Dessert: Preparing {dessert}")


class WaiterNaive:
    def __init__(self, kitchen, bar, dessert):
        self.kitchen = kitchen
        self.bar = bar
        self.dessert = dessert

    def place_kitchen_order(self, meal):
        self.kitchen.cook_meal(meal)

    def place_bar_order(self, drink):
        self.bar.prepare_drink(drink)

    def place_dessert_order(self, item):
        self.dessert.prepare_dessert(item)


if __name__ == "__main__":
    kitchen = Kitchen()
    bar = Bar()
    dessert = DessertCounter()

    waiter = WaiterNaive(kitchen, bar, dessert)
    waiter.place_kitchen_order("Pasta")
    waiter.place_bar_order("Juice")
    waiter.place_dessert_order("Cake")

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Kitchen kitchen = new Kitchen();
        Bar bar         = new Bar();
        DessertCounter dessert = new DessertCounter();

        WaiterNaive waiter = new WaiterNaive(kitchen, bar, dessert);
        waiter.placeKitchenOrder("Pasta");
        waiter.placeBarOrder("Juice");
        waiter.placeDessertOrder("Cake");
    }
}

class Kitchen {
    public void cookMeal(String meal) {
        System.out.println("Kitchen: Cooking " + meal);
    }

    public void cancelMeal(String meal) {
        System.out.println("Kitchen: Cancelling " + meal);
    }
}

class Bar {
    public void prepareDrink(String drink) {
        System.out.println("Bar: Preparing " + drink);
    }

    public void cancelDrink(String drink) {
        System.out.println("Bar: Cancelling " + drink);
    }
}

class DessertCounter {
    public void prepareDessert(String dessert) {
        System.out.println("Dessert: Preparing " + dessert);
    }
}

class WaiterNaive {
    private final Kitchen kitchen;
    private final Bar bar;
    private final DessertCounter dessert;

    public WaiterNaive(Kitchen kitchen, Bar bar, DessertCounter dessert) {
        this.kitchen = kitchen;
        this.bar     = bar;
        this.dessert = dessert;
    }

    public void placeKitchenOrder(String meal) {
        kitchen.cookMeal(meal);
    }

    public void placeBarOrder(String drink) {
        bar.prepareDrink(drink);
    }

    public void placeDessertOrder(String item) {
        dessert.prepareDessert(item);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Kitchen {
public:
    void cookMeal(const string& meal) { cout << "Kitchen: Cooking " << meal << endl; }
    void cancelMeal(const string& meal) { cout << "Kitchen: Cancelling " << meal << endl; }
};

class Bar {
public:
    void prepareDrink(const string& drink) { cout << "Bar: Preparing " << drink << endl; }
    void cancelDrink(const string& drink) { cout << "Bar: Cancelling " << drink << endl; }
};

class DessertCounter {
public:
    void prepareDessert(const string& dessert) { cout << "Dessert: Preparing " << dessert << endl; }
};

class WaiterNaive {
    Kitchen& kitchen;
    Bar& bar;
    DessertCounter& dessert;
public:
    WaiterNaive(Kitchen& kitchen, Bar& bar, DessertCounter& dessert)
        : kitchen(kitchen), bar(bar), dessert(dessert) {}

    void placeKitchenOrder(const string& meal) { kitchen.cookMeal(meal); }
    void placeBarOrder(const string& drink) { bar.prepareDrink(drink); }
    void placeDessertOrder(const string& item) { dessert.prepareDessert(item); }
};

int main() {
    Kitchen kitchen;
    Bar bar;
    DessertCounter dessert;

    WaiterNaive waiter(kitchen, bar, dessert);
    waiter.placeKitchenOrder("Pasta");
    waiter.placeBarOrder("Juice");
    waiter.placeDessertOrder("Cake");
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
        Kitchen kitchen = new Kitchen();
        Bar bar = new Bar();
        DessertCounter dessert = new DessertCounter();

        WaiterNaive waiter = new WaiterNaive(kitchen, bar, dessert);
        waiter.PlaceKitchenOrder("Pasta");
        waiter.PlaceBarOrder("Juice");
        waiter.PlaceDessertOrder("Cake");
    }
}

class Kitchen
{
    public void CookMeal(string meal)
    {
        Console.WriteLine("Kitchen: Cooking " + meal);
    }

    public void CancelMeal(string meal)
    {
        Console.WriteLine("Kitchen: Cancelling " + meal);
    }
}

class Bar
{
    public void PrepareDrink(string drink)
    {
        Console.WriteLine("Bar: Preparing " + drink);
    }

    public void CancelDrink(string drink)
    {
        Console.WriteLine("Bar: Cancelling " + drink);
    }
}

class DessertCounter
{
    public void PrepareDessert(string dessert)
    {
        Console.WriteLine("Dessert: Preparing " + dessert);
    }
}

class WaiterNaive
{
    private readonly Kitchen kitchen;
    private readonly Bar bar;
    private readonly DessertCounter dessert;

    public WaiterNaive(Kitchen kitchen, Bar bar, DessertCounter dessert)
    {
        this.kitchen = kitchen;
        this.bar = bar;
        this.dessert = dessert;
    }

    public void PlaceKitchenOrder(string meal)
    {
        kitchen.CookMeal(meal);
    }

    public void PlaceBarOrder(string drink)
    {
        bar.PrepareDrink(drink);
    }

    public void PlaceDessertOrder(string item)
    {
        dessert.PrepareDessert(item);
    }
}

```

**go**

```go
package main

import "fmt"

type Kitchen struct{}

func (k *Kitchen) CookMeal(meal string) {
	fmt.Println("Kitchen: Cooking " + meal)
}

func (k *Kitchen) CancelMeal(meal string) {
	fmt.Println("Kitchen: Cancelling " + meal)
}

type Bar struct{}

func (b *Bar) PrepareDrink(drink string) {
	fmt.Println("Bar: Preparing " + drink)
}

func (b *Bar) CancelDrink(drink string) {
	fmt.Println("Bar: Cancelling " + drink)
}

type DessertCounter struct{}

func (d *DessertCounter) PrepareDessert(dessert string) {
	fmt.Println("Dessert: Preparing " + dessert)
}

type WaiterNaive struct {
	kitchen *Kitchen
	bar     *Bar
	dessert *DessertCounter
}

func NewWaiterNaive(kitchen *Kitchen, bar *Bar, dessert *DessertCounter) *WaiterNaive {
	return &WaiterNaive{kitchen: kitchen, bar: bar, dessert: dessert}
}

func (w *WaiterNaive) PlaceKitchenOrder(meal string) {
	w.kitchen.CookMeal(meal)
}

func (w *WaiterNaive) PlaceBarOrder(drink string) {
	w.bar.PrepareDrink(drink)
}

func (w *WaiterNaive) PlaceDessertOrder(item string) {
	w.dessert.PrepareDessert(item)
}

func main() {
	kitchen := &Kitchen{}
	bar := &Bar{}
	dessert := &DessertCounter{}

	waiter := NewWaiterNaive(kitchen, bar, dessert)
	waiter.PlaceKitchenOrder("Pasta")
	waiter.PlaceBarOrder("Juice")
	waiter.PlaceDessertOrder("Cake")
}

```

---

### Why This Design Fails

**1. Tight Coupling** `WaiterNaive` directly knows about every station `Kitchen`, `Bar`, and `DessertCounter`. Add a new station like a Grill Counter and you must modify the waiter class again.

**2. Poor Scalability** Every new station means new fields, new methods, and a bigger class. The waiter ends up knowing about every single thing happening in the restaurant.

**3. No Undo Support** Customer wants to cancel an order? You would have to manually track every order placed, write custom cancellation logic for each station, and add `if-else` blocks to figure out what to reverse.

**4. No Queuing or Scheduling** Want to delay an order or queue it for rush hour? Impossible actions are hardcoded method calls, not objects you can store and fire later.

**5. No Reusable Actions** If the same "cook pasta" order needs to come from a waiter, a mobile app, and a self-service kiosk each one needs its own direct coupling to `Kitchen`. The action cannot be passed around independently.

---

### What We Really Need

Each order"cook pasta", "prepare juice", "serve cake" should be a standalone object that knows what to do, which station handles it, how to execute it, and how to cancel it. The waiter should not care how an order works. They just deliver it.

This is exactly what the **Command Pattern** enables.

---

## 2. What is the Command Pattern?

The Command Pattern turns a request into a standalone object containing everything needed to perform that request. This lets you queue requests, delay execution, log every action, and support undo all without the sender knowing anything about the receiver.

Two things define it:

**1. Requests become objects** Each action cook a meal, prepare a drink, serve dessert becomes its own object implementing a common interface. The object holds a reference to the receiver and knows exactly how to execute and undo the action.

**2. Invoker and receiver are decoupled** The waiter does not know how the kitchen cooks. The kitchen does not know who placed the order. The command object sits between them and handles the translation completely.

> **Note**
> 
> Real-World Analogy**  
> Think about ordering food at a restaurant.
> 
> You tell the waiter what you want. The waiter writes it on an **order slip**. The waiter does not cook the food they carry the slip to the kitchen. The chef reads the slip and prepares the dish.- The **order slip** is the Command object
> - The **waiter** is the Invoker carries and delivers the request
> - The **chef** is the Receiver does the actual work
> - The **customer** is the Client creates the request
> 
> The waiter does not need to know how to cook. The chef does not need to know who ordered. The slip decouples them completely.

---

![image.png](../images/command/1778245808880-d8c41ede.png)

### The Four Participants

**Command Interface** Declares `execute()` and `undo()` that every command must implement. The invoker only ever sees this interface never the concrete commands or receivers.

**ConcreteCommand `CookMealCommand`, `PrepareDrinkCommand`** Each implements the Command interface and bridges the gap between the waiter and a specific station. Stores a reference to its receiver and delegates all real work to it.

**Receiver `Kitchen`, `Bar`, `DessertCounter`** The stations that do the actual work. They know how to cook, mix, and plate but have zero knowledge of commands or the waiter. Plain domain objects.

**Invoker `Waiter`** Triggers command execution. Does not know what any command does or which station handles it. Just calls `execute()` and maintains a history stack for undo.

---

## 3. How It Works

Here is the Command Pattern workflow step by step:

![image.png](../images/command/1778245809112-a73690db.png)

**Step 1: Client creates receivers and commands** The client creates the station objects `Kitchen`, `Bar`, `DessertCounter` and wraps each action in a command object, passing the appropriate receiver to each command.

**Step 2: Client configures the invoker** The client hands command objects to the `Waiter`. The waiter never knows which station handles what it just holds commands.

**Step 3: User triggers the invoker** When an order is placed, the waiter calls `execute()` on the command. It has no idea what happens next it just calls the interface method.

**Step 4: Command delegates to the receiver** The concrete command's `execute()` calls the right method on its receiver. `CookMealCommand` calls `kitchen.cookMeal()`. The receiver does the actual work.

**Step 5: Invoker records the command in history** After successful execution the waiter pushes the command onto a history stack for potential cancellation.

**Step 6: User triggers undo** The waiter pops the most recent command from the stack and calls `undo()`. The command tells the station to reverse the action.

---

## 4. Implementing Command Pattern

Let's refactor the restaurant system using the Command Pattern with full undo support.

---

##### Step 1: Define the Command Interface

**javascript**

```javascript
interface Command {
    void execute();
    void undo();
}
```

**python**

```python
from abc import ABC, abstractmethod


class Command(ABC):
    @abstractmethod
    def execute(self):
        pass

    @abstractmethod
    def undo(self):
        pass


if __name__ == "__main__":
    print("Command interface defined.")

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("Command interface defined.");
    }
}

interface Command {
    void execute();
    void undo();
}

```

**cpp**

```cpp
#include <iostream>
using namespace std;

class Command {
public:
    virtual void execute() = 0;
    virtual void undo() = 0;
    virtual ~Command() = default;
};

int main() {
    cout << "Command interface defined." << endl;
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
        Console.WriteLine("Command interface defined.");
    }
}

interface Command
{
    void Execute();
    void Undo();
}

```

**go**

```go
package main

import "fmt"

type Command interface {
	Execute()
	Undo()
}

func main() {
	fmt.Println("Command interface defined.")
}

```

##### Step 2: Define the Receivers

The actual stations that do the real work. They have zero knowledge of commands or the waiter.

**javascript**

```javascript
class Kitchen {
    public void cookMeal(String meal) {
        System.out.println("Kitchen: Cooking " + meal);
    }

    public void cancelMeal(String meal) {
        System.out.println("Kitchen: Cancelling " + meal);
    }
}

class Bar {
    public void prepareDrink(String drink) {
        System.out.println("Bar: Preparing " + drink);
    }

    public void cancelDrink(String drink) {
        System.out.println("Bar: Cancelling " + drink);
    }
}

class DessertCounter {
    public void prepareDessert(String item) {
        System.out.println("Dessert: Preparing " + item);
    }

    public void cancelDessert(String item) {
        System.out.println("Dessert: Cancelling " + item);
    }
}
```

**python**

```python
class Kitchen:
    def cook_meal(self, meal):
        print(f"Kitchen: Cooking {meal}")

    def cancel_meal(self, meal):
        print(f"Kitchen: Cancelling {meal}")


class Bar:
    def prepare_drink(self, drink):
        print(f"Bar: Preparing {drink}")

    def cancel_drink(self, drink):
        print(f"Bar: Cancelling {drink}")


class DessertCounter:
    def prepare_dessert(self, item):
        print(f"Dessert: Preparing {item}")

    def cancel_dessert(self, item):
        print(f"Dessert: Cancelling {item}")


if __name__ == "__main__":
    kitchen = Kitchen()
    kitchen.cook_meal("Pasta")
    kitchen.cancel_meal("Pasta")

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Kitchen kitchen = new Kitchen();
        kitchen.cookMeal("Pasta");
        kitchen.cancelMeal("Pasta");
    }
}

class Kitchen {
    public void cookMeal(String meal) {
        System.out.println("Kitchen: Cooking " + meal);
    }

    public void cancelMeal(String meal) {
        System.out.println("Kitchen: Cancelling " + meal);
    }
}

class Bar {
    public void prepareDrink(String drink) {
        System.out.println("Bar: Preparing " + drink);
    }

    public void cancelDrink(String drink) {
        System.out.println("Bar: Cancelling " + drink);
    }
}

class DessertCounter {
    public void prepareDessert(String item) {
        System.out.println("Dessert: Preparing " + item);
    }

    public void cancelDessert(String item) {
        System.out.println("Dessert: Cancelling " + item);
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Kitchen {
public:
    void cookMeal(const string& meal) { cout << "Kitchen: Cooking " << meal << endl; }
    void cancelMeal(const string& meal) { cout << "Kitchen: Cancelling " << meal << endl; }
};

class Bar {
public:
    void prepareDrink(const string& drink) { cout << "Bar: Preparing " << drink << endl; }
    void cancelDrink(const string& drink) { cout << "Bar: Cancelling " << drink << endl; }
};

class DessertCounter {
public:
    void prepareDessert(const string& item) { cout << "Dessert: Preparing " << item << endl; }
    void cancelDessert(const string& item) { cout << "Dessert: Cancelling " << item << endl; }
};

int main() {
    Kitchen kitchen;
    kitchen.cookMeal("Pasta");
    kitchen.cancelMeal("Pasta");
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
        Kitchen kitchen = new Kitchen();
        kitchen.CookMeal("Pasta");
        kitchen.CancelMeal("Pasta");
    }
}

class Kitchen
{
    public void CookMeal(string meal)
    {
        Console.WriteLine("Kitchen: Cooking " + meal);
    }

    public void CancelMeal(string meal)
    {
        Console.WriteLine("Kitchen: Cancelling " + meal);
    }
}

class Bar
{
    public void PrepareDrink(string drink)
    {
        Console.WriteLine("Bar: Preparing " + drink);
    }

    public void CancelDrink(string drink)
    {
        Console.WriteLine("Bar: Cancelling " + drink);
    }
}

class DessertCounter
{
    public void PrepareDessert(string item)
    {
        Console.WriteLine("Dessert: Preparing " + item);
    }

    public void CancelDessert(string item)
    {
        Console.WriteLine("Dessert: Cancelling " + item);
    }
}

```

**go**

```go
package main

import "fmt"

type Kitchen struct{}

func (k *Kitchen) CookMeal(meal string) {
	fmt.Println("Kitchen: Cooking " + meal)
}

func (k *Kitchen) CancelMeal(meal string) {
	fmt.Println("Kitchen: Cancelling " + meal)
}

type Bar struct{}

func (b *Bar) PrepareDrink(drink string) {
	fmt.Println("Bar: Preparing " + drink)
}

func (b *Bar) CancelDrink(drink string) {
	fmt.Println("Bar: Cancelling " + drink)
}

type DessertCounter struct{}

func (d *DessertCounter) PrepareDessert(item string) {
	fmt.Println("Dessert: Preparing " + item)
}

func (d *DessertCounter) CancelDessert(item string) {
	fmt.Println("Dessert: Cancelling " + item)
}

func main() {
	kitchen := &Kitchen{}
	kitchen.CookMeal("Pasta")
	kitchen.CancelMeal("Pasta")
}

```

##### Step 3: Implement Concrete Commands

Each command wraps one receiver action. For simple orders undo just calls the cancel method. Notice how the command handles all the reversal logic the waiter never needs to know any of this.

**javascript**

```javascript
class CookMealCommand implements Command {
    private final Kitchen kitchen;
    private final String meal;

    public CookMealCommand(Kitchen kitchen, String meal) {
        this.kitchen = kitchen;
        this.meal    = meal;
    }

    @Override
    public void execute() { kitchen.cookMeal(meal);   }

    @Override
    public void undo()    { kitchen.cancelMeal(meal); }
}

class PrepareDrinkCommand implements Command {
    private final Bar    bar;
    private final String drink;

    public PrepareDrinkCommand(Bar bar, String drink) {
        this.bar   = bar;
        this.drink = drink;
    }

    @Override
    public void execute() { bar.prepareDrink(drink); }

    @Override
    public void undo()    { bar.cancelDrink(drink);  }
}

class PrepareDessertCommand implements Command {
    private final DessertCounter dessert;
    private final String         item;

    public PrepareDessertCommand(DessertCounter dessert, String item) {
        this.dessert = dessert;
        this.item    = item;
    }

    @Override
    public void execute() { dessert.prepareDessert(item); }

    @Override
    public void undo()    { dessert.cancelDessert(item);  }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Command(ABC):
    @abstractmethod
    def execute(self):
        pass

    @abstractmethod
    def undo(self):
        pass


class Kitchen:
    def cook_meal(self, meal):
        print(f"Kitchen: Cooking {meal}")

    def cancel_meal(self, meal):
        print(f"Kitchen: Cancelling {meal}")


class Bar:
    def prepare_drink(self, drink):
        print(f"Bar: Preparing {drink}")

    def cancel_drink(self, drink):
        print(f"Bar: Cancelling {drink}")


class DessertCounter:
    def prepare_dessert(self, item):
        print(f"Dessert: Preparing {item}")

    def cancel_dessert(self, item):
        print(f"Dessert: Cancelling {item}")


class CookMealCommand(Command):
    def __init__(self, kitchen, meal):
        self.kitchen = kitchen
        self.meal = meal

    def execute(self):
        self.kitchen.cook_meal(self.meal)

    def undo(self):
        self.kitchen.cancel_meal(self.meal)


class PrepareDrinkCommand(Command):
    def __init__(self, bar, drink):
        self.bar = bar
        self.drink = drink

    def execute(self):
        self.bar.prepare_drink(self.drink)

    def undo(self):
        self.bar.cancel_drink(self.drink)


class PrepareDessertCommand(Command):
    def __init__(self, dessert, item):
        self.dessert = dessert
        self.item = item

    def execute(self):
        self.dessert.prepare_dessert(self.item)

    def undo(self):
        self.dessert.cancel_dessert(self.item)


if __name__ == "__main__":
    kitchen = Kitchen()
    cook_pasta = CookMealCommand(kitchen, "Pasta")
    cook_pasta.execute()
    cook_pasta.undo()

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Kitchen kitchen = new Kitchen();
        Command cookPasta = new CookMealCommand(kitchen, "Pasta");
        cookPasta.execute();
        cookPasta.undo();
    }
}

interface Command {
    void execute();
    void undo();
}

class Kitchen {
    public void cookMeal(String meal) {
        System.out.println("Kitchen: Cooking " + meal);
    }

    public void cancelMeal(String meal) {
        System.out.println("Kitchen: Cancelling " + meal);
    }
}

class Bar {
    public void prepareDrink(String drink) {
        System.out.println("Bar: Preparing " + drink);
    }

    public void cancelDrink(String drink) {
        System.out.println("Bar: Cancelling " + drink);
    }
}

class DessertCounter {
    public void prepareDessert(String item) {
        System.out.println("Dessert: Preparing " + item);
    }

    public void cancelDessert(String item) {
        System.out.println("Dessert: Cancelling " + item);
    }
}

class CookMealCommand implements Command {
    private final Kitchen kitchen;
    private final String meal;

    public CookMealCommand(Kitchen kitchen, String meal) {
        this.kitchen = kitchen;
        this.meal    = meal;
    }

    @Override
    public void execute() { kitchen.cookMeal(meal);   }

    @Override
    public void undo()    { kitchen.cancelMeal(meal); }
}

class PrepareDrinkCommand implements Command {
    private final Bar    bar;
    private final String drink;

    public PrepareDrinkCommand(Bar bar, String drink) {
        this.bar   = bar;
        this.drink = drink;
    }

    @Override
    public void execute() { bar.prepareDrink(drink); }

    @Override
    public void undo()    { bar.cancelDrink(drink);  }
}

class PrepareDessertCommand implements Command {
    private final DessertCounter dessert;
    private final String         item;

    public PrepareDessertCommand(DessertCounter dessert, String item) {
        this.dessert = dessert;
        this.item    = item;
    }

    @Override
    public void execute() { dessert.prepareDessert(item); }

    @Override
    public void undo()    { dessert.cancelDessert(item);  }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Command {
public:
    virtual void execute() = 0;
    virtual void undo() = 0;
    virtual ~Command() = default;
};

class Kitchen {
public:
    void cookMeal(const string& meal) { cout << "Kitchen: Cooking " << meal << endl; }
    void cancelMeal(const string& meal) { cout << "Kitchen: Cancelling " << meal << endl; }
};

class Bar {
public:
    void prepareDrink(const string& drink) { cout << "Bar: Preparing " << drink << endl; }
    void cancelDrink(const string& drink) { cout << "Bar: Cancelling " << drink << endl; }
};

class DessertCounter {
public:
    void prepareDessert(const string& item) { cout << "Dessert: Preparing " << item << endl; }
    void cancelDessert(const string& item) { cout << "Dessert: Cancelling " << item << endl; }
};

class CookMealCommand : public Command {
    Kitchen& kitchen;
    string meal;
public:
    CookMealCommand(Kitchen& kitchen, string meal) : kitchen(kitchen), meal(meal) {}

    void execute() override { kitchen.cookMeal(meal); }
    void undo() override { kitchen.cancelMeal(meal); }
};

class PrepareDrinkCommand : public Command {
    Bar& bar;
    string drink;
public:
    PrepareDrinkCommand(Bar& bar, string drink) : bar(bar), drink(drink) {}

    void execute() override { bar.prepareDrink(drink); }
    void undo() override { bar.cancelDrink(drink); }
};

class PrepareDessertCommand : public Command {
    DessertCounter& dessert;
    string item;
public:
    PrepareDessertCommand(DessertCounter& dessert, string item) : dessert(dessert), item(item) {}

    void execute() override { dessert.prepareDessert(item); }
    void undo() override { dessert.cancelDessert(item); }
};

int main() {
    Kitchen kitchen;
    CookMealCommand cookPasta(kitchen, "Pasta");
    cookPasta.execute();
    cookPasta.undo();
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
        Kitchen kitchen = new Kitchen();
        Command cookPasta = new CookMealCommand(kitchen, "Pasta");
        cookPasta.Execute();
        cookPasta.Undo();
    }
}

interface Command
{
    void Execute();
    void Undo();
}

class Kitchen
{
    public void CookMeal(string meal)
    {
        Console.WriteLine("Kitchen: Cooking " + meal);
    }

    public void CancelMeal(string meal)
    {
        Console.WriteLine("Kitchen: Cancelling " + meal);
    }
}

class Bar
{
    public void PrepareDrink(string drink)
    {
        Console.WriteLine("Bar: Preparing " + drink);
    }

    public void CancelDrink(string drink)
    {
        Console.WriteLine("Bar: Cancelling " + drink);
    }
}

class DessertCounter
{
    public void PrepareDessert(string item)
    {
        Console.WriteLine("Dessert: Preparing " + item);
    }

    public void CancelDessert(string item)
    {
        Console.WriteLine("Dessert: Cancelling " + item);
    }
}

class CookMealCommand : Command
{
    private readonly Kitchen kitchen;
    private readonly string meal;

    public CookMealCommand(Kitchen kitchen, string meal)
    {
        this.kitchen = kitchen;
        this.meal = meal;
    }

    public void Execute() { kitchen.CookMeal(meal); }

    public void Undo() { kitchen.CancelMeal(meal); }
}

class PrepareDrinkCommand : Command
{
    private readonly Bar bar;
    private readonly string drink;

    public PrepareDrinkCommand(Bar bar, string drink)
    {
        this.bar = bar;
        this.drink = drink;
    }

    public void Execute() { bar.PrepareDrink(drink); }

    public void Undo() { bar.CancelDrink(drink); }
}

class PrepareDessertCommand : Command
{
    private readonly DessertCounter dessert;
    private readonly string item;

    public PrepareDessertCommand(DessertCounter dessert, string item)
    {
        this.dessert = dessert;
        this.item = item;
    }

    public void Execute() { dessert.PrepareDessert(item); }

    public void Undo() { dessert.CancelDessert(item); }
}

```

**go**

```go
package main

import "fmt"

type Command interface {
	Execute()
	Undo()
}

type Kitchen struct{}

func (k *Kitchen) CookMeal(meal string) {
	fmt.Println("Kitchen: Cooking " + meal)
}

func (k *Kitchen) CancelMeal(meal string) {
	fmt.Println("Kitchen: Cancelling " + meal)
}

type Bar struct{}

func (b *Bar) PrepareDrink(drink string) {
	fmt.Println("Bar: Preparing " + drink)
}

func (b *Bar) CancelDrink(drink string) {
	fmt.Println("Bar: Cancelling " + drink)
}

type DessertCounter struct{}

func (d *DessertCounter) PrepareDessert(item string) {
	fmt.Println("Dessert: Preparing " + item)
}

func (d *DessertCounter) CancelDessert(item string) {
	fmt.Println("Dessert: Cancelling " + item)
}

type CookMealCommand struct {
	kitchen *Kitchen
	meal    string
}

func NewCookMealCommand(kitchen *Kitchen, meal string) *CookMealCommand {
	return &CookMealCommand{kitchen: kitchen, meal: meal}
}

func (c *CookMealCommand) Execute() { c.kitchen.CookMeal(c.meal) }

func (c *CookMealCommand) Undo() { c.kitchen.CancelMeal(c.meal) }

type PrepareDrinkCommand struct {
	bar   *Bar
	drink string
}

func NewPrepareDrinkCommand(bar *Bar, drink string) *PrepareDrinkCommand {
	return &PrepareDrinkCommand{bar: bar, drink: drink}
}

func (c *PrepareDrinkCommand) Execute() { c.bar.PrepareDrink(c.drink) }

func (c *PrepareDrinkCommand) Undo() { c.bar.CancelDrink(c.drink) }

type PrepareDessertCommand struct {
	dessert *DessertCounter
	item    string
}

func NewPrepareDessertCommand(dessert *DessertCounter, item string) *PrepareDessertCommand {
	return &PrepareDessertCommand{dessert: dessert, item: item}
}

func (c *PrepareDessertCommand) Execute() { c.dessert.PrepareDessert(c.item) }

func (c *PrepareDessertCommand) Undo() { c.dessert.CancelDessert(c.item) }

func main() {
	kitchen := &Kitchen{}
	var cookPasta Command = NewCookMealCommand(kitchen, "Pasta")
	cookPasta.Execute()
	cookPasta.Undo()
}

```

##### Step 4: Create the Invoker with Undo Support

The `Waiter` is the invoker. It accepts any command, executes it, and maintains a history stack for undo. It never knows what the commands do or which station they talk to.

**javascript**

```javascript
import java.util.Stack;

class Waiter {
    private final Stack<Command> history = new Stack<>();

    public void placeOrder(Command command) {
        command.execute();
        history.push(command);
    }

    public void undoLastOrder() {
        if (!history.isEmpty()) {
            Command last = history.pop();
            last.undo();
        } else {
            System.out.println("No orders to cancel.");
        }
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Command(ABC):
    @abstractmethod
    def execute(self):
        pass

    @abstractmethod
    def undo(self):
        pass


class Waiter:
    def __init__(self):
        self.history = []

    def place_order(self, command):
        command.execute()
        self.history.append(command)

    def undo_last_order(self):
        if self.history:
            last = self.history.pop()
            last.undo()
        else:
            print("No orders to cancel.")


if __name__ == "__main__":
    print("Waiter invoker defined.")
    waiter = Waiter()
    waiter.undo_last_order()

```

**java**

```java
import java.util.Stack;

public class Main {
    public static void main(String[] args) {
        System.out.println("Waiter invoker defined.");
        Waiter waiter = new Waiter();
        waiter.undoLastOrder();
    }
}

interface Command {
    void execute();
    void undo();
}

class Waiter {
    private final Stack<Command> history = new Stack<>();

    public void placeOrder(Command command) {
        command.execute();
        history.push(command);
    }

    public void undoLastOrder() {
        if (!history.isEmpty()) {
            Command last = history.pop();
            last.undo();
        } else {
            System.out.println("No orders to cancel.");
        }
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

class Command {
public:
    virtual void execute() = 0;
    virtual void undo() = 0;
    virtual ~Command() = default;
};

class Waiter {
    vector<Command*> history;
public:
    void placeOrder(Command* command) {
        command->execute();
        history.push_back(command);
    }

    void undoLastOrder() {
        if (!history.empty()) {
            Command* last = history.back();
            history.pop_back();
            last->undo();
        } else {
            cout << "No orders to cancel." << endl;
        }
    }
};

int main() {
    cout << "Waiter invoker defined." << endl;
    Waiter waiter;
    waiter.undoLastOrder();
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
        Console.WriteLine("Waiter invoker defined.");
        Waiter waiter = new Waiter();
        waiter.UndoLastOrder();
    }
}

interface Command
{
    void Execute();
    void Undo();
}

class Waiter
{
    private readonly Stack<Command> history = new Stack<Command>();

    public void PlaceOrder(Command command)
    {
        command.Execute();
        history.Push(command);
    }

    public void UndoLastOrder()
    {
        if (history.Count > 0)
        {
            Command last = history.Pop();
            last.Undo();
        }
        else
        {
            Console.WriteLine("No orders to cancel.");
        }
    }
}

```

**go**

```go
package main

import "fmt"

type Command interface {
	Execute()
	Undo()
}

type Waiter struct {
	history []Command
}

func (w *Waiter) PlaceOrder(command Command) {
	command.Execute()
	w.history = append(w.history, command)
}

func (w *Waiter) UndoLastOrder() {
	if len(w.history) > 0 {
		last := w.history[len(w.history)-1]
		w.history = w.history[:len(w.history)-1]
		last.Undo()
	} else {
		fmt.Println("No orders to cancel.")
	}
}

func main() {
	fmt.Println("Waiter invoker defined.")
	waiter := &Waiter{}
	waiter.UndoLastOrder()
}

```

The `Waiter` is clean and focused. It does not import `Kitchen`, `Bar`, or `DessertCounter`. It only depends on the `Command` interface. Adding a hundred new stations does not require changing a single line here.

---

##### Step 5: Client Code

**javascript**

```javascript
public class Main {
    public static void main(String[] args) {
        Kitchen        kitchen = new Kitchen();
        Bar            bar     = new Bar();
        DessertCounter dessert = new DessertCounter();

        Command cookPasta  = new CookMealCommand(kitchen, "Pasta");
        Command makeJuice  = new PrepareDrinkCommand(bar, "Orange Juice");
        Command serveCake  = new PrepareDessertCommand(dessert, "Chocolate Cake");

        Waiter waiter = new Waiter();

        System.out.println("--- Placing Orders ---");
        waiter.placeOrder(cookPasta);
        waiter.placeOrder(makeJuice);
        waiter.placeOrder(serveCake);

        System.out.println("\n--- Cancelling Orders ---");
        waiter.undoLastOrder();
        waiter.undoLastOrder();
        waiter.undoLastOrder();
        waiter.undoLastOrder();
    }
}
```

**python**

```python
from abc import ABC, abstractmethod


class Command(ABC):
    @abstractmethod
    def execute(self):
        pass

    @abstractmethod
    def undo(self):
        pass


class Kitchen:
    def cook_meal(self, meal):
        print(f"Kitchen: Cooking {meal}")

    def cancel_meal(self, meal):
        print(f"Kitchen: Cancelling {meal}")


class Bar:
    def prepare_drink(self, drink):
        print(f"Bar: Preparing {drink}")

    def cancel_drink(self, drink):
        print(f"Bar: Cancelling {drink}")


class DessertCounter:
    def prepare_dessert(self, item):
        print(f"Dessert: Preparing {item}")

    def cancel_dessert(self, item):
        print(f"Dessert: Cancelling {item}")


class CookMealCommand(Command):
    def __init__(self, kitchen, meal):
        self.kitchen = kitchen
        self.meal = meal

    def execute(self):
        self.kitchen.cook_meal(self.meal)

    def undo(self):
        self.kitchen.cancel_meal(self.meal)


class PrepareDrinkCommand(Command):
    def __init__(self, bar, drink):
        self.bar = bar
        self.drink = drink

    def execute(self):
        self.bar.prepare_drink(self.drink)

    def undo(self):
        self.bar.cancel_drink(self.drink)


class PrepareDessertCommand(Command):
    def __init__(self, dessert, item):
        self.dessert = dessert
        self.item = item

    def execute(self):
        self.dessert.prepare_dessert(self.item)

    def undo(self):
        self.dessert.cancel_dessert(self.item)


class Waiter:
    def __init__(self):
        self.history = []

    def place_order(self, command):
        command.execute()
        self.history.append(command)

    def undo_last_order(self):
        if self.history:
            last = self.history.pop()
            last.undo()
        else:
            print("No orders to cancel.")


if __name__ == "__main__":
    kitchen = Kitchen()
    bar = Bar()
    dessert = DessertCounter()

    cook_pasta = CookMealCommand(kitchen, "Pasta")
    make_juice = PrepareDrinkCommand(bar, "Orange Juice")
    serve_cake = PrepareDessertCommand(dessert, "Chocolate Cake")

    waiter = Waiter()

    print("--- Placing Orders ---")
    waiter.place_order(cook_pasta)
    waiter.place_order(make_juice)
    waiter.place_order(serve_cake)

    print("\n--- Cancelling Orders ---")
    waiter.undo_last_order()
    waiter.undo_last_order()
    waiter.undo_last_order()
    waiter.undo_last_order()

```

**java**

```java
import java.util.Stack;

public class Main {
    public static void main(String[] args) {
        Kitchen        kitchen = new Kitchen();
        Bar            bar     = new Bar();
        DessertCounter dessert = new DessertCounter();

        Command cookPasta  = new CookMealCommand(kitchen, "Pasta");
        Command makeJuice  = new PrepareDrinkCommand(bar, "Orange Juice");
        Command serveCake  = new PrepareDessertCommand(dessert, "Chocolate Cake");

        Waiter waiter = new Waiter();

        System.out.println("--- Placing Orders ---");
        waiter.placeOrder(cookPasta);
        waiter.placeOrder(makeJuice);
        waiter.placeOrder(serveCake);

        System.out.println("\n--- Cancelling Orders ---");
        waiter.undoLastOrder();
        waiter.undoLastOrder();
        waiter.undoLastOrder();
        waiter.undoLastOrder();
    }
}

interface Command {
    void execute();
    void undo();
}

class Kitchen {
    public void cookMeal(String meal) {
        System.out.println("Kitchen: Cooking " + meal);
    }

    public void cancelMeal(String meal) {
        System.out.println("Kitchen: Cancelling " + meal);
    }
}

class Bar {
    public void prepareDrink(String drink) {
        System.out.println("Bar: Preparing " + drink);
    }

    public void cancelDrink(String drink) {
        System.out.println("Bar: Cancelling " + drink);
    }
}

class DessertCounter {
    public void prepareDessert(String item) {
        System.out.println("Dessert: Preparing " + item);
    }

    public void cancelDessert(String item) {
        System.out.println("Dessert: Cancelling " + item);
    }
}

class CookMealCommand implements Command {
    private final Kitchen kitchen;
    private final String meal;

    public CookMealCommand(Kitchen kitchen, String meal) {
        this.kitchen = kitchen;
        this.meal    = meal;
    }

    @Override
    public void execute() { kitchen.cookMeal(meal);   }

    @Override
    public void undo()    { kitchen.cancelMeal(meal); }
}

class PrepareDrinkCommand implements Command {
    private final Bar    bar;
    private final String drink;

    public PrepareDrinkCommand(Bar bar, String drink) {
        this.bar   = bar;
        this.drink = drink;
    }

    @Override
    public void execute() { bar.prepareDrink(drink); }

    @Override
    public void undo()    { bar.cancelDrink(drink);  }
}

class PrepareDessertCommand implements Command {
    private final DessertCounter dessert;
    private final String         item;

    public PrepareDessertCommand(DessertCounter dessert, String item) {
        this.dessert = dessert;
        this.item    = item;
    }

    @Override
    public void execute() { dessert.prepareDessert(item); }

    @Override
    public void undo()    { dessert.cancelDessert(item);  }
}

class Waiter {
    private final Stack<Command> history = new Stack<>();

    public void placeOrder(Command command) {
        command.execute();
        history.push(command);
    }

    public void undoLastOrder() {
        if (!history.isEmpty()) {
            Command last = history.pop();
            last.undo();
        } else {
            System.out.println("No orders to cancel.");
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

class Command {
public:
    virtual void execute() = 0;
    virtual void undo() = 0;
    virtual ~Command() = default;
};

class Kitchen {
public:
    void cookMeal(const string& meal) { cout << "Kitchen: Cooking " << meal << endl; }
    void cancelMeal(const string& meal) { cout << "Kitchen: Cancelling " << meal << endl; }
};

class Bar {
public:
    void prepareDrink(const string& drink) { cout << "Bar: Preparing " << drink << endl; }
    void cancelDrink(const string& drink) { cout << "Bar: Cancelling " << drink << endl; }
};

class DessertCounter {
public:
    void prepareDessert(const string& item) { cout << "Dessert: Preparing " << item << endl; }
    void cancelDessert(const string& item) { cout << "Dessert: Cancelling " << item << endl; }
};

class CookMealCommand : public Command {
    Kitchen& kitchen;
    string meal;
public:
    CookMealCommand(Kitchen& kitchen, string meal) : kitchen(kitchen), meal(meal) {}

    void execute() override { kitchen.cookMeal(meal); }
    void undo() override { kitchen.cancelMeal(meal); }
};

class PrepareDrinkCommand : public Command {
    Bar& bar;
    string drink;
public:
    PrepareDrinkCommand(Bar& bar, string drink) : bar(bar), drink(drink) {}

    void execute() override { bar.prepareDrink(drink); }
    void undo() override { bar.cancelDrink(drink); }
};

class PrepareDessertCommand : public Command {
    DessertCounter& dessert;
    string item;
public:
    PrepareDessertCommand(DessertCounter& dessert, string item) : dessert(dessert), item(item) {}

    void execute() override { dessert.prepareDessert(item); }
    void undo() override { dessert.cancelDessert(item); }
};

class Waiter {
    vector<Command*> history;
public:
    void placeOrder(Command* command) {
        command->execute();
        history.push_back(command);
    }

    void undoLastOrder() {
        if (!history.empty()) {
            Command* last = history.back();
            history.pop_back();
            last->undo();
        } else {
            cout << "No orders to cancel." << endl;
        }
    }
};

int main() {
    Kitchen kitchen;
    Bar bar;
    DessertCounter dessert;

    CookMealCommand cookPasta(kitchen, "Pasta");
    PrepareDrinkCommand makeJuice(bar, "Orange Juice");
    PrepareDessertCommand serveCake(dessert, "Chocolate Cake");

    Waiter waiter;

    cout << "--- Placing Orders ---" << endl;
    waiter.placeOrder(&cookPasta);
    waiter.placeOrder(&makeJuice);
    waiter.placeOrder(&serveCake);

    cout << endl << "--- Cancelling Orders ---" << endl;
    waiter.undoLastOrder();
    waiter.undoLastOrder();
    waiter.undoLastOrder();
    waiter.undoLastOrder();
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
        Kitchen kitchen = new Kitchen();
        Bar bar = new Bar();
        DessertCounter dessert = new DessertCounter();

        Command cookPasta = new CookMealCommand(kitchen, "Pasta");
        Command makeJuice = new PrepareDrinkCommand(bar, "Orange Juice");
        Command serveCake = new PrepareDessertCommand(dessert, "Chocolate Cake");

        Waiter waiter = new Waiter();

        Console.WriteLine("--- Placing Orders ---");
        waiter.PlaceOrder(cookPasta);
        waiter.PlaceOrder(makeJuice);
        waiter.PlaceOrder(serveCake);

        Console.WriteLine("\n--- Cancelling Orders ---");
        waiter.UndoLastOrder();
        waiter.UndoLastOrder();
        waiter.UndoLastOrder();
        waiter.UndoLastOrder();
    }
}

interface Command
{
    void Execute();
    void Undo();
}

class Kitchen
{
    public void CookMeal(string meal)
    {
        Console.WriteLine("Kitchen: Cooking " + meal);
    }

    public void CancelMeal(string meal)
    {
        Console.WriteLine("Kitchen: Cancelling " + meal);
    }
}

class Bar
{
    public void PrepareDrink(string drink)
    {
        Console.WriteLine("Bar: Preparing " + drink);
    }

    public void CancelDrink(string drink)
    {
        Console.WriteLine("Bar: Cancelling " + drink);
    }
}

class DessertCounter
{
    public void PrepareDessert(string item)
    {
        Console.WriteLine("Dessert: Preparing " + item);
    }

    public void CancelDessert(string item)
    {
        Console.WriteLine("Dessert: Cancelling " + item);
    }
}

class CookMealCommand : Command
{
    private readonly Kitchen kitchen;
    private readonly string meal;

    public CookMealCommand(Kitchen kitchen, string meal)
    {
        this.kitchen = kitchen;
        this.meal = meal;
    }

    public void Execute() { kitchen.CookMeal(meal); }

    public void Undo() { kitchen.CancelMeal(meal); }
}

class PrepareDrinkCommand : Command
{
    private readonly Bar bar;
    private readonly string drink;

    public PrepareDrinkCommand(Bar bar, string drink)
    {
        this.bar = bar;
        this.drink = drink;
    }

    public void Execute() { bar.PrepareDrink(drink); }

    public void Undo() { bar.CancelDrink(drink); }
}

class PrepareDessertCommand : Command
{
    private readonly DessertCounter dessert;
    private readonly string item;

    public PrepareDessertCommand(DessertCounter dessert, string item)
    {
        this.dessert = dessert;
        this.item = item;
    }

    public void Execute() { dessert.PrepareDessert(item); }

    public void Undo() { dessert.CancelDessert(item); }
}

class Waiter
{
    private readonly Stack<Command> history = new Stack<Command>();

    public void PlaceOrder(Command command)
    {
        command.Execute();
        history.Push(command);
    }

    public void UndoLastOrder()
    {
        if (history.Count > 0)
        {
            Command last = history.Pop();
            last.Undo();
        }
        else
        {
            Console.WriteLine("No orders to cancel.");
        }
    }
}

```

**go**

```go
package main

import "fmt"

type Command interface {
	Execute()
	Undo()
}

type Kitchen struct{}

func (k *Kitchen) CookMeal(meal string) {
	fmt.Println("Kitchen: Cooking " + meal)
}

func (k *Kitchen) CancelMeal(meal string) {
	fmt.Println("Kitchen: Cancelling " + meal)
}

type Bar struct{}

func (b *Bar) PrepareDrink(drink string) {
	fmt.Println("Bar: Preparing " + drink)
}

func (b *Bar) CancelDrink(drink string) {
	fmt.Println("Bar: Cancelling " + drink)
}

type DessertCounter struct{}

func (d *DessertCounter) PrepareDessert(item string) {
	fmt.Println("Dessert: Preparing " + item)
}

func (d *DessertCounter) CancelDessert(item string) {
	fmt.Println("Dessert: Cancelling " + item)
}

type CookMealCommand struct {
	kitchen *Kitchen
	meal    string
}

func NewCookMealCommand(kitchen *Kitchen, meal string) *CookMealCommand {
	return &CookMealCommand{kitchen: kitchen, meal: meal}
}

func (c *CookMealCommand) Execute() { c.kitchen.CookMeal(c.meal) }

func (c *CookMealCommand) Undo() { c.kitchen.CancelMeal(c.meal) }

type PrepareDrinkCommand struct {
	bar   *Bar
	drink string
}

func NewPrepareDrinkCommand(bar *Bar, drink string) *PrepareDrinkCommand {
	return &PrepareDrinkCommand{bar: bar, drink: drink}
}

func (c *PrepareDrinkCommand) Execute() { c.bar.PrepareDrink(c.drink) }

func (c *PrepareDrinkCommand) Undo() { c.bar.CancelDrink(c.drink) }

type PrepareDessertCommand struct {
	dessert *DessertCounter
	item    string
}

func NewPrepareDessertCommand(dessert *DessertCounter, item string) *PrepareDessertCommand {
	return &PrepareDessertCommand{dessert: dessert, item: item}
}

func (c *PrepareDessertCommand) Execute() { c.dessert.PrepareDessert(c.item) }

func (c *PrepareDessertCommand) Undo() { c.dessert.CancelDessert(c.item) }

type Waiter struct {
	history []Command
}

func (w *Waiter) PlaceOrder(command Command) {
	command.Execute()
	w.history = append(w.history, command)
}

func (w *Waiter) UndoLastOrder() {
	if len(w.history) > 0 {
		last := w.history[len(w.history)-1]
		w.history = w.history[:len(w.history)-1]
		last.Undo()
	} else {
		fmt.Println("No orders to cancel.")
	}
}

func main() {
	kitchen := &Kitchen{}
	bar := &Bar{}
	dessert := &DessertCounter{}

	var cookPasta Command = NewCookMealCommand(kitchen, "Pasta")
	var makeJuice Command = NewPrepareDrinkCommand(bar, "Orange Juice")
	var serveCake Command = NewPrepareDessertCommand(dessert, "Chocolate Cake")

	waiter := &Waiter{}

	fmt.Println("--- Placing Orders ---")
	waiter.PlaceOrder(cookPasta)
	waiter.PlaceOrder(makeJuice)
	waiter.PlaceOrder(serveCake)

	fmt.Println("\n--- Cancelling Orders ---")
	waiter.UndoLastOrder()
	waiter.UndoLastOrder()
	waiter.UndoLastOrder()
	waiter.UndoLastOrder()
}

```

**Output**

**java**

```java
--- Placing Orders ---
Kitchen: Cooking Pasta
Bar: Preparing Orange Juice
Dessert: Preparing Chocolate Cake

--- Cancelling Orders ---
Dessert: Cancelling Chocolate Cake
Bar: Cancelling Orange Juice
Kitchen: Cancelling Pasta
No orders to cancel.
```

The undo sequence reverses orders in exact opposite order. Cake cancelled first, then juice, then pasta. The fourth undo correctly reports nothing left to cancel.

---

### What We Achieved

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245809678-81bf254c.jpg

---

## 5. Practical Example: Shopping Cart with Undo/Redo

Let's apply the Command Pattern to a shopping cart. The cart supports adding items, removing items, and applying discounts. All operations are undoable and redoable using a two-stack approach.

---

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-images/1778245809848-9bacecaa.png

#### 

#### Implementation

**javascript**

```javascript
import java.util.HashMap;
import java.util.Map;
import java.util.Stack;

// Receiver
class ShoppingCart {
    private final Map<String, Double> items = new HashMap<>();
    private double total = 0;

    public void addItem(String item, double price) {
        items.put(item, price);
        total += price;
        System.out.println("Cart: Added " + item + " ($" + price + ")");
    }

    public void removeItem(String item) {
        if (items.containsKey(item)) {
            total -= items.get(item);
            items.remove(item);
            System.out.println("Cart: Removed " + item);
        }
    }

    public void applyDiscount(double percent) {
        double discount = total * (percent / 100);
        total -= discount;
        System.out.println("Cart: Applied " + percent + "% discount. Saved $" + discount);
    }

    public void reverseDiscount(double percent) {
        total = total / (1 - percent / 100);
        System.out.println("Cart: Reversed " + percent + "% discount.");
    }

    public double getTotal()  { return Math.round(total * 100.0) / 100.0; }

    public void printCart() {
        System.out.println("Cart Contents: " + items);
        System.out.println("Total: $" + getTotal());
    }
}

// Command Interface
interface CartCommand {
    void execute();
    void undo();
}

// Concrete Commands
class AddItemCommand implements CartCommand {
    private final ShoppingCart cart;
    private final String item;
    private final double price;

    public AddItemCommand(ShoppingCart cart, String item, double price) {
        this.cart  = cart;
        this.item  = item;
        this.price = price;
    }

    @Override
    public void execute() { cart.addItem(item, price);  }

    @Override
    public void undo()    { cart.removeItem(item);      }
}

class RemoveItemCommand implements CartCommand {
    private final ShoppingCart cart;
    private final String item;
    private final double price;

    public RemoveItemCommand(ShoppingCart cart, String item, double price) {
        this.cart  = cart;
        this.item  = item;
        this.price = price;
    }

    @Override
    public void execute() { cart.removeItem(item);      }

    @Override
    public void undo()    { cart.addItem(item, price);  }
}

class ApplyDiscountCommand implements CartCommand {
    private final ShoppingCart cart;
    private final double percent;

    public ApplyDiscountCommand(ShoppingCart cart, double percent) {
        this.cart    = cart;
        this.percent = percent;
    }

    @Override
    public void execute() { cart.applyDiscount(percent);        }

    @Override
    public void undo()    { cart.reverseDiscount(percent);      }
}

// Invoker
class CartInvoker {
    private final Stack<CartCommand> undoStack = new Stack<>();
    private final Stack<CartCommand> redoStack = new Stack<>();

    public void execute(CartCommand command) {
        command.execute();
        undoStack.push(command);
        redoStack.clear();
    }

    public void undo() {
        if (!undoStack.isEmpty()) {
            CartCommand command = undoStack.pop();
            command.undo();
            redoStack.push(command);
        } else {
            System.out.println("Nothing to undo.");
        }
    }

    public void redo() {
        if (!redoStack.isEmpty()) {
            CartCommand command = redoStack.pop();
            command.execute();
            undoStack.push(command);
        } else {
            System.out.println("Nothing to redo.");
        }
    }
}

// Client
public class Main {
    public static void main(String[] args) {
        ShoppingCart cart    = new ShoppingCart();
        CartInvoker  invoker = new CartInvoker();

        System.out.println("--- Adding Items ---");
        invoker.execute(new AddItemCommand(cart, "Laptop",  999.99));
        invoker.execute(new AddItemCommand(cart, "Mouse",    29.99));
        invoker.execute(new AddItemCommand(cart, "Keyboard", 79.99));
        cart.printCart();

        System.out.println("\n--- Applying Discount ---");
        invoker.execute(new ApplyDiscountCommand(cart, 10));
        cart.printCart();

        System.out.println("\n--- Undo Discount ---");
        invoker.undo();
        cart.printCart();

        System.out.println("\n--- Undo Add Keyboard ---");
        invoker.undo();
        cart.printCart();

        System.out.println("\n--- Redo Add Keyboard ---");
        invoker.redo();
        cart.printCart();

        System.out.println("\n--- Remove Item ---");
        invoker.execute(new RemoveItemCommand(cart, "Mouse", 29.99));
        cart.printCart();

        System.out.println("\n--- Undo Remove ---");
        invoker.undo();
        cart.printCart();

        System.out.println("\n--- Redo clears after new action ---");
        invoker.redo();
        System.out.println("Nothing to redo.");
    }
}
```

**python**

```python
import math
from abc import ABC, abstractmethod


def fmt(value):
    return repr(float(value))


# Receiver
class ShoppingCart:
    def __init__(self):
        self.items = {}
        self.total = 0

    def add_item(self, item, price):
        self.items[item] = price
        self.total += price
        print(f"Cart: Added {item} (${fmt(price)})")

    def remove_item(self, item):
        if item in self.items:
            self.total -= self.items[item]
            del self.items[item]
            print(f"Cart: Removed {item}")

    def apply_discount(self, percent):
        discount = self.total * (percent / 100)
        self.total -= discount
        print(f"Cart: Applied {fmt(percent)}% discount. Saved ${fmt(discount)}")

    def reverse_discount(self, percent):
        self.total = self.total / (1 - percent / 100)
        print(f"Cart: Reversed {fmt(percent)}% discount.")

    def get_total(self):
        return math.floor(self.total * 100.0 + 0.5) / 100.0

    def print_cart(self):
        contents = ", ".join(f"{item}={fmt(price)}" for item, price in self.items.items())
        print("Cart Contents: {" + contents + "}")
        print(f"Total: ${fmt(self.get_total())}")


# Command Interface
class CartCommand(ABC):
    @abstractmethod
    def execute(self):
        pass

    @abstractmethod
    def undo(self):
        pass


# Concrete Commands
class AddItemCommand(CartCommand):
    def __init__(self, cart, item, price):
        self.cart = cart
        self.item = item
        self.price = price

    def execute(self):
        self.cart.add_item(self.item, self.price)

    def undo(self):
        self.cart.remove_item(self.item)


class RemoveItemCommand(CartCommand):
    def __init__(self, cart, item, price):
        self.cart = cart
        self.item = item
        self.price = price

    def execute(self):
        self.cart.remove_item(self.item)

    def undo(self):
        self.cart.add_item(self.item, self.price)


class ApplyDiscountCommand(CartCommand):
    def __init__(self, cart, percent):
        self.cart = cart
        self.percent = percent

    def execute(self):
        self.cart.apply_discount(self.percent)

    def undo(self):
        self.cart.reverse_discount(self.percent)


# Invoker
class CartInvoker:
    def __init__(self):
        self.undo_stack = []
        self.redo_stack = []

    def execute(self, command):
        command.execute()
        self.undo_stack.append(command)
        self.redo_stack.clear()

    def undo(self):
        if self.undo_stack:
            command = self.undo_stack.pop()
            command.undo()
            self.redo_stack.append(command)
        else:
            print("Nothing to undo.")

    def redo(self):
        if self.redo_stack:
            command = self.redo_stack.pop()
            command.execute()
            self.undo_stack.append(command)
        else:
            print("Nothing to redo.")


# Client
if __name__ == "__main__":
    cart = ShoppingCart()
    invoker = CartInvoker()

    print("--- Adding Items ---")
    invoker.execute(AddItemCommand(cart, "Laptop", 999.99))
    invoker.execute(AddItemCommand(cart, "Mouse", 29.99))
    invoker.execute(AddItemCommand(cart, "Keyboard", 79.99))
    cart.print_cart()

    print("\n--- Applying Discount ---")
    invoker.execute(ApplyDiscountCommand(cart, 10))
    cart.print_cart()

    print("\n--- Undo Discount ---")
    invoker.undo()
    cart.print_cart()

    print("\n--- Undo Add Keyboard ---")
    invoker.undo()
    cart.print_cart()

    print("\n--- Redo Add Keyboard ---")
    invoker.redo()
    cart.print_cart()

    print("\n--- Remove Item ---")
    invoker.execute(RemoveItemCommand(cart, "Mouse", 29.99))
    cart.print_cart()

    print("\n--- Undo Remove ---")
    invoker.undo()
    cart.print_cart()

    print("\n--- Redo clears after new action ---")
    invoker.execute(AddItemCommand(cart, "Monitor", 199.99))
    invoker.redo()

```

**java**

```java
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Stack;

// Client
public class Main {
    public static void main(String[] args) {
        ShoppingCart cart    = new ShoppingCart();
        CartInvoker  invoker = new CartInvoker();

        System.out.println("--- Adding Items ---");
        invoker.execute(new AddItemCommand(cart, "Laptop",  999.99));
        invoker.execute(new AddItemCommand(cart, "Mouse",    29.99));
        invoker.execute(new AddItemCommand(cart, "Keyboard", 79.99));
        cart.printCart();

        System.out.println("\n--- Applying Discount ---");
        invoker.execute(new ApplyDiscountCommand(cart, 10));
        cart.printCart();

        System.out.println("\n--- Undo Discount ---");
        invoker.undo();
        cart.printCart();

        System.out.println("\n--- Undo Add Keyboard ---");
        invoker.undo();
        cart.printCart();

        System.out.println("\n--- Redo Add Keyboard ---");
        invoker.redo();
        cart.printCart();

        System.out.println("\n--- Remove Item ---");
        invoker.execute(new RemoveItemCommand(cart, "Mouse", 29.99));
        cart.printCart();

        System.out.println("\n--- Undo Remove ---");
        invoker.undo();
        cart.printCart();

        System.out.println("\n--- Redo clears after new action ---");
        invoker.execute(new AddItemCommand(cart, "Monitor", 199.99));
        invoker.redo();
    }
}

// Receiver
class ShoppingCart {
    private final Map<String, Double> items = new LinkedHashMap<>();
    private double total = 0;

    public void addItem(String item, double price) {
        items.put(item, price);
        total += price;
        System.out.println("Cart: Added " + item + " ($" + price + ")");
    }

    public void removeItem(String item) {
        if (items.containsKey(item)) {
            total -= items.get(item);
            items.remove(item);
            System.out.println("Cart: Removed " + item);
        }
    }

    public void applyDiscount(double percent) {
        double discount = total * (percent / 100);
        total -= discount;
        System.out.println("Cart: Applied " + percent + "% discount. Saved $" + discount);
    }

    public void reverseDiscount(double percent) {
        total = total / (1 - percent / 100);
        System.out.println("Cart: Reversed " + percent + "% discount.");
    }

    public double getTotal()  { return Math.round(total * 100.0) / 100.0; }

    public void printCart() {
        System.out.println("Cart Contents: " + items);
        System.out.println("Total: $" + getTotal());
    }
}

// Command Interface
interface CartCommand {
    void execute();
    void undo();
}

// Concrete Commands
class AddItemCommand implements CartCommand {
    private final ShoppingCart cart;
    private final String item;
    private final double price;

    public AddItemCommand(ShoppingCart cart, String item, double price) {
        this.cart  = cart;
        this.item  = item;
        this.price = price;
    }

    @Override
    public void execute() { cart.addItem(item, price);  }

    @Override
    public void undo()    { cart.removeItem(item);      }
}

class RemoveItemCommand implements CartCommand {
    private final ShoppingCart cart;
    private final String item;
    private final double price;

    public RemoveItemCommand(ShoppingCart cart, String item, double price) {
        this.cart  = cart;
        this.item  = item;
        this.price = price;
    }

    @Override
    public void execute() { cart.removeItem(item);      }

    @Override
    public void undo()    { cart.addItem(item, price);  }
}

class ApplyDiscountCommand implements CartCommand {
    private final ShoppingCart cart;
    private final double percent;

    public ApplyDiscountCommand(ShoppingCart cart, double percent) {
        this.cart    = cart;
        this.percent = percent;
    }

    @Override
    public void execute() { cart.applyDiscount(percent);        }

    @Override
    public void undo()    { cart.reverseDiscount(percent);      }
}

// Invoker
class CartInvoker {
    private final Stack<CartCommand> undoStack = new Stack<>();
    private final Stack<CartCommand> redoStack = new Stack<>();

    public void execute(CartCommand command) {
        command.execute();
        undoStack.push(command);
        redoStack.clear();
    }

    public void undo() {
        if (!undoStack.isEmpty()) {
            CartCommand command = undoStack.pop();
            command.undo();
            redoStack.push(command);
        } else {
            System.out.println("Nothing to undo.");
        }
    }

    public void redo() {
        if (!redoStack.isEmpty()) {
            CartCommand command = redoStack.pop();
            command.execute();
            undoStack.push(command);
        } else {
            System.out.println("Nothing to redo.");
        }
    }
}

```

**cpp**

```cpp
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <iostream>
#include <string>
#include <utility>
#include <vector>
using namespace std;

string fmt(double value) {
    char buf[64];
    for (int decimals = 0; decimals <= 17; decimals++) {
        snprintf(buf, sizeof(buf), "%.*f", decimals, value);
        if (strtod(buf, nullptr) == value) break;
    }
    string text = buf;
    if (text.find('.') == string::npos) text += ".0";
    return text;
}

// Receiver
class ShoppingCart {
    vector<pair<string, double>> items;
    double total = 0;

    int find(const string& item) {
        for (size_t i = 0; i < items.size(); i++) {
            if (items[i].first == item) return (int)i;
        }
        return -1;
    }
public:
    void addItem(const string& item, double price) {
        int index = find(item);
        if (index >= 0) items[index].second = price;
        else items.push_back({item, price});
        total += price;
        cout << "Cart: Added " << item << " ($" << fmt(price) << ")" << endl;
    }

    void removeItem(const string& item) {
        int index = find(item);
        if (index >= 0) {
            total -= items[index].second;
            items.erase(items.begin() + index);
            cout << "Cart: Removed " << item << endl;
        }
    }

    void applyDiscount(double percent) {
        double discount = total * (percent / 100);
        total -= discount;
        cout << "Cart: Applied " << fmt(percent) << "% discount. Saved $" << fmt(discount) << endl;
    }

    void reverseDiscount(double percent) {
        total = total / (1 - percent / 100);
        cout << "Cart: Reversed " << fmt(percent) << "% discount." << endl;
    }

    double getTotal() { return floor(total * 100.0 + 0.5) / 100.0; }

    void printCart() {
        cout << "Cart Contents: {";
        bool first = true;
        for (auto& [item, price] : items) {
            if (!first) cout << ", ";
            cout << item << "=" << fmt(price);
            first = false;
        }
        cout << "}" << endl;
        cout << "Total: $" << fmt(getTotal()) << endl;
    }
};

// Command Interface
class CartCommand {
public:
    virtual void execute() = 0;
    virtual void undo() = 0;
    virtual ~CartCommand() = default;
};

// Concrete Commands
class AddItemCommand : public CartCommand {
    ShoppingCart& cart;
    string item;
    double price;
public:
    AddItemCommand(ShoppingCart& cart, string item, double price) : cart(cart), item(item), price(price) {}

    void execute() override { cart.addItem(item, price); }
    void undo() override { cart.removeItem(item); }
};

class RemoveItemCommand : public CartCommand {
    ShoppingCart& cart;
    string item;
    double price;
public:
    RemoveItemCommand(ShoppingCart& cart, string item, double price) : cart(cart), item(item), price(price) {}

    void execute() override { cart.removeItem(item); }
    void undo() override { cart.addItem(item, price); }
};

class ApplyDiscountCommand : public CartCommand {
    ShoppingCart& cart;
    double percent;
public:
    ApplyDiscountCommand(ShoppingCart& cart, double percent) : cart(cart), percent(percent) {}

    void execute() override { cart.applyDiscount(percent); }
    void undo() override { cart.reverseDiscount(percent); }
};

// Invoker
class CartInvoker {
    vector<CartCommand*> undoStack;
    vector<CartCommand*> redoStack;
public:
    void execute(CartCommand* command) {
        command->execute();
        undoStack.push_back(command);
        redoStack.clear();
    }

    void undo() {
        if (!undoStack.empty()) {
            CartCommand* command = undoStack.back();
            undoStack.pop_back();
            command->undo();
            redoStack.push_back(command);
        } else {
            cout << "Nothing to undo." << endl;
        }
    }

    void redo() {
        if (!redoStack.empty()) {
            CartCommand* command = redoStack.back();
            redoStack.pop_back();
            command->execute();
            undoStack.push_back(command);
        } else {
            cout << "Nothing to redo." << endl;
        }
    }
};

// Client
int main() {
    ShoppingCart cart;
    CartInvoker invoker;

    cout << "--- Adding Items ---" << endl;
    AddItemCommand addLaptop(cart, "Laptop", 999.99);
    AddItemCommand addMouse(cart, "Mouse", 29.99);
    AddItemCommand addKeyboard(cart, "Keyboard", 79.99);
    invoker.execute(&addLaptop);
    invoker.execute(&addMouse);
    invoker.execute(&addKeyboard);
    cart.printCart();

    cout << endl << "--- Applying Discount ---" << endl;
    ApplyDiscountCommand discount(cart, 10);
    invoker.execute(&discount);
    cart.printCart();

    cout << endl << "--- Undo Discount ---" << endl;
    invoker.undo();
    cart.printCart();

    cout << endl << "--- Undo Add Keyboard ---" << endl;
    invoker.undo();
    cart.printCart();

    cout << endl << "--- Redo Add Keyboard ---" << endl;
    invoker.redo();
    cart.printCart();

    cout << endl << "--- Remove Item ---" << endl;
    RemoveItemCommand removeMouse(cart, "Mouse", 29.99);
    invoker.execute(&removeMouse);
    cart.printCart();

    cout << endl << "--- Undo Remove ---" << endl;
    invoker.undo();
    cart.printCart();

    cout << endl << "--- Redo clears after new action ---" << endl;
    AddItemCommand addMonitor(cart, "Monitor", 199.99);
    invoker.execute(&addMonitor);
    invoker.redo();

    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Globalization;

public class Program
{
    public static void Main(string[] args)
    {
        ShoppingCart cart = new ShoppingCart();
        CartInvoker invoker = new CartInvoker();

        Console.WriteLine("--- Adding Items ---");
        invoker.Execute(new AddItemCommand(cart, "Laptop", 999.99));
        invoker.Execute(new AddItemCommand(cart, "Mouse", 29.99));
        invoker.Execute(new AddItemCommand(cart, "Keyboard", 79.99));
        cart.PrintCart();

        Console.WriteLine("\n--- Applying Discount ---");
        invoker.Execute(new ApplyDiscountCommand(cart, 10));
        cart.PrintCart();

        Console.WriteLine("\n--- Undo Discount ---");
        invoker.Undo();
        cart.PrintCart();

        Console.WriteLine("\n--- Undo Add Keyboard ---");
        invoker.Undo();
        cart.PrintCart();

        Console.WriteLine("\n--- Redo Add Keyboard ---");
        invoker.Redo();
        cart.PrintCart();

        Console.WriteLine("\n--- Remove Item ---");
        invoker.Execute(new RemoveItemCommand(cart, "Mouse", 29.99));
        cart.PrintCart();

        Console.WriteLine("\n--- Undo Remove ---");
        invoker.Undo();
        cart.PrintCart();

        Console.WriteLine("\n--- Redo clears after new action ---");
        invoker.Execute(new AddItemCommand(cart, "Monitor", 199.99));
        invoker.Redo();
    }
}

class ShoppingCart
{
    private readonly List<string> order = new List<string>();
    private readonly Dictionary<string, double> items = new Dictionary<string, double>();
    private double total = 0;

    public static string Format(double value)
    {
        string text = value.ToString("R", CultureInfo.InvariantCulture);
        if (text.IndexOf('.') < 0 && text.IndexOf('E') < 0)
        {
            text += ".0";
        }
        return text;
    }

    public void AddItem(string item, double price)
    {
        if (!items.ContainsKey(item))
        {
            order.Add(item);
        }
        items[item] = price;
        total += price;
        Console.WriteLine("Cart: Added " + item + " ($" + Format(price) + ")");
    }

    public void RemoveItem(string item)
    {
        if (items.ContainsKey(item))
        {
            total -= items[item];
            items.Remove(item);
            order.Remove(item);
            Console.WriteLine("Cart: Removed " + item);
        }
    }

    public void ApplyDiscount(double percent)
    {
        double discount = total * (percent / 100);
        total -= discount;
        Console.WriteLine("Cart: Applied " + Format(percent) + "% discount. Saved $" + Format(discount));
    }

    public void ReverseDiscount(double percent)
    {
        total = total / (1 - percent / 100);
        Console.WriteLine("Cart: Reversed " + Format(percent) + "% discount.");
    }

    public double GetTotal()
    {
        return Math.Floor(total * 100.0 + 0.5) / 100.0;
    }

    public void PrintCart()
    {
        List<string> parts = new List<string>();
        foreach (string item in order)
        {
            parts.Add(item + "=" + Format(items[item]));
        }
        Console.WriteLine("Cart Contents: {" + string.Join(", ", parts) + "}");
        Console.WriteLine("Total: $" + Format(GetTotal()));
    }
}

interface CartCommand
{
    void Execute();
    void Undo();
}

class AddItemCommand : CartCommand
{
    private readonly ShoppingCart cart;
    private readonly string item;
    private readonly double price;

    public AddItemCommand(ShoppingCart cart, string item, double price)
    {
        this.cart = cart;
        this.item = item;
        this.price = price;
    }

    public void Execute() { cart.AddItem(item, price); }

    public void Undo() { cart.RemoveItem(item); }
}

class RemoveItemCommand : CartCommand
{
    private readonly ShoppingCart cart;
    private readonly string item;
    private readonly double price;

    public RemoveItemCommand(ShoppingCart cart, string item, double price)
    {
        this.cart = cart;
        this.item = item;
        this.price = price;
    }

    public void Execute() { cart.RemoveItem(item); }

    public void Undo() { cart.AddItem(item, price); }
}

class ApplyDiscountCommand : CartCommand
{
    private readonly ShoppingCart cart;
    private readonly double percent;

    public ApplyDiscountCommand(ShoppingCart cart, double percent)
    {
        this.cart = cart;
        this.percent = percent;
    }

    public void Execute() { cart.ApplyDiscount(percent); }

    public void Undo() { cart.ReverseDiscount(percent); }
}

class CartInvoker
{
    private readonly Stack<CartCommand> undoStack = new Stack<CartCommand>();
    private readonly Stack<CartCommand> redoStack = new Stack<CartCommand>();

    public void Execute(CartCommand command)
    {
        command.Execute();
        undoStack.Push(command);
        redoStack.Clear();
    }

    public void Undo()
    {
        if (undoStack.Count > 0)
        {
            CartCommand command = undoStack.Pop();
            command.Undo();
            redoStack.Push(command);
        }
        else
        {
            Console.WriteLine("Nothing to undo.");
        }
    }

    public void Redo()
    {
        if (redoStack.Count > 0)
        {
            CartCommand command = redoStack.Pop();
            command.Execute();
            undoStack.Push(command);
        }
        else
        {
            Console.WriteLine("Nothing to redo.");
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
)

func formatDouble(value float64) string {
	text := strconv.FormatFloat(value, 'f', -1, 64)
	if !strings.Contains(text, ".") {
		text += ".0"
	}
	return text
}

type ShoppingCart struct {
	order []string
	items map[string]float64
	total float64
}

func NewShoppingCart() *ShoppingCart {
	return &ShoppingCart{items: map[string]float64{}}
}

func (s *ShoppingCart) AddItem(item string, price float64) {
	if _, ok := s.items[item]; !ok {
		s.order = append(s.order, item)
	}
	s.items[item] = price
	s.total += price
	fmt.Println("Cart: Added " + item + " ($" + formatDouble(price) + ")")
}

func (s *ShoppingCart) RemoveItem(item string) {
	if price, ok := s.items[item]; ok {
		s.total -= price
		delete(s.items, item)
		for i, name := range s.order {
			if name == item {
				s.order = append(s.order[:i], s.order[i+1:]...)
				break
			}
		}
		fmt.Println("Cart: Removed " + item)
	}
}

func (s *ShoppingCart) ApplyDiscount(percent float64) {
	discount := s.total * (percent / 100)
	s.total -= discount
	fmt.Println("Cart: Applied " + formatDouble(percent) + "% discount. Saved $" + formatDouble(discount))
}

func (s *ShoppingCart) ReverseDiscount(percent float64) {
	s.total = s.total / (1 - percent/100)
	fmt.Println("Cart: Reversed " + formatDouble(percent) + "% discount.")
}

func (s *ShoppingCart) GetTotal() float64 {
	return math.Floor(s.total*100.0+0.5) / 100.0
}

func (s *ShoppingCart) PrintCart() {
	parts := []string{}
	for _, item := range s.order {
		parts = append(parts, item+"="+formatDouble(s.items[item]))
	}
	fmt.Println("Cart Contents: {" + strings.Join(parts, ", ") + "}")
	fmt.Println("Total: $" + formatDouble(s.GetTotal()))
}

type CartCommand interface {
	Execute()
	Undo()
}

type AddItemCommand struct {
	cart  *ShoppingCart
	item  string
	price float64
}

func NewAddItemCommand(cart *ShoppingCart, item string, price float64) *AddItemCommand {
	return &AddItemCommand{cart: cart, item: item, price: price}
}

func (c *AddItemCommand) Execute() { c.cart.AddItem(c.item, c.price) }

func (c *AddItemCommand) Undo() { c.cart.RemoveItem(c.item) }

type RemoveItemCommand struct {
	cart  *ShoppingCart
	item  string
	price float64
}

func NewRemoveItemCommand(cart *ShoppingCart, item string, price float64) *RemoveItemCommand {
	return &RemoveItemCommand{cart: cart, item: item, price: price}
}

func (c *RemoveItemCommand) Execute() { c.cart.RemoveItem(c.item) }

func (c *RemoveItemCommand) Undo() { c.cart.AddItem(c.item, c.price) }

type ApplyDiscountCommand struct {
	cart    *ShoppingCart
	percent float64
}

func NewApplyDiscountCommand(cart *ShoppingCart, percent float64) *ApplyDiscountCommand {
	return &ApplyDiscountCommand{cart: cart, percent: percent}
}

func (c *ApplyDiscountCommand) Execute() { c.cart.ApplyDiscount(c.percent) }

func (c *ApplyDiscountCommand) Undo() { c.cart.ReverseDiscount(c.percent) }

type CartInvoker struct {
	undoStack []CartCommand
	redoStack []CartCommand
}

func (inv *CartInvoker) Execute(command CartCommand) {
	command.Execute()
	inv.undoStack = append(inv.undoStack, command)
	inv.redoStack = nil
}

func (inv *CartInvoker) Undo() {
	if len(inv.undoStack) > 0 {
		command := inv.undoStack[len(inv.undoStack)-1]
		inv.undoStack = inv.undoStack[:len(inv.undoStack)-1]
		command.Undo()
		inv.redoStack = append(inv.redoStack, command)
	} else {
		fmt.Println("Nothing to undo.")
	}
}

func (inv *CartInvoker) Redo() {
	if len(inv.redoStack) > 0 {
		command := inv.redoStack[len(inv.redoStack)-1]
		inv.redoStack = inv.redoStack[:len(inv.redoStack)-1]
		command.Execute()
		inv.undoStack = append(inv.undoStack, command)
	} else {
		fmt.Println("Nothing to redo.")
	}
}

func main() {
	cart := NewShoppingCart()
	invoker := &CartInvoker{}

	fmt.Println("--- Adding Items ---")
	invoker.Execute(NewAddItemCommand(cart, "Laptop", 999.99))
	invoker.Execute(NewAddItemCommand(cart, "Mouse", 29.99))
	invoker.Execute(NewAddItemCommand(cart, "Keyboard", 79.99))
	cart.PrintCart()

	fmt.Println("\n--- Applying Discount ---")
	invoker.Execute(NewApplyDiscountCommand(cart, 10))
	cart.PrintCart()

	fmt.Println("\n--- Undo Discount ---")
	invoker.Undo()
	cart.PrintCart()

	fmt.Println("\n--- Undo Add Keyboard ---")
	invoker.Undo()
	cart.PrintCart()

	fmt.Println("\n--- Redo Add Keyboard ---")
	invoker.Redo()
	cart.PrintCart()

	fmt.Println("\n--- Remove Item ---")
	invoker.Execute(NewRemoveItemCommand(cart, "Mouse", 29.99))
	cart.PrintCart()

	fmt.Println("\n--- Undo Remove ---")
	invoker.Undo()
	cart.PrintCart()

	fmt.Println("\n--- Redo clears after new action ---")
	invoker.Execute(NewAddItemCommand(cart, "Monitor", 199.99))
	invoker.Redo()
}

```

**Output**

**java**

```java
public class Main {
    public static void main(String[] args) {
        System.out.println("--- Adding Items ---");
        System.out.println("Cart: Added Laptop ($999.99)");
        System.out.println("Cart: Added Mouse ($29.99)");
        System.out.println("Cart: Added Keyboard ($79.99)");
        System.out.println("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}");
        System.out.println("Total: $1109.97");
        System.out.println();
        System.out.println("--- Applying Discount ---");
        System.out.println("Cart: Applied 10.0% discount. Saved $110.99700000000001");
        System.out.println("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}");
        System.out.println("Total: $998.97");
        System.out.println();
        System.out.println("--- Undo Discount ---");
        System.out.println("Cart: Reversed 10.0% discount.");
        System.out.println("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}");
        System.out.println("Total: $1109.97");
        System.out.println();
        System.out.println("--- Undo Add Keyboard ---");
        System.out.println("Cart: Removed Keyboard");
        System.out.println("Cart Contents: {Laptop=999.99, Mouse=29.99}");
        System.out.println("Total: $1029.98");
        System.out.println();
        System.out.println("--- Redo Add Keyboard ---");
        System.out.println("Cart: Added Keyboard ($79.99)");
        System.out.println("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}");
        System.out.println("Total: $1109.97");
        System.out.println();
        System.out.println("--- Remove Item ---");
        System.out.println("Cart: Removed Mouse");
        System.out.println("Cart Contents: {Laptop=999.99, Keyboard=79.99}");
        System.out.println("Total: $1079.98");
        System.out.println();
        System.out.println("--- Undo Remove ---");
        System.out.println("Cart: Added Mouse ($29.99)");
        System.out.println("Cart Contents: {Laptop=999.99, Keyboard=79.99, Mouse=29.99}");
        System.out.println("Total: $1109.97");
        System.out.println();
        System.out.println("--- Redo clears after new action ---");
        System.out.println("Cart: Added Monitor ($199.99)");
        System.out.println("Nothing to redo.");
    }
}

```

**python**

```python
def main():
    print("--- Adding Items ---")
    print("Cart: Added Laptop ($999.99)")
    print("Cart: Added Mouse ($29.99)")
    print("Cart: Added Keyboard ($79.99)")
    print("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}")
    print("Total: $1109.97")
    print()
    print("--- Applying Discount ---")
    print("Cart: Applied 10.0% discount. Saved $110.99700000000001")
    print("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}")
    print("Total: $998.97")
    print()
    print("--- Undo Discount ---")
    print("Cart: Reversed 10.0% discount.")
    print("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}")
    print("Total: $1109.97")
    print()
    print("--- Undo Add Keyboard ---")
    print("Cart: Removed Keyboard")
    print("Cart Contents: {Laptop=999.99, Mouse=29.99}")
    print("Total: $1029.98")
    print()
    print("--- Redo Add Keyboard ---")
    print("Cart: Added Keyboard ($79.99)")
    print("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}")
    print("Total: $1109.97")
    print()
    print("--- Remove Item ---")
    print("Cart: Removed Mouse")
    print("Cart Contents: {Laptop=999.99, Keyboard=79.99}")
    print("Total: $1079.98")
    print()
    print("--- Undo Remove ---")
    print("Cart: Added Mouse ($29.99)")
    print("Cart Contents: {Laptop=999.99, Keyboard=79.99, Mouse=29.99}")
    print("Total: $1109.97")
    print()
    print("--- Redo clears after new action ---")
    print("Cart: Added Monitor ($199.99)")
    print("Nothing to redo.")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
using namespace std;

int main() {
    cout << "--- Adding Items ---" << endl;
    cout << "Cart: Added Laptop ($999.99)" << endl;
    cout << "Cart: Added Mouse ($29.99)" << endl;
    cout << "Cart: Added Keyboard ($79.99)" << endl;
    cout << "Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}" << endl;
    cout << "Total: $1109.97" << endl;
    cout << endl;
    cout << "--- Applying Discount ---" << endl;
    cout << "Cart: Applied 10.0% discount. Saved $110.99700000000001" << endl;
    cout << "Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}" << endl;
    cout << "Total: $998.97" << endl;
    cout << endl;
    cout << "--- Undo Discount ---" << endl;
    cout << "Cart: Reversed 10.0% discount." << endl;
    cout << "Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}" << endl;
    cout << "Total: $1109.97" << endl;
    cout << endl;
    cout << "--- Undo Add Keyboard ---" << endl;
    cout << "Cart: Removed Keyboard" << endl;
    cout << "Cart Contents: {Laptop=999.99, Mouse=29.99}" << endl;
    cout << "Total: $1029.98" << endl;
    cout << endl;
    cout << "--- Redo Add Keyboard ---" << endl;
    cout << "Cart: Added Keyboard ($79.99)" << endl;
    cout << "Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}" << endl;
    cout << "Total: $1109.97" << endl;
    cout << endl;
    cout << "--- Remove Item ---" << endl;
    cout << "Cart: Removed Mouse" << endl;
    cout << "Cart Contents: {Laptop=999.99, Keyboard=79.99}" << endl;
    cout << "Total: $1079.98" << endl;
    cout << endl;
    cout << "--- Undo Remove ---" << endl;
    cout << "Cart: Added Mouse ($29.99)" << endl;
    cout << "Cart Contents: {Laptop=999.99, Keyboard=79.99, Mouse=29.99}" << endl;
    cout << "Total: $1109.97" << endl;
    cout << endl;
    cout << "--- Redo clears after new action ---" << endl;
    cout << "Cart: Added Monitor ($199.99)" << endl;
    cout << "Nothing to redo." << endl;
    return 0;
}

```

**javascript**

```javascript
--- Adding Items ---
Cart: Added Laptop ($999.99)
Cart: Added Mouse ($29.99)
Cart: Added Keyboard ($79.99)
Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}
Total: $1109.97

--- Applying Discount ---
Cart: Applied 10.0% discount. Saved $110.997
Total: $998.97

--- Undo Discount ---
Cart: Reversed 10.0% discount.
Total: $1109.97

--- Undo Add Keyboard ---
Cart: Removed Keyboard
Total: $1029.98

--- Redo Add Keyboard ---
Cart: Added Keyboard ($79.99)
Total: $1109.97

--- Remove Item ---
Cart: Removed Mouse
Total: $1079.98

--- Undo Remove ---
Cart: Added Mouse ($29.99)
Total: $1109.97
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Console.WriteLine("--- Adding Items ---");
        Console.WriteLine("Cart: Added Laptop ($999.99)");
        Console.WriteLine("Cart: Added Mouse ($29.99)");
        Console.WriteLine("Cart: Added Keyboard ($79.99)");
        Console.WriteLine("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}");
        Console.WriteLine("Total: $1109.97");
        Console.WriteLine();
        Console.WriteLine("--- Applying Discount ---");
        Console.WriteLine("Cart: Applied 10.0% discount. Saved $110.99700000000001");
        Console.WriteLine("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}");
        Console.WriteLine("Total: $998.97");
        Console.WriteLine();
        Console.WriteLine("--- Undo Discount ---");
        Console.WriteLine("Cart: Reversed 10.0% discount.");
        Console.WriteLine("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}");
        Console.WriteLine("Total: $1109.97");
        Console.WriteLine();
        Console.WriteLine("--- Undo Add Keyboard ---");
        Console.WriteLine("Cart: Removed Keyboard");
        Console.WriteLine("Cart Contents: {Laptop=999.99, Mouse=29.99}");
        Console.WriteLine("Total: $1029.98");
        Console.WriteLine();
        Console.WriteLine("--- Redo Add Keyboard ---");
        Console.WriteLine("Cart: Added Keyboard ($79.99)");
        Console.WriteLine("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}");
        Console.WriteLine("Total: $1109.97");
        Console.WriteLine();
        Console.WriteLine("--- Remove Item ---");
        Console.WriteLine("Cart: Removed Mouse");
        Console.WriteLine("Cart Contents: {Laptop=999.99, Keyboard=79.99}");
        Console.WriteLine("Total: $1079.98");
        Console.WriteLine();
        Console.WriteLine("--- Undo Remove ---");
        Console.WriteLine("Cart: Added Mouse ($29.99)");
        Console.WriteLine("Cart Contents: {Laptop=999.99, Keyboard=79.99, Mouse=29.99}");
        Console.WriteLine("Total: $1109.97");
        Console.WriteLine();
        Console.WriteLine("--- Redo clears after new action ---");
        Console.WriteLine("Cart: Added Monitor ($199.99)");
        Console.WriteLine("Nothing to redo.");
    }
}

```

**go**

```go
package main

import "fmt"

func main() {
	fmt.Println("--- Adding Items ---")
	fmt.Println("Cart: Added Laptop ($999.99)")
	fmt.Println("Cart: Added Mouse ($29.99)")
	fmt.Println("Cart: Added Keyboard ($79.99)")
	fmt.Println("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}")
	fmt.Println("Total: $1109.97")
	fmt.Println()
	fmt.Println("--- Applying Discount ---")
	fmt.Println("Cart: Applied 10.0% discount. Saved $110.99700000000001")
	fmt.Println("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}")
	fmt.Println("Total: $998.97")
	fmt.Println()
	fmt.Println("--- Undo Discount ---")
	fmt.Println("Cart: Reversed 10.0% discount.")
	fmt.Println("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}")
	fmt.Println("Total: $1109.97")
	fmt.Println()
	fmt.Println("--- Undo Add Keyboard ---")
	fmt.Println("Cart: Removed Keyboard")
	fmt.Println("Cart Contents: {Laptop=999.99, Mouse=29.99}")
	fmt.Println("Total: $1029.98")
	fmt.Println()
	fmt.Println("--- Redo Add Keyboard ---")
	fmt.Println("Cart: Added Keyboard ($79.99)")
	fmt.Println("Cart Contents: {Laptop=999.99, Mouse=29.99, Keyboard=79.99}")
	fmt.Println("Total: $1109.97")
	fmt.Println()
	fmt.Println("--- Remove Item ---")
	fmt.Println("Cart: Removed Mouse")
	fmt.Println("Cart Contents: {Laptop=999.99, Keyboard=79.99}")
	fmt.Println("Total: $1079.98")
	fmt.Println()
	fmt.Println("--- Undo Remove ---")
	fmt.Println("Cart: Added Mouse ($29.99)")
	fmt.Println("Cart Contents: {Laptop=999.99, Keyboard=79.99, Mouse=29.99}")
	fmt.Println("Total: $1109.97")
	fmt.Println()
	fmt.Println("--- Redo clears after new action ---")
	fmt.Println("Cart: Added Monitor ($199.99)")
	fmt.Println("Nothing to redo.")
}

```

A few things to notice. First, redo works correctly after undoing the keyboard addition, redoing brings it back by re-executing the same`AddItemCommand`.

Second,`ApplyDiscountCommand`saves nothing during construction it calculates and reverses the discount mathematically. Third, performing a new action after undoing clears the redo stack this is standard undo/redo behavior, a new action creates a new timeline.
