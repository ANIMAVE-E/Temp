# Stack Memory

*Java › Memory Management*

Source: https://algorithmxlr8.io/languages/java/module-18-memory-management/stack-memory

How Java Works, earlier in Module 1, introduced the idea that every method call pushes a stack frame and traced a short call chain through one example.  
This topic goes much deeper: what a stack frame actually holds, how the stack behaves as a strict last in, first out structure, what happens when one thread's stack runs out of room, and how to reason about that failure instead of just being surprised by it.

Everything here is about the **stack** specifically. Two later topics in this module pick up exactly where this one leaves off: **Heap Memory** covers where the objects a stack reference points to actually live, and **Garbage Collection** covers how that heap eventually gets cleaned up.

---

## 1. What the Stack Is For

Every running thread in a Java program owns its own private **stack**, created the moment that thread starts and torn down only when it exits.  
Its job is narrow and specific: keep track of which methods are currently in progress, in what order they were called, and exactly where execution should resume once each one finishes.

Think of it literally as a stack of trays: a new tray goes on top every time a method is called, and only the top tray can ever be removed, exactly when that method returns. A method can never finish out of order relative to the methods it called, whatever it called most recently must return first.

---

## 2. Anatomy of a Stack Frame

Each time a method is invoked, the JVM pushes a new **stack frame** onto the calling thread's stack, and pops that exact frame off the moment the method returns, whether it returns normally or through an exception.  
A frame is not just a placeholder, it is a small, self-contained package of everything that one method invocation needs in order to run.

![A stack frame holding local variables, an operand stack, and a return address](images/stack-memory/1784364392539-881862835.png)

*Every one of these pieces belongs to a single method invocation and disappears the moment that invocation returns.*

```java
static int applyDiscount(int amount) {
    int discount = amount * 10 / 100; // local variable, lives in this frame
    return amount - discount;
}
```

| Piece of the Frame | What It Holds |
|---|---|
| Local variables | Method parameters and any locally declared variables, including both primitive values and object references |
| Operand stack | A temporary workspace the JVM uses while evaluating expressions inside the method |
| Return address | Where execution should resume in the caller once this method returns |

---

## 3. LIFO in Action: Push and Pop Through a Real Call Chain

The clearest way to see the stack's last in, first out behavior is to trace a real, short call chain frame by frame.

```java
public class Checkout {
    public static void main(String[] args) {
        int total = calculateTotal(500);
        System.out.println("Final total: " + total);
    }

    static int calculateTotal(int subtotal) {
        int discounted = applyDiscount(subtotal);
        return discounted;
    }

    static int applyDiscount(int amount) {
        int discount = amount * 10 / 100;
        return amount - discount;
    }
}
```

![main calls calculateTotal which calls applyDiscount, frames pushed then popped in reverse order](images/stack-memory/1784364394740-864328958.png)

*The frame pushed most recently is always the frame popped first.*

applyDiscount finishes first and its frame is popped first, then calculateTotal finishes and its frame is popped next, and only after that does main resume and eventually finish itself.  
The order is the exact reverse of the call order, which is the whole meaning of last in, first out.

---

## 4. Every Thread Gets Its Own Stack

A Java program with multiple threads does not share one stack among them.  
Each thread gets an entirely separate, private stack the moment it is created, so one thread's frames are completely invisible to, and unaffected by, another thread's frames.

![One JVM process with three threads, each holding its own completely separate stack](images/stack-memory/1784364396612-422576584.png)

*A crash or deep recursion inside one thread's stack has no effect on any other thread's stack.*

> **Stacks Are Private, but Object Data Usually Is Not**
>
> This is one of the very few things in Java that is genuinely private to a single thread. Heap Memory, next in this module, covers why the objects a thread's local variables point to are actually shared across every thread, which is exactly what makes multithreading powerful and, without care, dangerous.

---

## 5. Primitives, References, and a Preview of the Heap

Not everything a method touches actually lives inside its stack frame.  
A local variable of a **primitive** type, like int or boolean, stores its actual value directly inside the frame. A local variable of a **reference** type, like a String or a custom class, stores only a reference, essentially an address, while the real object it points to lives somewhere else entirely.

![A local int stores its value directly in the frame, a local object reference only points elsewhere to the heap](images/stack-memory/1784364398459-988212502.png)

*The frame never contains an object's actual fields, only a pointer to where those fields really live.*

| Local Variable Kind | What the Frame Actually Stores |
|---|---|
| Primitive, such as int, double, boolean, char | The value itself, directly inside the frame |
| Reference, such as String, Cart, or any array | Only a reference to the real object, which lives on the heap |

> **This Is Exactly Where Heap Memory Picks Up**
>
> The frame itself never holds an object's actual fields, only a reference to it. Heap Memory, the next topic in this module, is entirely about that somewhere else, the shared memory region every one of those references actually points into.

---

## 6. StackOverflowError: When the Stack Runs Out

Each thread's stack is not unlimited, it is allocated a fixed amount of memory when the thread is created.  
Every pushed frame consumes a little of that space, and every popped frame returns it. If frames get pushed faster than they are ever popped, for example a method that keeps calling itself without ever finishing, the stack eventually runs out of room entirely.

```java
public class RecursionDemo {
    static int countDown(int n) {
        System.out.println(n);
        return countDown(n + 1); // no base case, recursion never stops
    }

    public static void main(String[] args) {
        countDown(1); // eventually throws StackOverflowError
    }
}
```

![countDown keeps calling itself with no base case, pushing frames until the stack is exhausted and StackOverflowError is thrown](images/stack-memory/1784364400233-37220192.png)

*This is guaranteed, not rare, whenever recursion has no path that stops calling itself.*

> **StackOverflowError Is an Error, Not an Exception**
>
> StackOverflowError extends java.lang.Error, specifically VirtualMachineError, the same family as OutOfMemoryError, because it signals a serious, JVM level problem rather than an ordinary, recoverable failure. It can technically be caught with a catch block, but that almost never fixes anything, the actual problem is the recursive logic itself, or occasionally a stack sized too small for a legitimate need.

---

## 7. Deep Recursion Is Not Always a Bug, but It Can Still Overflow

The RecursionDemo example above never stops on its own, so a StackOverflowError there is really a correctness bug wearing the disguise of a memory problem.  
But recursion with a perfectly correct base case can still overflow the stack if the input is large enough. Processing a very long linked list recursively, or walking a deeply unbalanced tree, can push far more frames than a typical recursive algorithm expects.

| Recursion Pattern | StackOverflowError Risk |
|---|---|
| No base case at all, recursion never terminates | Guaranteed, only a matter of how many frames fit before it happens |
| Correct base case, but input is unusually large or deeply nested | Possible, depends on how deep the recursion goes relative to the available stack size |
| Correct base case, input bounded to a small, sane depth | Effectively none in practice |

> **When This Shows Up in Real Programs**
>
> A recursive JSON parser handed a deeply nested document, or a recursive file system walker pointed at an unusually deep directory tree, are realistic ways a correctly written recursive method still hits StackOverflowError on unusually large real world input, not just from a missing base case.

---

## 8. Sizing the Stack: the -Xss Flag

Each thread's stack size defaults to a platform and JVM dependent value, commonly somewhere around 512 KB to 1 MB, though the exact number varies by operating system and JVM version.  
The **-Xss** flag lets you request a different size when starting the JVM, either smaller or larger than that default.

![The Xss flag lets a thread request a custom stack size instead of the JVM default](images/stack-memory/1784364402177-751870180.png)

*Raising this delays a genuine infinite recursion bug rather than fixing it, it is meant for legitimately deep, bounded recursion.*

```bash
# Run with a smaller stack, the same recursive program overflows sooner
java -Xss256k RecursionDemo

# Run with a larger stack, deeper recursion survives longer before overflowing
java -Xss8m RecursionDemo
```

---

## 9. Key Takeaways

- Every thread owns its own private **stack**, created when the thread starts, holding one **stack frame** per in progress method call.
- A stack frame holds local variables and primitive values directly, method parameters, and the information needed to resume the caller once the method returns.
- The stack is strictly **last in, first out**, the frame pushed most recently by the most recent method call is always the first one popped.
- **StackOverflowError** happens when a thread's fixed stack space runs out, most commonly from recursion with no base case, but occasionally from a correct recursive method given unusually deep real input.
- The **-Xss** flag can raise or lower a thread's stack size, but it only delays a genuine infinite recursion bug rather than fixing it.
- A reference type local variable stores only a pointer inside the frame, the actual object lives on the heap, covered next in Heap Memory.
