# What if a singleton must be thread safe?

*LLD › Concurrency*

Difficulty: **Easy** · Read: 10 min · Tags: singleton, concurrency, designpattern

> Creating exactly one shared instance safely under concurrency with eager init, double checked locking, or a holder.

Source: https://algorithmxlr8.io/system-design-scenario/lld-singleton-thread-safe

#### **Interviewer:**

What if you need a singleton that is safe when many threads use it?

#### **Himanshu:**

A singleton is a class that should have exactly one instance shared across the whole application, like a configuration or a connection pool. The trouble appears under concurrency: if two threads both find the instance missing and both create it at the same time, you can end up with two instances, which defeats the whole purpose.

The danger is the moment of creation:

- two threads check at once, both see no instance yet
- both create one, so you get two objects instead of one
- different parts of the app then use different instances

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine an office that should have exactly one master key. If two people both notice there is no master key and both go get one cut at the same time, now there are two master keys floating around, and the whole point of having a single controlled key is lost.

The master key is the single instance, and two people cutting it at once is the race during creation.

#### **Interviewer:**

How do you make it thread safe?

#### **Himanshu:**

There are a few solid approaches, depending on whether creation is cheap or expensive.

- eager creation: build the single instance at class load time, before any thread races, so there is nothing to synchronize
- double checked locking: check if the instance exists, and only lock and create it if it does not, checking again inside the lock
- a static holder: rely on the language guarantee that a class is loaded once, so the instance is created safely on first use

#### **Interviewer:**

Can you explain double checked locking?

#### **Himanshu:**

Yes. We first check if the instance already exists without locking, because most of the time it does and we want that fast path. Only if it is missing do we take a lock, and inside the lock we check again, because another thread may have created it while we waited. If it is still missing, we create it. The second check is what prevents two threads from both creating it. The shared field must also be marked so its value is visible to all threads immediately.

#### **Interviewer:**

When would you pick each approach?

#### **Himanshu:**

- use eager creation when the instance is cheap and always needed
- use double checked locking or a holder when creation is expensive and you want it only on first use
- the static holder is often the cleanest, since the language handles the safety
- in many modern stacks, a single instance managed by a framework container is simpler still

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

A thread safe singleton must guarantee exactly one instance even when many threads create it at the same time.

My approach is to:

- use eager creation when the object is cheap and always needed
- use double checked locking when creation is expensive and should be lazy
- prefer a static holder for clean, language guaranteed safety
- make the shared instance field visible to all threads

The key idea is to make creation happen exactly once, either before any race or behind a careful double check.
