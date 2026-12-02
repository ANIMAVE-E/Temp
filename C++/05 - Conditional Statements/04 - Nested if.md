# Nested if

*C++ › Conditional Statements*

Source: https://algorithmxlr8.io/languages/cpp/module-5-conditional-statements/cpp-nested-if

An `if` block can contain anything, including another `if`. **Nesting** is how you express a decision that only becomes relevant once an earlier decision has already gone a particular way.  
  
It is genuinely useful and it is also the construct that most often makes code hard to read, so this topic covers both when to nest and how to avoid nesting when you do not need to.

---

## 1. A Decision Inside a Decision

The inner condition is only evaluated when the outer one is `true`. That ordering is the whole point: the inner test may not even make sense unless the outer one has already passed.

![An outer condition gating an inner condition, with the inner test only being reached when the outer one is true](images/cpp-nested-if/1785587444197-251254272.png)

*The inner condition is never evaluated unless the outer one passed.*

```cpp
#include <iostream>
using namespace std;

int main() {
    bool loggedIn = true;
    bool isAdmin = false;

    if (loggedIn) {
        if (isAdmin) {
            cout << "Admin dashboard" << endl;
        } else {
            cout << "User dashboard" << endl;
        }
    } else {
        cout << "Please log in" << endl;
    }

    return 0;
}
```

---

## 2. Nesting Against the AND Operator

Two nested `if` statements with no inner `else` do exactly the same thing as one `if` joined by `&&`. The choice between them is about what happens on the failing paths: nesting lets you give a different response at each level.

![Nested ifs allowing a different message per level compared with a single combined condition producing one outcome](images/cpp-nested-if/1785587444198-246432150.png)

*Combine with && when both failures mean the same thing. Nest when they do not.*

```cpp
#include <iostream>
using namespace std;

int main() {
    bool loggedIn = true;
    bool isAdmin = false;

    // identical behaviour, simpler to read
    if (loggedIn && isAdmin) {
        cout << "Admin dashboard" << endl;
    }

    // nesting earns its place when the failures differ
    if (!loggedIn) {
        cout << "Please log in" << endl;
    } else if (!isAdmin) {
        cout << "You do not have admin access" << endl;
    } else {
        cout << "Admin dashboard" << endl;
    }

    return 0;
}
```

Recall from Module 3 that `&&` short circuits, so the second operand is not evaluated when the first is false. That gives the same protection nesting does when the second test would be unsafe on its own.

---

## 3. Depth Becomes Unreadable Quickly

Two levels is fine. Three is usually a sign something can be simplified. By four, the reader has to hold four conditions in their head simultaneously just to know whether a line runs, and that is where bugs start hiding.

![Four levels of nesting being hard to follow, restructured with guard clauses into flat sequential checks](images/cpp-nested-if/1785587444198-473184112.png)

*Depth is the cost. Flattening trades it for a sequence of independent checks.*

```cpp
// hard to follow
if (user != nullptr) {
    if (user->isActive()) {
        if (user->hasSubscription()) {
            if (!user->isSuspended()) {
                grantAccess(user);
            }
        }
    }
}
```

> **Depth is a signal, not a rule**
>
> Three or more levels usually means either several conditions should be combined with &&, or the whole check belongs in its own function. Both fixes make the code shorter and the intent clearer.

---

## 4. Flattening With Guard Clauses

Inverting each condition and returning early turns a nested pyramid into a flat list. Each condition is then read on its own, and the successful path sits at the bottom with no indentation at all.

![Each failing condition returning early in turn, leaving the successful path flat at the end](images/cpp-nested-if/1785587444198-248936352.png)

*Every guard handles one reason to stop, and the real work is last and unindented.*

```cpp
#include <iostream>
using namespace std;

void handleRequest(User* user) {
    if (user == nullptr) return;
    if (!user->isActive()) return;
    if (!user->hasSubscription()) return;
    if (user->isSuspended()) return;

    grantAccess(user);   // the whole point of the function
}
```

This is the same guard clause pattern from the `if-else` topic, and it scales far better than nesting. Adding a fifth condition is one more line rather than one more level.

---

## 5. Order the Conditions Deliberately

When the tests differ in cost, put the cheap ones first. Because the outer condition gates the inner one, an expensive check placed second only runs when it has to, which can matter a great deal in a loop.

![A cheap test placed first so that an expensive test only runs when it is genuinely needed](images/cpp-nested-if/1785587444199-41640436.png)

*Ordering by cost means the expensive work is skipped whenever a cheap check already decided.*

```cpp
#include <iostream>
using namespace std;

int main() {
    // cheap test first, the database is only queried when it must be
    if (userId > 0 && userExistsInDatabase(userId)) {
        cout << "Valid user" << endl;
    }

    // the same reasoning with nesting
    if (userId > 0) {
        if (userExistsInDatabase(userId)) {
            cout << "Valid user" << endl;
        }
    }

    return 0;
}
```

---

## 6. Key Takeaways

- **Nesting** puts one decision inside another, so the inner condition is only evaluated when the outer one is true.
- Two nested ifs with no inner else are equivalent to one condition joined by **&&**, and combining them is usually clearer.
- Nesting earns its place when **each failing path needs a different response**.
- Three or more levels of depth is a signal to combine conditions or extract a function, and **guard clauses** flatten it completely.
- Put **cheap conditions first**, because short circuiting and nesting both skip the later ones when an early check already decided.

---
