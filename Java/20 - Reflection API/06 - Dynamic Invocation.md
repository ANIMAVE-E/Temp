# Dynamic Invocation

*Java › Reflection API*

Source: https://algorithmxlr8.io/languages/java/module-20-reflection-api/dynamic-invocation

Every topic in this module has been building toward one capability: calling a method on an object whose exact type the code calling it does not, and cannot, know at compile time. Class Object supplied the starting point, Inspecting Classes read structure, Accessing Methods and Accessing Fields reached members, and Creating Objects Dynamically built instances without ever writing new SomeClass() in source.  
This last topic puts all of it to work at once, and then steps back to ask the honest questions: who actually relies on this in real software, what does it cost, and when is it simply the wrong tool.

---

## 1. What This Module Built, One Piece at a Time

Each earlier topic answered one narrow question about java.lang.reflect, and each one assumed the pieces before it were already available. Laid end to end, they form a single, complete pipeline: given nothing but a type's name or a Class object, reflection can describe that type, find its members, build an instance of it, and finally call things on that instance, without any of it being decided at compile time.

![Class Object leads to Inspecting Classes, then to Accessing Methods and Fields, then to Creating Objects Dynamically, then to Dynamic Invocation](images/dynamic-invocation/1784367305722-308701266.png)

*Five topics, one continuous pipeline, ending exactly where this topic starts.*

---

## 2. Discover, Then Invoke

The core move behind everything a framework does with reflection is short: given only an **Object** reference, whose real type is unknown at compile time, call getClass() to find what it really is, call getMethod() on that to find a method by name, then call invoke() to actually run it.  
No line of this code ever names the real class. A single small utility can run this sequence for any object and any method name at all.

```java
import java.lang.reflect.Method;

public static Object invokeByName(Object target, String methodName, Object... args) throws Exception {
    Class<?>[] paramTypes = new Class<?>[args.length];
    for (int i = 0; i < args.length; i++) {
        paramTypes[i] = args[i].getClass();
    }
    Method method = target.getClass().getMethod(methodName, paramTypes);
    return method.invoke(target, args);
}
```

![An object of unknown real type has its class found with getClass, its method found with getMethod, and that method invoked, all without the real type ever being named](images/dynamic-invocation/1784367307614-470374424.png)

*getClass, getMethod, and invoke, chained together, is the entire idea.*

> **Deriving Parameter Types from getClass Has a Real Limitation**
>
> Using args[i].getClass() to guess a method's parameter types works cleanly for reference types, but breaks down for primitives: a method declared as raiseSalary(double percent) will not be found by getMethod using Double.class, the boxed wrapper getClass() actually returns. Real frameworks handle this with more careful type matching, checking assignability and known boxing rules rather than relying on an exact getClass() match.

---

## 3. A Real Example: A Generic Command Dispatcher

Combining getDeclaredConstructor().newInstance() from Creating Objects Dynamically with getDeclaredMethods() and invoke() from Accessing Methods builds something genuinely recognizable: a tiny test runner, scanning a class for methods that look like tests and running each one.

```java
import java.lang.reflect.Method;
import java.lang.reflect.InvocationTargetException;

class Calculations {
    public void testAddition() {
        if (2 + 2 != 4) throw new AssertionError("Addition failed");
    }
    public void testSubtraction() {
        if (5 - 3 != 2) throw new AssertionError("Subtraction failed");
    }
}

public class MiniTestRunner {
    public static void main(String[] args) throws Exception {
        Class<?> testClass = Calculations.class;
        Object instance = testClass.getDeclaredConstructor().newInstance();

        for (Method method : testClass.getDeclaredMethods()) {
            if (method.getName().startsWith("test")) {
                try {
                    method.invoke(instance);
                    System.out.println(method.getName() + ": PASS");
                } catch (InvocationTargetException ex) {
                    System.out.println(method.getName() + ": FAIL, " + ex.getCause().getMessage());
                }
            }
        }
        // Output:
        // testAddition: PASS
        // testSubtraction: PASS
    }
}
```

![Calculations.class is instantiated reflectively, its methods are listed, filtered down to names starting with test, and each one is invoked and reported as PASS or FAIL](images/dynamic-invocation/1784367309187-315258671.png)

*This is, in miniature, exactly what a real test runner does.*

---

## 4. How Spring and JUnit Actually Use This

MiniTestRunner above is not a simplified metaphor, it is genuinely the same shape of thing **JUnit** does at its core: scan a class for methods carrying the @Test annotation, using isAnnotationPresent exactly as covered in Reflection with Annotations, construct the test class reflectively, and invoke each annotated method, catching and reporting whatever it throws.  
**Spring**'s dependency injection container follows the same shape one layer up: scan classes for annotations like @Component, reflectively construct each one with getDeclaredConstructor().newInstance() or a chosen constructor, then reflectively set fields marked @Autowired using Field.set with setAccessible, exactly as covered in Accessing Fields, wiring dependencies into objects that application code never constructs directly with new.

![Both Spring and JUnit scan for an annotation, reflectively instantiate the class, and then either inject its fields or invoke its annotated method](images/dynamic-invocation/1784367310745-648287243.png)

*Two very different frameworks, built on the same handful of reflection calls this module covered.*

> **Real Frameworks Cache These Lookups Aggressively**
>
> Neither Spring nor JUnit re-runs getDeclaredMethods or re-resolves an annotation on every single request or every single test run. The scanning happens once, typically at startup, and the resulting Method, Field, and Constructor objects are kept and reused, precisely because, as covered earlier in this module, these lookups involve real work and are not free to repeat.

---

## 5. The Performance Cost of Reflection

Reflective calls are genuinely slower than the equivalent direct code, for a few concrete reasons: every reflective call performs an access check unless setAccessible has bypassed it, primitive arguments and return values get boxed and unboxed on the way through Object, and a reflective call site has historically been much harder for the JIT compiler to inline than a direct method call.  
Modern JVMs have narrowed this gap substantially, a frequently executed reflective call site can eventually be replaced internally with a generated accessor that runs closer to native speed, but a reflective call still carries measurably more overhead than a direct one, especially the first several times it runs.

| Aspect | Direct Call | Reflective Call |
|---|---|---|
| Access checking | Resolved once, at compile and verify time | Performed on every call, unless setAccessible bypassed it |
| Primitive arguments | Passed natively, no boxing | Boxed into Object on the way in, unboxed on the way out |
| JIT inlining | Can usually be inlined at a hot call site | Historically harder to inline, though modern JVMs improve this over repeated calls |
| Typical home | Ordinary application business logic | Framework internals, test runners, tooling, infrequent generic dispatch |

![A direct call runs immediately and can be inlined by the JIT, while a reflective call performs an access check and boxes primitive arguments before running](images/dynamic-invocation/1784367312358-113245477.png)

*Reflection is not free, the extra steps are real, even if modern JVMs soften them.*

> **Do Not Fear Reflection, Just Do Not Put It in a Tight Hot Loop**
>
> The cost of a single reflective call, scanning a class at application startup, invoking one test method, wiring one dependency, is not something ordinary applications need to worry about. It becomes a real concern specifically inside code that runs millions of times per second, where the accumulated overhead of access checks and boxing genuinely adds up.

---

## 6. When to Reach for Reflection, and When It Is Overkill

Reflection solves exactly one problem well: calling code on a type that is not known until the program is already running. When the set of types involved is fixed and known ahead of time, an interface and ordinary polymorphism solve the same shape of problem with no runtime overhead, full compile time checking, and full IDE support, refactoring tools can track a normal method call in a way they cannot track a string passed to getMethod.

| Reach for Reflection | Prefer Direct Code and Polymorphism |
|---|---|
| A plugin system loading classes named in a config file | A fixed set of known subclasses implementing a shared interface |
| A test runner discovering annotated test methods | Calling a method you already know the name and type of |
| A serialization library mapping arbitrary object fields to JSON | Business logic where the type is always known while writing the code |
| A dependency injection container wiring beans generically | A simple factory or switch statement over a small, fixed set of types |

![If the exact type is known at compile time, ordinary polymorphism is the right tool, reflection earns its keep only when the type is known solely as configuration or annotation data](images/dynamic-invocation/1784367313926-652305976.png)

*The deciding question is simple: is the type known while the code is being written, or only once the program is running.*

---

## 7. Key Takeaways

- Dynamic invocation is getClass, getMethod, and invoke chained together, calling a method on an object without ever naming its real type in source.
- A generic test runner, invoking methods discovered by name and reporting PASS or FAIL, is genuinely the same shape of thing JUnit does under the hood, and dependency injection containers like Spring follow the same pattern to construct and wire beans.
- Reflective calls carry real, measurable overhead, from access checks, from boxing primitive values, and from being historically harder for the JIT to inline, though modern JVMs narrow this gap over repeated calls.
- Frameworks that rely on reflection heavily almost always cache the Method, Field, and Constructor objects they resolve, rather than repeating the lookup on every call.
- Reflection earns its place when the type truly is not known until runtime, configuration driven plugins, test discovery, generic serialization, dependency injection, and is overkill whenever an interface and ordinary polymorphism already solve the problem.
- This closes out **Module 20, Reflection API**: from a single Class object, through inspecting structure, reaching methods and fields, constructing instances, to finally invoking code on a type known only at runtime.
