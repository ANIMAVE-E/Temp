# Why should containers avoid writing to their writable layer for persistent data

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-why-should-containers-avoid-writing-to-their-writable-layer-for-persistent-data

#### **Interviewer:**

Why should containers avoid writing persistent data to their own writable layer?

#### **Himanshu:**

Because that layer is tightly coupled to the container's own lifecycle. It disappears entirely the moment the container is removed.

Anything written there that needs to survive a redeploy or a crash recovery is at real risk of simply being lost.

#### **Interviewer:**

Is there also a performance reason to avoid it beyond just the persistence risk?

#### **Himanshu:**

Yes. The writable layer sits on top of a union filesystem. Writes there generally have more overhead than writes to a volume.

For write heavy workloads that overhead can be measurable.

One more reason beyond persistence to route real data through a volume rather than the container's own writable layer.

#### **Interviewer:**

What is the actual practical guidance here? What should live in the writable layer versus a volume?

#### **Himanshu:**

- The writable layer is fine for truly temporary disposable data like cache files that can be safely regenerated
- Anything the application needs to survive a container restart belongs in a volume
- Configuration or secrets that should not be baked into the image belong in a volume or an environment variable

The general rule is if losing this data would hurt it does not belong in the writable layer.

#### **Interviewer:**

How does this principle connect to the broader idea of containers being stateless and disposable?

#### **Himanshu:**

It is really the same idea from a different angle.

A container should be freely killable and replaceable at any moment without real consequence.

If a container accumulates important state only in its own writable layer it stops being truly disposable.

Keeping real state external in a volume or an external data store is what lets you treat containers as disposable in practice.

#### **Interviewer:**

Have you seen a real incident caused by important data ending up only in a container's writable layer?

#### **Himanshu:**

Yes. An application had been caching computed results directly to its own local writable layer instead of a shared cache store.

It seemed to work fine for a long time.

A routine deploy replaced that container with a fresh one and the entire accumulated cache vanished instantly.

It caused a sudden spike in load as everything had to be recomputed from scratch right at the time of the deploy.

Moving that cache to an external store shared across container instances fixed it.
