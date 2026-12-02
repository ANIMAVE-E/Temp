# Stack

*Java › Collections Framework*

Source: https://algorithmxlr8.io/languages/java/module-12-collections-framework/stack

**Stack** is the last class in this List family, and it tells a cautionary tale as much as it teaches a data structure. Its job is simple, model a classic **Last In, First Out** sequence, the kind everyone already understands from a stack of plates, but the way Java built it in 1996 left it carrying baggage the language has never fully removed.

This topic covers what Stack actually is (it extends Vector), the LIFO discipline its push, pop, and peek methods are meant to enforce, the real design flaw that comes from inheriting Vector's entire List surface, why modern Java code is told to use Deque and ArrayDeque instead, and a real example that uses a stack to check whether an expression's brackets are balanced.

---

## 1. What Is Stack

Like Vector from the previous topic, **Stack** is a Java 1.0 legacy class. What makes it unusual is exactly how it is defined: class Stack extends Vector. A Stack literally is a Vector, which means it inherits every one of Vector's methods, including its synchronized-method overhead already covered in full in the Vector topic.

Stack layers three additional methods, push, pop, and peek, on top of everything it inherits, meant to give callers a clean, purpose built way to work with a LIFO sequence. The trouble, covered later in this topic, is that "meant to" is doing a lot of work in that sentence.

```java
import java.util.Stack;

Stack<Integer> numbers = new Stack<>();
numbers.push(10);
numbers.push(20);
System.out.println(numbers);
```

![Vector implements List, Stack extends Vector, and Stack adds push, pop, and peek on top](images/stack/1784276160607-625301356.png)

*Stack does not stand on its own; it is built directly on top of Vector.*

---

## 2. LIFO: Last In, First Out

A **LIFO** structure behaves exactly like a physical stack of plates. Whatever gets placed on top most recently is the very first thing to come back off. Add a new plate and it becomes the new top; remove a plate and it is always the current top one that comes off, never one from the middle or the bottom, until the stack is worked all the way down.

![A stack of three plates where Plate C, pushed last, sits on top and Plate A, pushed first, sits on the bottom](images/stack/1784276162322-869513075.png)

*The top of the stack is always both the most recent addition and the next removal.*

---

## 3. push, pop, and peek

Stack's three core operations map directly onto the plates analogy. **push(item)** places a new item on top. **pop()** removes and returns whatever is currently on top, throwing an EmptyStackException if the stack has nothing left. **peek()** reads the top item without removing it, useful when the caller needs to look before deciding whether to actually pop.

```java
import java.util.Stack;

Stack<Integer> stack = new Stack<>();
stack.push(10);
stack.push(20);

System.out.println(stack.peek());    // 20, still on the stack
System.out.println(stack.pop());     // 20, removed and returned
System.out.println(stack.pop());     // 10, removed and returned
System.out.println(stack.isEmpty()); // true
```

![push(10) then push(20) builds the stack up, peek reads 20 without removing it, and pop removes and returns 20](images/stack/1784276163667-430796989.png)

*push, pop, and peek together are the entire LIFO contract Stack is meant to provide.*

---

## 4. Stack Inherits Vector’s Problems

Because Stack extends Vector, it inherits Vector's full synchronized-method overhead described in the previous topic, paying locking cost on every push, pop, and peek even in code that never touches a second thread at all.

A second, more specific problem follows from the same inheritance: since Stack is a Vector, and Vector implements List, every List index based method, add(index, value), get(index), remove(index), remains fully callable on a Stack object. Nothing stops calling code from reaching past push and pop entirely and inserting or reading from an arbitrary position, silently breaking the very LIFO discipline the class exists to enforce.

```java
import java.util.Stack;

Stack<Integer> stack = new Stack<>();
stack.push(1);
stack.push(2);

stack.add(0, 99);    // legal! Stack is a Vector is a List, this compiles fine.
System.out.println(stack);         // [99, 1, 2], LIFO order is now broken
System.out.println(stack.pop());   // 2, not 99, callers relying on push and pop alone are misled
```

![push and pop correctly touch only the top of the stack, but add(0, 99), inherited from List, legally inserts at the bottom instead](images/stack/1784276165062-404390793.png)

*Nothing in the type system stops a caller from bypassing the LIFO discipline entirely.*

> **Extending Vector Was a Design Mistake Java Has Lived With Since 1.0**
>
> Because Stack extends Vector, every List method Vector inherited remains fully callable on a Stack object, even though none of those methods respect LIFO order. A well designed stack type would simply not expose them at all. This exact flaw is a major reason the Stack class's own documentation now points developers toward Deque instead.

---

## 5. The Modern Recommendation: ArrayDeque

The JDK's own documentation recommends **Deque**, a double ended queue interface covered later in this module, as the preferred way to get stack behavior in new code, specifically its **ArrayDeque** implementation. Deque exposes push and pop directly, push is simply an alias for addFirst and pop for removeFirst, giving callers the exact same LIFO API Stack does.

ArrayDeque is array backed like ArrayList, carries no synchronized methods the way Vector and Stack do, and does not implement List at all, so there is no inherited add(index, value) or get(index) sitting around waiting to be misused. The design flaw from section four simply cannot happen with ArrayDeque.

| Aspect | Stack | ArrayDeque |
|---|---|---|
| Backing structure | Extends Vector's resizable array | Its own resizable array |
| Thread safety | Every method synchronized | Not synchronized |
| Index access possible | Yes, inherited from List, can break LIFO order | No, only stack and deque operations are exposed |
| Official recommendation | Legacy, kept for backward compatibility | Recommended by the JDK documentation itself |

![Choosing stack behavior today should lead to ArrayDeque, not the synchronized, index exposing Stack class](images/stack/1784276166551-348910488.png)

*Deque and ArrayDeque are what Stack should have been from the start.*

```java
import java.util.Deque;
import java.util.ArrayDeque;

Deque<Integer> stack = new ArrayDeque<>();
stack.push(10);
stack.push(20);

System.out.println(stack.peek());   // 20
System.out.println(stack.pop());    // 20
System.out.println(stack.pop());    // 10
```

---

## 6. A Real Example: Balanced Parentheses Check

Checking whether every bracket in an expression is properly closed is a classic stack problem. Each opening bracket is pushed as it is read; each closing bracket pops the most recent opening bracket and checks that the two actually match. If the stack ever runs out early, or is not empty once the whole expression has been read, the brackets are not balanced.

```java
import java.util.Deque;
import java.util.ArrayDeque;

public class BalancedParentheses {
    public static void main(String[] args) {
        System.out.println(isBalanced("(a + [b - c])"));   // true
        System.out.println(isBalanced("(a + [b)"));          // false
    }

    static boolean isBalanced(String expression) {
        Deque<Character> stack = new ArrayDeque<>();

        for (char c : expression.toCharArray()) {
            if (c == '(' || c == '[') {
                stack.push(c);
            } else if (c == ')' || c == ']') {
                if (stack.isEmpty()) {
                    return false;
                }
                char open = stack.pop();
                if ((c == ')' && open != '(') || (c == ']' && open != '[')) {
                    return false;
                }
            }
        }

        return stack.isEmpty();
    }
}
```

![Reading an expression left to right, each open bracket is pushed and each close bracket pops and matches the most recent open bracket](images/stack/1784276168176-87037463.png)

*The stack always holds exactly the still-unmatched open brackets, in the order they need to be closed.*

---

## 7. Key Takeaways

- **Stack** is a Java 1.0 legacy class that extends Vector, inheriting Vector's synchronized methods, List index methods, and thread safety overhead covered in the previous topic.
- **push** adds to the top, **pop** removes and returns the top, and **peek** reads the top without removing it, together implementing LIFO, last in, first out, order.
- Because Stack extends Vector, which implements List, index based methods like add(index, value) remain fully callable and can silently break LIFO order.
- The JDK's own documentation recommends **Deque**, specifically **ArrayDeque**, over the Stack class for new code, offering the same push, pop, and peek API without Vector's overhead or its exposed index methods.
- A classic real use case for stack behavior is checking balanced brackets in an expression, pushing each open bracket and popping to match it against each close bracket.
- Across this List family, the same pattern repeats: prefer the modern, purpose built type, ArrayList over Vector, ArrayDeque over Stack, unless a specific, verified reason says otherwise.
