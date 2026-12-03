# What is the difference between eager and lazy image pulling policies

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-eager-and-lazy-image-pulling-policies

#### **Interviewer:**

What is the actual difference between eager and lazy image pulling policies?

#### **Himanshu:**

An eager or always pull policy fetches the image fresh from the registry every single time a container starts.

A lazy or if not present policy only fetches the image if it is not already present locally reusing whatever is cached.

#### **Interviewer:**

Why would you want the eager always fresh pull behavior given it sounds slower than reusing what is cached?

#### **Himanshu:**

Correctness specifically when using a mutable tag like latest.

An eager pull guarantees you get whatever the tag currently points at rather than a potentially stale cached version.

#### **Interviewer:**

And why would you prefer the lazy behavior instead in the more common typical case?

#### **Himanshu:**

Speed. Avoiding an unnecessary network pull whenever the exact needed image already exists locally.

- For an immutable digest pinned or specific version tagged image lazy pulling is completely safe
- For a mutable tag like latest lazy pulling risks silently using stale content
- This is exactly why immutable specific version tags are recommended for production

#### **Interviewer:**

Does this connect back to the earlier point about avoiding mutable tags like latest in production more broadly?

#### **Himanshu:**

Yes directly. Once you are consistently using immutable tags everywhere the eager versus lazy distinction stops mattering as much.

The need for eager pulling really only arises because of mutable tags.

#### **Interviewer:**

Have you had to deliberately choose a pull policy for a real service?

#### **Himanshu:**

Yes. Our production deployments use specific version tags exclusively with a lazy pull policy since immutability already guarantees correctness.

Only in a narrow CI testing context where we deliberately use a mutable tag do we explicitly set an eager pull policy.
