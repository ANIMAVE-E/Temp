# Generator Functions and yield

*Python › Iterators and Generators*

Source: https://algorithmxlr8.io/languages/python/module-19-iterators-and-generators/python-generator-functions-and-yield

The previous topic's Countdown class needed a real __init__, __iter__, and __next__, just to count down from a number, genuinely a lot of code for something so simple. A Coimbatore bus conductor does not need a written manual to check the next ticket, they just genuinely pick up right where they left off each time. A generator function does exactly that, yield genuinely pauses a function mid-run and resumes it exactly where it left off, automatically building the entire iterator protocol from the previous topic with a fraction of the real code.

This topic covers yield and generator functions, the genuine, standard, far shorter way most real Python code actually implements the previous topic's iterator protocol.

![yield inside a function, pauses and resumes instead of returning once, Python builds iter and next automatically](images/python-generator-functions-and-yield/1786105701367-11609857.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> **Real-world example**
>
> A Coimbatore bus conductor genuinely picks up right where they left off with each new passenger, no need to restart from the beginning of the bus every single time. def countdown(n): with yield n inside a while loop genuinely does the same thing, each call to next() genuinely resumes the function exactly where it last paused, rather than starting over, exactly like the conductor moving naturally to the very next passenger.

### 1.2 The business problem

> **The business problem**
>
> The previous topic's Countdown class needed a real __init__, __iter__, and __next__, genuinely a lot of boilerplate code just to count down from one number to zero.

### 1.3 Why this concept is needed

> **Why this concept matters**
>
> yield genuinely lets a plain function pause and resume, exactly the bus conductor picking up right where they left off, automatically building the previous topic's entire iterator protocol with far less real code.

---

## 2. Core Concepts

### 2.1 yield, genuinely pausing instead of returning

yield value genuinely pauses the function right there, handing back value, and genuinely remembers exactly where execution stopped for the very next call.

### 2.2 A generator function, genuinely any function using yield

Any function containing yield anywhere inside it genuinely becomes a generator function, calling it genuinely does not run the code yet, it returns a real generator object instead.

### 2.3 A generator object, genuinely already an iterator

A generator object genuinely already implements __iter__ and __next__ automatically, exactly the previous topic's protocol, with none of that code written by hand at all.

### 2.4 Multiple yields, genuinely multiple pause points

A generator function can genuinely contain several yield statements, or one inside a real loop, each next() call genuinely resumes and runs until the very next yield.

| Approach | Genuine Code Needed |
|---|---|
| Previous topic's Countdown class | __init__, __iter__, __next__, all written by hand |
| A countdown generator function | One function, one while loop, one yield |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> **Step-by-step workflow, exactly what a generator genuinely does**
>
> Calling countdown(5) genuinely does not run any code yet, it returns a real generator object.The first next() call genuinely runs until the first yield, returning that value.The function genuinely pauses right there, all its local variables remembered.The next next() call genuinely resumes from that exact paused point, continuing forward.

![next of the generator runs until the next yield then pauses, resumes right there on the following next call](images/python-generator-functions-and-yield/1786105703554-960085877.png)

---

## 4. Architecture & System Design

### 4.1 Lazy evaluation, genuinely computing only when asked

A generator genuinely computes each value only the instant it is actually asked for, exactly the bus conductor never pre-checking every ticket in advance, this lazy, on-demand real behavior is exactly why the final topic in this module covers its memory efficiency.

---

## 5. Examples

### 5.1 A simple example

The previous topic's Countdown class, rewritten as a genuinely short countdown generator function instead.

### 5.2 A slightly bigger example

A generator function yielding an infinite sequence of numbers, genuinely stopped early with a manual break, since it never runs out on its own.

### 5.3 A real-world production example

> **Real-world production example**
>
> A Coimbatore bus company's route-stop generator genuinely yields one stop name at a time as the bus genuinely progresses along its real route, letting a live tracking display update stop by stop, exactly this topic's core pause-and-resume behavior applied to a real, live system.

---

## 6. Code Implementation

Here is the bus route-stop generator from this topic's production example, worked out fully in code.

```python
def route_stops(stops):
    for stop in stops:
        print(f"Bus is approaching: {stop}")
        yield stop

stops = ["Gandhipuram", "RS Puram", "Race Course", "Peelamedu"]

for current_stop in route_stops(stops):
    print(f"  Now boarding at {current_stop}")
```

---

## 7. Libraries & Ecosystem

- No external library is needed, yield is a core built-in Python keyword.
- The previous topic's iterator protocol, __iter__ and __next__, is exactly what a generator function builds automatically underneath.
- Module 19's next topic, generator expressions, offers an even shorter, single-line way to write a simple generator.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Genuinely far shorter than hand-writing __iter__ and __next__, exactly this topic's countdown comparison.
- Naturally pauses and resumes, exactly the bus conductor picking up right where they left off.
- Can genuinely represent an infinite or unknown-length sequence, since values are computed only as needed.

### 8.2 Limitations

- A generator can genuinely only be looped through once, exactly like the previous topic's TicketChecker, a second loop over the same exhausted generator yields nothing at all.
- Debugging a generator's paused, mid-function state can genuinely feel less intuitive than a plain list at first.

### 8.3 Alternatives to consider

For a genuinely small, fixed collection needed multiple times, exactly Module 8's lists, a plain list remains simpler than a generator that can only be consumed once.

---

## 9. Best Practices

- Prefer a generator function over the previous topic's manual __iter__/__next__ class whenever the real logic is genuinely simple enough.
- Remember a generator is genuinely single-use, convert to list() first if it truly needs looping over more than once.
- Use yield inside a real loop for a genuinely large or open-ended sequence, exactly this topic's route stops.

---

## 10. Real Company Usage

Data pipelines at genuinely real companies processing large datasets commonly use generator functions to stream results one at a time, exactly Module 18's for line in file: memory-efficient pattern, generalized here to any real computation.

Live, real-time features, exactly this topic's bus tracking example, commonly use generators to yield one update at a time as new data genuinely becomes available.

---

## 11. Hands-on Project

Let us build a small Fibonacci generator, yielding genuine Fibonacci numbers one at a time, up to a real limit.

```python
def fibonacci_up_to(limit):
    a, b = 0, 1
    while a <= limit:
        yield a
        a, b = b, a + b

print("Fibonacci numbers up to 50:")
for number in fibonacci_up_to(50):
    print(number, end=" ")
print()
```

Run this program and see fibonacci_up_to() genuinely pause after every single yield, resuming exactly where it left off on the very next iteration, exactly this topic's core pause-and-resume idea proven live on a genuinely real, classic sequence.

---

## 12. Production Tips & Debugging

- A generator that genuinely produces nothing the second time it is looped over almost always means it was already fully consumed once already.
- Use list(my_generator()) to genuinely materialize every value at once for debugging, but only on a genuinely known-small generator.
- Remember calling a generator function does not genuinely run any code immediately, only the first next() call does.

> **Common mistake**
>
> Genuinely forgetting a generator can only be iterated once, looping over the exact same generator object twice in a row, the second loop genuinely produces nothing at all, since it was already fully consumed.

---

## 13. Summary

yield genuinely lets a plain function pause and resume, exactly the Coimbatore bus conductor picking up right where they left off, automatically building the previous topic's entire iterator protocol with far less real code.

- A generator function genuinely returns a generator object immediately, running no code until the first next() call.
- Each yield genuinely pauses execution, remembering every local variable for the very next resume.
- The next topic, generator expressions, covers an even more compact, single-line way to write a genuinely simple generator.
