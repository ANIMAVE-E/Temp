# What if object creation is extremely expensive?

*LLD › Design Patterns*

Difficulty: **Medium** · Read: 8 min · Tags: object-pool, flyweight, factory

> Object Pool pattern, Flyweight for shared state, lazy initialization, and prototype cloning.

Source: https://algorithmxlr8.io/system-design-scenario/lld-expensive-object-creation

#### **Interviewer:**

What if object creation is extremely expensive?

#### **Himanshu:**

If object creation is extremely expensive, then creating new objects repeatedly can slow down the application and increase memory pressure significantly.

This becomes a problem especially in high-scale systems where millions of objects may be created every second.

As a result:

- CPU usage increases
- Garbage Collection becomes heavier
- latency may increase
- application throughput may reduce

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an application processing millions of image requests.

Suppose every request creates a large image-processing object that:

- loads heavy configuration
- allocates large memory
- initializes expensive resources

Now if the application creates this object repeatedly for every request, performance becomes very slow.

The system spends more time creating and destroying objects instead of actually processing requests efficiently.

#### **Interviewer:**

Why is expensive object creation harmful?

#### **Himanshu:**

Because object creation is not free.

Large or complex objects may require:

- memory allocation
- resource initialization
- database connections
- file loading
- network setup

If this happens repeatedly under high traffic, system resources get wasted quickly.

#### **Interviewer:**

So how do companies solve this problem?

#### **Himanshu:**

One common solution is object reuse.

Instead of creating expensive objects repeatedly, systems reuse existing objects whenever possible.

For example:

- connection pools
- thread pools
- reusable buffers

follow this idea.

#### **Interviewer:**

Can object pooling help?

#### **Himanshu:**

Yes.

Object pooling is commonly used when object creation is expensive.

Instead of destroying objects after use, the system keeps them in a pool and reuses them later.

This reduces:

- allocation overhead
- GC pressure
- initialization cost

and improves performance significantly.

#### **Interviewer:**

Can Singleton pattern help too?

#### **Himanshu:**

Sometimes yes.

If only one shared instance is needed across the application, Singleton can avoid repeated object creation.

For example:

- configuration managers
- logging systems
- cache managers

often use shared instances instead of creating new objects repeatedly.

#### **Interviewer:**

Are there risks with object pooling?

#### **Himanshu:**

Yes.

If pooling is not designed carefully:

- memory usage may increase
- stale state may leak between requests
- synchronization overhead may appear

So pooling should only be used when object creation is actually expensive enough to justify it.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I saw situations where repeatedly creating heavy objects under high traffic increased memory usage and GC pauses significantly.

We improved performance by reusing objects, optimizing initialization logic, and reducing unnecessary allocations.

After that, latency and resource consumption improved noticeably.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Object creation is easy, but at large scale even small inefficiencies become expensive.

So systems should always think carefully about memory allocation, object lifecycle, and reuse strategies when building high-performance applications.
