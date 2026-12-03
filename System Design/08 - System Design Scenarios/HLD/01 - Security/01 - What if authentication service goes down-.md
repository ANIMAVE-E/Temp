# What if authentication service goes down?

*HLD › Security*

Difficulty: **Hard** · Read: 10 min · Tags: auth, jwt, degraded-mode

> JWT local validation without auth server, cached session fallback, read-only degraded mode, and auth service HA design.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-auth-service-down

#### **Interviewer:**

What if the authentication service goes down?

#### **Himanshu:**

If the authentication service goes down, then users may not be able to log in or access protected APIs.

Since many systems depend on authentication before processing requests, the outage can affect the entire application very quickly.

As a result:

- login requests may fail
- APIs may reject users
- sessions may expire without renewal
- dependent services may stop working properly

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application where every API request first validates the user token through a central authentication service.

Now suppose the auth service suddenly becomes unavailable.

Even though:

- product service is healthy
- payment service is healthy
- order service is healthy

users still cannot access those services because authentication checks fail first.

So the entire platform may appear down from the user’s perspective even though most backend systems are still running.

#### **Interviewer:**

Why is authentication service considered so critical?

#### **Himanshu:**

Because it usually sits at the entry point of the system.

Almost every protected request depends on:

- login validation
- token verification
- session management
- permission checks

So if authentication fails, many downstream services become inaccessible too.

#### **Interviewer:**

So how do companies handle this situation?

#### **Himanshu:**

One important approach is high availability.

Authentication services are usually deployed across:

- multiple servers
- multiple regions
- load-balanced clusters

so failure of one instance does not stop the entire service.

#### **Interviewer:**

Can caching help here?

#### **Himanshu:**

Yes.

For example, JWT-based systems often validate tokens locally without calling the auth service every time.

This reduces dependency on real-time authentication checks and improves resilience.

Some systems also cache session or token validation results temporarily.

#### **Interviewer:**

What happens to already logged-in users if auth service fails?

#### **Himanshu:**

In many systems, existing sessions continue working temporarily because tokens are already issued.

For example, JWT tokens may remain valid until expiration.

So already authenticated users may continue using the platform, while new logins or token refresh operations fail.

#### **Interviewer:**

Can fallback mechanisms help?

#### **Himanshu:**

Yes.

Some systems degrade gracefully during auth failures.

For example:

- allowing limited read-only access
- using cached permissions temporarily
- delaying non-critical authentication checks

But this must be handled very carefully because security should never be compromised unnecessarily.

#### **Interviewer:**

Have you seen similar issues in real projects?

#### **Himanshu:**

Yes.

I saw situations where authentication dependencies became temporarily slow, which increased API latency across multiple services.

We improved resilience by reducing unnecessary auth calls, caching token validations, and adding proper timeout and retry handling.

After that, the system became much more stable during auth-related issues.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Authentication services are extremely critical dependencies in modern distributed systems.

If they fail, the impact can spread across the entire platform very quickly.

So systems should always design authentication with high availability, caching, redundancy, and graceful degradation to reduce the impact of outages.
