# GrantedAuthority

*Spring Boot & Microservices › Spring Security Fundamentals*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-11-spring-security-fundamentals/spring-boot-microservices-a-to-z-grantedauthority

*GrantedAuthority is the simple interface representing exactly one permission or role attached to an authenticated caller.*

![An authentication mechanism determining held permissions wrapping each as a GrantedAuthority attached to Authentication for comparison during authorization](../images/spring-boot-microservices-a-to-z-grantedauthority/1787984102191-344416237.png)

---

## 1. What is GrantedAuthority?

GrantedAuthority is the simple interface representing exactly one permission or role attached to an authenticated caller.

It exposes a single method getAuthority returning that permission as a plain string.

SimpleGrantedAuthority is the straightforward default implementation most applications use.

Every authorization decision covered earlier in this module ultimately compares against a collection of these exact objects.

> 💡 **Definition**
> 
> GrantedAuthority is the minimal interface representing one single permission or role held by an authenticated caller exposed as a plain string.

---

## 2. Why GrantedAuthority Matters

Authorization checks need something concrete to compare against beyond just knowing who a caller is.

GrantedAuthority objects are that concrete thing. Each one represents exactly one specific capability a caller has been granted.

### What Granted Authority Represents

- One single specific permission or role attached to an authenticated caller
- The raw comparison unit every authorization rule ultimately checks against
- A value populated during authentication rather than decided at authorization time
- A foundation the upcoming roles and permissions concepts both build directly on

---

## 3. Analogy: Individual Merit Badges On A Scout's Sash

Think of GrantedAuthority like one individual merit badge earned and sewn onto a scout's sash representing one specific capability.

> 💡 **Analogy**
> 
> Each badge on the sash represents exactly one thing that scout has proven they can do. Looking at the whole sash tells anyone exactly what that scout is qualified for at a glance. A caller's full set of GrantedAuthority objects works the exact same way.

![A scout's sash carrying individual merit badges each representing one specific capability visible at a glance](../images/spring-boot-microservices-a-to-z-grantedauthority/1787984103744-24518770.png)

---

## 4. Core Concepts

A small handful of specific ideas describe exactly what a GrantedAuthority is and how it is conventionally named.

### 4.1 The GrantedAuthority Interface

GrantedAuthority exposes just one method getAuthority returning the granted permission as a plain string value.

### 4.2 SimpleGrantedAuthority

SimpleGrantedAuthority is the default straightforward implementation most applications use to represent a single authority.

### 4.3 The ROLE_ Prefix Convention

Authorities intended to represent a role conventionally carry a ROLE_ prefix distinguishing them from plain permission style authorities.

### 4.4 Where Authorities Come From

Authorities are typically populated by a UserDetailsService or extracted from token claims depending on the authentication mechanism.

| Authority String | Typical Meaning |
|---|---|
| ROLE_ADMIN | A role style authority following the ROLE_ prefix convention |
| READ_PRODUCTS | A plain permission style authority with no role prefix |

![A ROLE_ADMIN role prefixed authority and a READ_PRODUCTS plain permission authority both carrying their own represented meaning](../images/spring-boot-microservices-a-to-z-grantedauthority/1787984104677-476325888.png)

---

## 5. How It Works

Every caller's authorities are established once during authentication and simply reused for every check afterward.

That consistent single population point is what keeps authorization checks fast and predictable.

1. An authentication mechanism determines which permissions a caller holds
2. Each permission is wrapped as its own GrantedAuthority object
3. The full collection is attached to the resulting Authentication object
4. Authorization checks later compare against that exact same collection

![Held permissions determined wrapped as GrantedAuthority objects attached to Authentication and compared by authorization checks](../images/spring-boot-microservices-a-to-z-grantedauthority/1787984106115-588161458.png)

---

## 6. Architecture & Components

GrantedAuthority itself stays deliberately minimal while surrounding infrastructure handles populating and comparing it.

That minimalism is exactly what lets it fit cleanly into so many different authentication mechanisms.

- The GrantedAuthority interface defining the minimal contract
- SimpleGrantedAuthority as the common default implementation
- The Authentication object holding the full collection of granted authorities
- UserDetailsService or a token parser responsible for populating that collection

---

## 7. Setup & Configuration

No extra dependency is required beyond the spring-boot-starter-security earlier in this module.

**java**

```java
GrantedAuthority authority = new SimpleGrantedAuthority("ROLE_ADMIN");
```

This simple constructor call is enough to represent a single granted authority anywhere it is needed.

---

## 8. Basic Implementation

Creating a small set of granted authorities manually.

**java**

```java
List<GrantedAuthority> authorities = List.of( new SimpleGrantedAuthority("ROLE_ADMIN"), new SimpleGrantedAuthority("READ_PRODUCTS"));
```

Reading a caller's granted authorities back out of the current Authentication.

**java**

```java
Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
Collection<? extends GrantedAuthority> authorities = authentication.getAuthorities();
```

---

## 9. Advanced Concepts

The exact same underlying authority string can be checked in two subtly different ways depending on which method is called.

External identity providers also often supply authorities in their own particular format that needs deliberate translation.

### 9.1 Roles Versus Plain Permissions

hasRole automatically adds the ROLE_ prefix before comparing while hasAuthority compares the raw string exactly as stored.

![An authorization check calling hasRole which adds the ROLE_ prefix automatically compared to hasAuthority which matches the stored string exactly](../images/spring-boot-microservices-a-to-z-grantedauthority/1787984107660-291332561.png)

### 9.2 Deriving Authorities From External Claims

OAuth2 and JWT based authentication often derive GrantedAuthority objects directly from token scopes or claims rather than a local database.

---

## 10. Practical / Real-World Usage

GrantedAuthority objects appear as the foundation behind every authorization decision covered earlier in this module.

- UserDetailsService populating authorities from a user's stored roles in a database
- JWT filters converting token scopes into GrantedAuthority objects at request time
- Authorization rules checking for one specific authority among many a caller holds

![A user login loading a UserDetailsService that populates authorities from a database producing an authenticated caller with authorities](../images/spring-boot-microservices-a-to-z-grantedauthority/1787984109360-156848902.png)

---

## 11. Error Handling & Troubleshooting

Most granted authority problems come from a subtle mismatch between what was stored and what a check expects.

| Problem | Likely Cause | Fix |
|---|---|---|
| A hasRole check always fails despite the caller holding the expected authority | The stored authority was missing its required ROLE_ prefix | Add the ROLE_ prefix or switch to hasAuthority for the plain string |
| An authenticated caller has an empty authorities collection | The authentication mechanism never populated any GrantedAuthority objects | Verify the UserDetailsService or token parser assigns authorities correctly |
| An authority string comparison fails despite looking identical | A subtle case or whitespace mismatch exists between the two strings | Normalize authority strings consistently wherever they are created |
| Duplicate authorities appear in the collection | The same permission was added from two separate sources | Deduplicate authorities when assembling the final collection |

> **Note**
> 
> Authority strings are compared exactly including case. A stored authority that differs even slightly in casing from what a rule expects will never match.

---

## 12. Testing Performance & Security

### Testing

Test authorization rules against callers holding exactly the expected and exactly the wrong authorities.

### Performance

Comparing granted authority strings is a trivial operation with no meaningful cost.

### Security

Never derive a granted authority from data a caller could manipulate without validating it first.

---

## 13. Best Practices

- Follow the ROLE_ prefix convention consistently for role style authorities
- Normalize authority string casing everywhere it is created
- Validate any authority derived from external token claims before trusting it
- Keep a caller's authorities collection deduplicated and minimal
- Choose hasRole or hasAuthority deliberately based on the actual stored format

### Key Takeaway

1. GrantedAuthority represents exactly one permission or role as a plain string
2. SimpleGrantedAuthority is the standard default implementation
3. The ROLE_ prefix convention distinguishes roles from plain permissions
4. Authorities are established once during authentication and reused for every check

