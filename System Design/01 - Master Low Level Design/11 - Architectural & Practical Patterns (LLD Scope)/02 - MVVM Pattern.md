# MVVM Pattern

*Master Low Level Design › Architectural & Practical Patterns (LLD Scope)*

Source: https://algorithmxlr8.io/lld/mvvm-pattern

Modern apps are rarely just business logic tucked away on a server, they are built around screens that must always reflect the current state of that data, and keeping that reflection accurate by hand quickly turns into a maintenance nightmare.

---

## 1. Introduction & Why It Matters

**MVVM** stands for Model, View, ViewModel. It is a UI architecture pattern that became especially popular with frameworks built around data binding and reactivity, Android Jetpack, WPF and the wider .NET stack, and modern reactive frontend tooling like Vue and SwiftUI all lean on this exact shape.

The problem it targets is simple to state and painful to live without: as an app grows, dozens of screens need to stay in sync with changing data, and if every screen has to be told explicitly when to refresh itself, that wiring turns into a tangle of manual update calls scattered everywhere. MVVM's answer is to make the middle layer, the **ViewModel**, hold observable state that the View simply binds to. When that state changes, the View updates itself automatically through the binding mechanism, nobody has to remember to push the update by hand.

---

## 2. Real-Life Analogy

![A stock exchange feeding raw price data through a ViewModel into a physical ticker board](../images/mvvm-pattern/1784889594766-828902768.png)

Picture the ticker board above a stock exchange floor. Somewhere deep in the exchange's systems, the raw **Model** data lives: the actual last-traded price, updating hundreds of times a second. Nobody could read that raw firehose directly off a board, so a formatting layer, the **ViewModel**, takes that raw number and turns it into something displayable: a rounded price plus a color flag for whether it just went up or down. The physical board itself is the **View**. It never asks the exchange for the latest price, and no clerk runs over to update it by hand, it simply reflects whatever the display value currently is, and the moment that value changes, the board changes with it.

![A fuel tank sensor feeding through a ViewModel into a dashboard needle and warning light](../images/mvvm-pattern/1784889596497-248570904.png)

A car's fuel gauge works the same way. The **Model** is the raw sensor reading inside the tank, a float sitting at some physical level. A small piece of logic, the **ViewModel**, converts that raw reading into a fuel percentage and a low-fuel warning flag, values that actually mean something to a driver. The needle and warning light on the dashboard are the **View**, and just like the ticker board, they update automatically the instant that observable percentage changes. The driver never manually syncs the needle to the tank, the binding does that work continuously in the background.

---

## 3. Problem It Solves & Definition

Without a formal pattern, view code tends to reach directly into raw model data, reformat it inline, and re-render itself from scratch whenever something changes. That tightly couples presentation logic to the UI layer, makes the formatting logic impossible to unit test without spinning up an actual screen, and makes it painfully easy to forget to refresh one screen when the underlying data changes somewhere else.

MVVM's answer is to pull all of that formatting and state-tracking logic out into a **ViewModel**: a plain, UI-agnostic object that exposes observable, display-ready state. The View subscribes to that state once, and from then on it re-renders itself automatically whenever the ViewModel notifies it, there is no controller in the middle imperatively telling the View when to refresh.

> **Definition**
> 
> MVVM is a UI architecture pattern that splits an application into a Model holding raw data and business rules, a View that renders the UI and stays passive, and a ViewModel that exposes the Model's data as observable, display-ready state. The View binds to that observable state and updates itself automatically whenever it changes, instead of relying on an external controller to push updates into it.

---

## 4. Key Terminology

- **Model:** the raw data and business logic, completely unaware that any UI even exists.
- **View:** the passive UI layer that renders whatever state it is bound to, and forwards user input onward.
- **ViewModel:** the observable, UI-agnostic layer that adapts Model data into display-ready state and exposes it for binding.
- **Observable state:** a property on the ViewModel that can be watched, and that automatically informs anything bound to it when its value changes.
- **Data binding:** the mechanism that connects a View element to a ViewModel property so updates flow automatically in one or both directions.
- **Listener or observer:** a callback registered against the ViewModel that fires whenever the state it cares about changes.
- **Two-way binding:** a binding that also flows input from the View back into the ViewModel, like a text field updating a bound property as the user types.
- **Command:** a ViewModel-exposed action, often triggered by a button in the View, that runs logic without the View knowing what that logic does.

---

## 5. Visual Diagram

![Model feeding a ViewModel that exposes observable state, with the View binding to that state and forwarding user actions back](../images/mvvm-pattern/1784889597963-767416261.png)

The Model sits at the bottom holding raw data and rules. The ViewModel sits in the middle, pulling from the Model and exposing that data as observable state. The View sits on top, bound to the ViewModel's state, and it re-renders on its own the instant that state changes. User actions flow back up through the View into the ViewModel, which may in turn read or update the Model, but the View itself never talks to the Model directly.

---

## 6. Syntax & Code Example

Stripped down to its mechanics, a ViewModel needs just three things: some private state, a way for a View to register itself as a listener, and an internal step that loops over every registered listener and calls it whenever that state changes. Binding, in its rawest form, really is just the observer pattern wearing a UI-flavored name.

- **State:** a private field the ViewModel owns and mutates internally, never exposed for direct writes from outside.
- **Subscribe or addListener:** a method a View calls once to register a callback, so it starts receiving updates.
- **Mutator methods:** methods like increment or decrement that change the state and then trigger notification, all in one step.
- **Notify step:** an internal loop that calls every registered listener with the freshest state, run automatically after any change.

The example below builds exactly that: a CounterViewModel holding a count and a list of listener callbacks, and a CounterView that simply prints whatever value it is handed. Two separate views bind to the same ViewModel, and both react the instant the count changes, with nothing external ever telling either view to refresh.

**java**

```java
import java.util.ArrayList;
import java.util.List;
import java.util.function.Consumer;

public class Main {
    public static void main(String[] args) {
        CounterViewModel viewModel = new CounterViewModel(); // one shared source of truth
        CounterView screenView = new CounterView("Main screen");
        CounterView widgetView = new CounterView("Home screen widget");

        // Both views bind to the same ViewModel, nobody pushes updates manually
        viewModel.addListener(screenView::render);
        viewModel.addListener(widgetView::render);

        viewModel.increment(); // both views react automatically
        viewModel.increment();
        viewModel.decrement();
    }
}

// The ViewModel holds state and a list of listeners that act as data-binding targets
class CounterViewModel {
    private int count = 0; // hidden state the ViewModel owns
    private final List<Consumer<Integer>> listeners = new ArrayList<>(); // registered bindings

    // A View calls this once to bind itself to the ViewModel
    public void addListener(Consumer<Integer> listener) {
        listeners.add(listener);
        listener.accept(count); // push the current value immediately on binding
    }

    public void increment() {
        count++; // only the ViewModel ever changes its own state
        notifyListeners(); // tell every bound listener the state changed
    }

    public void decrement() {
        count--;
        notifyListeners();
    }

    private void notifyListeners() {
        for (Consumer<Integer> listener : listeners) {
            listener.accept(count); // each bound View re-renders itself
        }
    }
}

// The View never calls itself, it only reacts when notified
class CounterView {
    private final String name;

    public CounterView(String name) {
        this.name = name;
    }

    public void render(int count) {
        System.out.println(name + " display now shows: " + count);
    }
}
```

**python**

```python
class CounterViewModel:
    """Holds state and a list of listeners that act as data bindings."""

    def __init__(self):
        self._count = 0  # hidden state the ViewModel owns
        self._listeners = []  # registered bindings

    def add_listener(self, listener):
        # A View calls this once to bind itself to the ViewModel
        self._listeners.append(listener)
        listener(self._count)  # push the current value immediately on binding

    def increment(self):
        self._count += 1  # only the ViewModel ever changes its own state
        self._notify_listeners()  # tell every bound listener the state changed

    def decrement(self):
        self._count -= 1
        self._notify_listeners()

    def _notify_listeners(self):
        for listener in self._listeners:
            listener(self._count)  # each bound View re-renders itself


class CounterView:
    """The View never calls itself, it only reacts when notified."""

    def __init__(self, name):
        self.name = name

    def render(self, count):
        print(f"{self.name} display now shows: {count}")


if __name__ == "__main__":
    view_model = CounterViewModel()  # one shared source of truth
    screen_view = CounterView("Main screen")
    widget_view = CounterView("Home screen widget")

    # Both views bind to the same ViewModel, nobody pushes updates manually
    view_model.add_listener(screen_view.render)
    view_model.add_listener(widget_view.render)

    view_model.increment()  # both views react automatically
    view_model.increment()
    view_model.decrement()
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <functional>
#include <string>

using namespace std;

// The ViewModel holds state and a list of listeners that act as data-binding targets
class CounterViewModel {
private:
    int count = 0; // hidden state the ViewModel owns
    vector<function<void(int)>> listeners; // registered bindings

    void notifyListeners() {
        for (auto& listener : listeners) {
            listener(count); // each bound View re-renders itself
        }
    }

public:
    // A View calls this once to bind itself to the ViewModel
    void addListener(function<void(int)> listener) {
        listeners.push_back(listener);
        listener(count); // push the current value immediately on binding
    }

    void increment() {
        count++; // only the ViewModel ever changes its own state
        notifyListeners(); // tell every bound listener the state changed
    }

    void decrement() {
        count--;
        notifyListeners();
    }
};

// The View never calls itself, it only reacts when notified
class CounterView {
private:
    string name;

public:
    CounterView(string viewName) : name(viewName) {}

    void render(int count) {
        cout << name << " display now shows: " << count << endl;
    }
};

int main() {
    CounterViewModel viewModel; // one shared source of truth
    CounterView screenView("Main screen");
    CounterView widgetView("Home screen widget");

    // Both views bind to the same ViewModel, nobody pushes updates manually
    viewModel.addListener([&screenView](int count) { screenView.render(count); });
    viewModel.addListener([&widgetView](int count) { widgetView.render(count); });

    viewModel.increment(); // both views react automatically
    viewModel.increment();
    viewModel.decrement();

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class CounterViewModel
{
    private int count = 0;
    private readonly List<Action<int>> listeners = new List<Action<int>>();

    public void AddListener(Action<int> listener)
    {
        listeners.Add(listener);
        listener(count);
    }

    public void Increment()
    {
        count++;
        NotifyListeners();
    }

    public void Decrement()
    {
        count--;
        NotifyListeners();
    }

    private void NotifyListeners()
    {
        foreach (Action<int> listener in listeners)
        {
            listener(count);
        }
    }
}

class CounterView
{
    private readonly string name;

    public CounterView(string name)
    {
        this.name = name;
    }

    public void Render(int count)
    {
        Console.WriteLine(name + " display now shows: " + count);
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        CounterViewModel viewModel = new CounterViewModel();
        CounterView screenView = new CounterView("Main screen");
        CounterView widgetView = new CounterView("Home screen widget");

        viewModel.AddListener(screenView.Render);
        viewModel.AddListener(widgetView.Render);

        viewModel.Increment();
        viewModel.Increment();
        viewModel.Decrement();
    }
}
```

**go**

```go
package main

import "fmt"

type CounterViewModel struct {
	count     int
	listeners []func(int)
}

func NewCounterViewModel() *CounterViewModel {
	return &CounterViewModel{}
}

func (vm *CounterViewModel) AddListener(listener func(int)) {
	vm.listeners = append(vm.listeners, listener)
	listener(vm.count)
}

func (vm *CounterViewModel) Increment() {
	vm.count++
	vm.notifyListeners()
}

func (vm *CounterViewModel) Decrement() {
	vm.count--
	vm.notifyListeners()
}

func (vm *CounterViewModel) notifyListeners() {
	for _, listener := range vm.listeners {
		listener(vm.count)
	}
}

type CounterView struct {
	name string
}

func NewCounterView(name string) *CounterView {
	return &CounterView{name: name}
}

func (v *CounterView) Render(count int) {
	fmt.Printf("%s display now shows: %d\n", v.name, count)
}

func main() {
	viewModel := NewCounterViewModel()
	screenView := NewCounterView("Main screen")
	widgetView := NewCounterView("Home screen widget")

	viewModel.AddListener(screenView.Render)
	viewModel.AddListener(widgetView.Render)

	viewModel.Increment()
	viewModel.Increment()
	viewModel.Decrement()
}
```

---

## 7. Code Breakdown

- **count:** the private state the ViewModel owns, nothing outside the class ever mutates it directly.
- **listeners:** the list of registered callbacks, this is the actual data-binding mechanism in miniature.
- **addListener:** registers a callback and immediately pushes the current value, so a freshly bound View starts in sync right away.
- **increment and decrement:** the only methods that ever change count, and both call notifyListeners right after.
- **notifyListeners:** loops over every registered callback and invokes it with the new count, this is the automatic part of automatic updates.
- **CounterView.render:** a passive function that only prints whatever count it is given, it never asks the ViewModel for anything itself.
- **main:** wires two independent views to one shared ViewModel, then only ever calls increment and decrement, both views update themselves without being told to.

---

## 8. Dry Run & Reactive Updates

![A View subscribing itself as a listener on the CounterViewModel before any state changes](../images/mvvm-pattern/1784889599477-102141724.png)

Before any state changes, both views have to bind themselves to the ViewModel. That subscribe step is what makes the automatic updates possible later, the ViewModel now has a list of callbacks it can call whenever it wants.

![A call to increment updating the count and then notifying every registered listener automatically](../images/mvvm-pattern/1784889600951-47796824.png)

From there, every call to increment or decrement follows the exact same path: the ViewModel changes its own count, then loops through every registered listener and calls it. Neither view, nor any outside controller, ever reaches in to trigger a re-render directly.

| Step | Action | Result |
|---|---|---|
| 1 | screenView and widgetView call addListener | Both views are registered as bound listeners, and each immediately renders the starting count of 0 |
| 2 | main calls viewModel.increment() | count becomes 1 inside the ViewModel, then notifyListeners runs automatically |
| 3 | notifyListeners loops over both callbacks | screenView.render(1) and widgetView.render(1) both fire, with nothing external calling them |
| 4 | main calls viewModel.increment() again | count becomes 2, and both views print the updated value the same way |
| 5 | main calls viewModel.decrement() | count becomes 1, both views immediately reflect the drop, still with no manual push |

---

## 9. Behind the Scenes (How Automatic Binding Actually Works)

![An observable setter checking whether a value changed and looping over registered listeners to notify them](../images/mvvm-pattern/1784889602908-314513001.png)

That listeners list and notify loop are not a simplification for teaching purposes, they are essentially what real data-binding systems do internally, just wrapped in friendlier syntax.

---

### 9.1 The Observer Pattern Underneath Every Binding

Whatever the framework calls it, LiveData, StateFlow, an Rx Observable, a Vue reactive property, or WPF's INotifyPropertyChanged event, the underlying mechanism is the same observer pattern used above: a setter checks whether the value actually changed, and if it did, it walks a list of registered subscribers and calls each one with the new value. The fancy binding syntax in XAML or a Compose function is really just sugar sitting on top of exactly that loop.

---

### 9.2 Lifecycle, Threading and Avoiding Leaked Bindings

Two things the toy example glosses over become critical in real UI frameworks. First, a View that gets destroyed, a closed screen, a recycled list row, must unsubscribe itself, otherwise the ViewModel keeps calling a listener attached to something that no longer exists, which is a classic memory leak. Second, notifications often have to be dispatched back onto the UI thread specifically, since the code that changed the state, a network callback for instance, may be running on a completely different thread than the one allowed to touch UI elements.

---

## 10. Real-World Use Cases & Industry Examples

![MVVM ViewModels used across e-commerce, banking, social media and gaming applications](../images/mvvm-pattern/1784889604433-123357923.png)

- **E-commerce:** a CartViewModel exposing a formatted subtotal and item count, so the cart badge updates the instant an item is added, without the add-to-cart button knowing anything about the badge.
- **Banking:** an AccountViewModel exposing a formatted balance and a low-balance warning flag, so the balance display and any warning banner update together the moment a transaction posts.
- **Social Media:** a PostViewModel exposing a like count and a liked-by-me flag, so every place that count appears on screen updates the instant a like comes in.
- **Gaming:** a PlayerStatsViewModel exposing score and health as observable values, so the on-screen HUD updates automatically the instant either value changes during play.

Android's own architecture components are probably the most widely used real implementation of exactly this pattern.

![An Android Jetpack ViewModel exposing a LiveData or StateFlow field observed by an Activity or Fragment](../images/mvvm-pattern/1784889605895-305877090.png)

A Jetpack ViewModel typically pulls data from a repository, exposes it through a LiveData or StateFlow field, and an Activity or Fragment observes that field. The moment the ViewModel updates the field, every observing screen re-renders on its own, which is precisely the CounterViewModel and CounterView relationship above, just running on a real device with a real UI toolkit underneath it.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| Presentation logic becomes independently testable, a ViewModel can be unit tested with no UI involved at all. | The binding and notification machinery adds real infrastructure, small screens can end up with more boilerplate than a direct approach would need. |
| The View stays a thin, mostly declarative layer, making UI code easier to read and swap out. | Debugging a chain of automatic bindings can be harder than reading an explicit method call, since the update path is implicit. |
| Multiple views can bind to the same ViewModel and stay in sync automatically, as the Counter example shows with two views. | Overusing observable state for values that never actually change adds notification overhead for no real benefit. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Letting the ViewModel hold a direct reference to a View or UI element, that quietly turns it back into a Controller and defeats the whole point of the pattern.
- Forgetting to unsubscribe a listener when a View is destroyed, which leaks memory and can even cause updates to run against a screen that no longer exists.
- Putting real business rules inside the ViewModel instead of the Model, which blurs the boundary and makes the business logic harder to reuse or test on its own.
- Exposing raw, unformatted Model data straight through the ViewModel, which just pushes the same reformatting problem one layer down instead of solving it.

### 12.2 Best Practices

- Keep the ViewModel completely unaware of any specific View implementation, it should expose state and commands, never a reference back to the UI.
- Unsubscribe or dispose of every binding when a View's lifecycle ends, most frameworks provide a lifecycle-aware way to do this automatically.
- Keep the Model responsible for business rules and the ViewModel responsible only for adapting that data into display-ready state.
- Expose only what the View actually needs to render, not the entire Model, so the binding surface stays small and easy to reason about.

---

## 13. Key Takeaways & Cheat Sheet

- MVVM splits an app into a Model holding raw data and rules, a View that renders and stays passive, and a ViewModel that exposes observable, display-ready state.
- The View binds to the ViewModel's state and updates itself automatically, there is no controller imperatively pushing updates into it.
- Data binding is the observer pattern underneath, a setter that changed value walks a list of subscribers and calls each one.
- Real frameworks like Android Jetpack, LiveData, StateFlow, and WPF's data binding all implement this same subscribe-and-notify shape.
- Always unsubscribe bound listeners when a View's lifecycle ends, or the pattern quietly turns into a memory leak.

| Term | One-line meaning |
|---|---|
| Model | Raw data and business rules, unaware any UI exists |
| View | Passive UI layer that renders bound state and forwards input |
| ViewModel | Observable layer that adapts Model data into display-ready state |
| Data binding | Mechanism connecting a View element to a ViewModel property |
| Notify or Listener | Callback fired automatically whenever bound state changes |

> **Interview tip**
> 
> If asked to explain MVVM in one sentence: the View binds to observable state on the ViewModel and updates itself automatically when that state changes, whereas in MVC a Controller has to imperatively tell the View when and how to update. That single distinction, push versus automatic binding, is usually exactly what the interviewer is listening for.
