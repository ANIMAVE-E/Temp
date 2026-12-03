# What if you must change an API without breaking clients?

*HLD › API*

Difficulty: **Medium** · Read: 10 min · Tags: versioning, compatibility, api

> Evolving an API safely with versioning, backward compatible changes, and a clear deprecation path.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-api-breaking-change

#### **Interviewer:**

What if you must change an API that many clients already depend on?

#### **Himanshu:**

Once an API is public, clients build on its exact shape, so changing it carelessly breaks them. The challenge is to evolve the API, add fields, change behaviour, remove old parts, without forcing every client to update at the same moment. The guiding principle is backward compatibility: existing clients should keep working even as the API moves forward.

A change is dangerous when it:

- removes or renames a field clients rely on
- changes the type or meaning of an existing field
- makes a previously optional input required

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Think of a power socket standard in a country. Millions of devices are built for it. You cannot just change the socket shape overnight, or every existing device stops working. If a new standard is needed, you introduce it alongside the old one and give people time to switch, often with adapters in between.

The API is the socket and the clients are the devices. You add the new shape without ripping out the old one.

#### **Interviewer:**

How do you make safe, backward compatible changes?

#### **Himanshu:**

Many changes can be done without breaking anyone if you only add, never remove or repurpose.

- add new fields instead of changing existing ones, and let clients ignore what they do not know
- keep old fields working even after introducing better ones
- make new inputs optional with sensible defaults
- never change the meaning of an existing field, introduce a new one instead

#### **Interviewer:**

What about changes that truly cannot stay compatible?

#### **Himanshu:**

For changes that genuinely break the contract, I would version the API, for example a v1 and a v2, and run both side by side. New clients use v2, existing clients stay on v1 until they migrate. The version can live in the URL or in a header. This lets the new design move forward while the old one keeps serving existing clients.

#### **Interviewer:**

How do you eventually retire the old version?

#### **Himanshu:**

With a clear deprecation process, not a sudden shutdown.

- announce the deprecation and a timeline well in advance
- mark the old version as deprecated in responses and documentation
- monitor who is still using it so you know the real impact
- remove it only after usage drops and the deadline passes

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

Changing a public API safely means letting it evolve without breaking the clients already built on it.

My approach is to:

- prefer backward compatible changes: add fields, keep old ones, make new inputs optional
- never change the meaning of an existing field
- version the API and run versions side by side for truly breaking changes
- deprecate old versions on a clear, announced timeline before removing them

The key idea is to add alongside the old behaviour and give clients time, rather than changing the contract under them.
