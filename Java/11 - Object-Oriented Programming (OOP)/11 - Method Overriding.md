# Method Overriding

*Java › Object-Oriented Programming (OOP)*

Source: https://algorithmxlr8.io/languages/java/module-11-object-oriented-programming-oop/method-overriding

**Method overriding** was introduced briefly in the Polymorphism topic as the mechanism that makes runtime polymorphism possible at all. It deserves a closer look on its own, since Java enforces a precise set of rules around exactly when a method is genuinely overriding an inherited one, and when it silently is not.

This topic covers what overriding actually requires, why the @Override annotation matters so much in practice, the four rules Java enforces on a valid override, a quick recap of how overriding differs from overloading, and how dynamic method dispatch ties everything back to the object's real runtime type.

---

## 1. What Is Method Overriding

**Method overriding** happens when a subclass provides its own implementation of a method it already inherited from its superclass, using the exact same name and parameter list. From that point forward, calling the method on an object of that subclass runs the subclass's version instead of the inherited one.

Below, Dog overrides Animal's makeSound(), replacing the generic implementation with its own. Any Dog object now always runs Dog's version of makeSound(), regardless of what type of reference happens to be used to call it.

```java
class Animal {
    void makeSound() {
        System.out.println("Some generic animal sound");
    }
}

class Dog extends Animal {
    @Override
    void makeSound() {
        System.out.println("Woof!");
    }
}
```

![Animal declares a generic makeSound method, and Dog overrides it with its own Woof implementation](images/method-overriding/1784275049159-773103581.png)

*Overriding replaces an inherited method's behavior for one specific subclass.*

| Rule | What It Requires |
|---|---|
| Method signature | Same name, same parameter types, same order as the superclass method |
| Return type | Identical, or a covariant subtype of the superclass method's return type |
| Visibility | Same or wider than the superclass method, never narrower |
| Checked exceptions | Same, narrower, or none at all, never new or broader ones |

---

## 2. The @Override Annotation

The **@Override** annotation is not required by the Java language to make an override actually work, but it is strongly recommended on every single override without exception. It asks the compiler to verify that a method with a matching signature genuinely exists on the superclass or an implemented interface, and to report an error immediately if it does not.

Without it, a small typo becomes a silent, dangerous bug. Below, makeSond() looks intentional, but since it does not match any method on Animal, Java simply treats it as a brand new, unrelated method that Dog happens to define. Calling makeSound() through an Animal reference still runs Animal's original version, and the typo goes completely unnoticed.

```java
class Dog extends Animal {
    // Missing @Override, and this is a typo, not an override
    void makeSond() {
        System.out.println("Woof!");
    }
}

Animal a = new Dog();
a.makeSound(); // still prints "Some generic animal sound": makeSond() was never called
```

![Without @Override a typo silently compiles as a new method, while with @Override the compiler catches the same typo immediately](images/method-overriding/1784275051024-961661438.png)

*@Override turns a silent bug into an immediate, obvious compile error.*

> **Add @Override to every intended override, with no exceptions**
>
> The annotation costs nothing at runtime and catches an entire category of mistakes at compile time instead of leaving them to be discovered later as confusing runtime behavior. Most teams treat a missing @Override on an intended override as a code review flag.

---

## 3. Rule: Matching Signature and Covariant Return Types

The overriding method's **signature**, its name plus the number, order, and types of its parameters, must match the superclass method exactly. Changing the parameter list at all does not produce an override, it produces an entirely separate overloaded method instead, covered in its own dedicated topic.

The return type must be identical, or, since Java 5, it may be a **covariant return type**: a subtype of whatever the superclass method declared. Below, Animal's reproduce() returns Animal, while Dog's override returns the more specific Dog type. This is legal precisely because a Dog is always a valid Animal, so nothing about the superclass's contract is broken.

```java
class Animal {
    Animal reproduce() {
        return new Animal();
    }
}

class Dog extends Animal {
    @Override
    Dog reproduce() { // covariant return type: Dog is a subtype of Animal
        return new Dog();
    }
}
```

![Animal.reproduce returns Animal, while Dog.reproduce returns the more specific Dog type](images/method-overriding/1784275052516-177180543.png)

*A covariant return type narrows the result to a subtype, without breaking the superclass's contract.*

> **Covariant return types have been legal since Java 5**
>
> Before Java 5, an overriding method had to return the exact same type as the superclass method, with no exceptions. Covariant return types loosened that rule specifically for reference types, letting an override promise a more specific, more useful result to its callers.

---

## 4. Rule: Visibility and Checked Exceptions

An overriding method can never reduce the **visibility** it inherited from the superclass method, though it is always free to widen it. A protected method can be overridden as protected or public, but never as private or default (package-private) visibility, since that would let a caller who could reach the superclass method suddenly lose access through the subclass.

```java
class Animal {
    protected void makeSound() {
        System.out.println("Some generic sound");
    }
}

class Dog extends Animal {
    @Override
    public void makeSound() { // allowed: public is wider than protected
        System.out.println("Woof!");
    }

    // @Override
    // private void makeSound() {} // compile error: cannot reduce visibility
}
```

![Widening protected to public is allowed, while narrowing protected to private is blocked by the compiler](images/method-overriding/1784275053916-901433497.png)

*Visibility can only stay the same or get wider on an override, never narrower.*

A similar restriction applies to **checked exceptions**. An overriding method may declare the same checked exceptions as the superclass method, a narrower subtype of them, or none at all, but it can never declare a new checked exception or a broader one than the superclass method already committed to.

```java
class Animal {
    void eat() throws java.io.IOException {
    }
}

class Dog extends Animal {
    @Override
    void eat() throws java.io.FileNotFoundException { // allowed: a narrower checked exception
    }

    // @Override
    // void eat() throws Exception {} // compile error: a broader checked exception
}
```

![Overriding with a narrower checked exception is allowed, while overriding with a broader checked exception is blocked](images/method-overriding/1784275055382-476221048.png)

*A checked exception on an override can only shrink, never grow, beyond what the superclass declared.*

> **Unchecked exceptions are completely exempt from this rule**
>
> An overriding method can freely declare or throw any unchecked exception, any subclass of RuntimeException, no matter what the superclass method declared, since the compiler never forces callers to handle unchecked exceptions in the first place. This restriction applies only to checked exceptions.

---

## 5. Overriding vs Overloading: A Quick Recap

These two terms sound similar and use the same @Override style annotation habits, but they solve completely different problems. **Overriding** redefines an inherited method's behavior in a subclass using the exact same signature. **Overloading** defines several methods with the same name but different parameter lists within the very same class, letting one method name be called in more than one way.

| Aspect | Overriding | Overloading |
|---|---|---|
| Relationship | Between a superclass and a subclass | Within the same class |
| Signature | Same name and same parameters | Same name, different parameters |
| Decided by | The object's actual type, at runtime | The argument types, at compile time |
| Purpose | Redefine inherited behavior | Offer several ways to call related logic |

> **See the dedicated Method Overloading topic for the full picture**
>
> That topic covers how Java chooses among several overloaded versions of the same method name, including exactly how it resolves ambiguous calls when more than one overload could technically apply.

---

## 6. Dynamic Method Dispatch: Why Overriding Matters

Everything about overriding leads to one payoff, covered in full in the Polymorphism topic: **dynamic method dispatch**. When an overridden method is called through a superclass reference, Java chooses which version actually runs based on the object's real runtime type, never the declared type of the reference used to call it.

Below, the reference variable is declared as Animal, yet calling makeSound() on it still runs Dog's overridden version, because the object underneath genuinely is a Dog. This is exactly what overriding exists to enable: code written once against a superclass type keeps producing the correct, specific behavior for whatever subclass actually gets used.

```java
Animal ref = new Dog();
ref.makeSound(); // prints "Woof!": dispatch is based on the real object, not the declared type
```

![Animal ref is assigned a Dog object, and calling makeSound on it dispatches to Dog's overridden version at runtime](images/method-overriding/1784275056799-504794612.png)

*The declared type never decides which override runs, only the object's real type does.*

> **Static methods are hidden, never overridden**
>
> A static method with the same signature on a subclass does not override the superclass version at all, it hides it instead. Which one runs is decided by the declared reference type at compile time, not by the object's runtime type, so static methods never participate in dynamic dispatch the way instance methods do.

---

## 7. Key Takeaways

- **Method overriding** lets a subclass redefine an inherited method's behavior using the exact same name and parameter list.
- Always add **@Override** to an intended override, it turns silent, hard to find typo bugs into immediate compile errors.
- A valid override must keep the same signature, and may use a **covariant return type**, a subtype of the superclass method's return type.
- An override can never reduce visibility below the superclass method's, and can never declare a new or broader **checked exception**.
- Overriding redefines behavior between a superclass and a subclass, while overloading defines several same-named methods within one class, a distinction covered fully in its own topic.
- **Dynamic method dispatch** is the entire reason overriding matters: Java always runs the overridden version that matches the object's real runtime type, never the declared reference type.
