# Permission-based Authorization

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-permission-based-authorization

*Permission based authorization grants access through fine grained actions since some systems need control finer than what a role alone can express.*

![Role based authorization granted access through named job functions while permission based authorization grants access through fine grained actions since some systems need control finer than what a role alone can express](../images/spring-boot-microservices-a-to-z-permission-based-authorization/1788415133773-90676698.png)

---

## 1. What is Permission-based Authorization?

A permission names one specific action such as delete order or edit price.

A user or role is granted a precise set of individual permissions.

An endpoint checks for one exact permission rather than a broad role.

> 💡 **Definition**
> 
> Permission based authorization is a model where a permission names one specific action such as delete order or edit price a user or role is granted a precise set of individual permissions and an endpoint checks for one exact permission rather than a broad role.

---

## 2. Why Permission-based Authorization Matters

Relying on roles alone when actions need finer grained control forces a choice between too many roles or too much access per role.

Layering individual permissions on top of roles instead lets access be tuned precisely without multiplying role definitions.

### What Permission Layering Provides

- Fine grained control over individual actions rather than broad grants
- Fewer roles needed since permissions can be mixed and matched
- Precise access tuning for edge cases without new role sprawl
- Clearer audit trails showing exactly which actions are permitted

---

## 3. Analogy: A Household With Individual Keys

Picture a household with individual keys for the front door the shed and the safe where not every family member holds the same set of keys and a key ring can be assembled precisely for what each person needs.

> 💡 **Analogy**
> 
> A household with individual keys for the front door the shed and the safe has not every family member hold the same set of keys. A key ring can be assembled precisely for what each person needs without giving everyone a master key. Permission based authorization gives a system that same precise key ring model.

![A household with individual keys for the front door the shed and the safe where not every family member holds the same set of keys and a key ring can be assembled precisely for what each person needs](../images/spring-boot-microservices-a-to-z-permission-based-authorization/1788415134346-193625923.png)

---

## 4. Core Concepts

A few core ideas define exactly how permission based authorization behaves.

### 4.1 Named Permissions

A permission names one specific action such as delete order or edit price.

### 4.2 Precise Grants

A user or role is granted a precise set of individual permissions.

### 4.3 Exact Permission Checks

An endpoint checks for one exact permission rather than a broad role.

![Core permission based ideas including a permission names one specific action such as delete order or edit price a user or role is granted a precise set of individual permissions and an endpoint checks for one exact permission rather than a broad role](../images/spring-boot-microservices-a-to-z-permission-based-authorization/1788415134915-822861666.png)

---

## 5. How It Works

A precise permission grant travels through the token and gets checked against one exact requirement at the endpoint.

1. An admin grants a user the precise orders delete permission
2. The permission is embedded into the users access token
3. An endpoint declares it requires the orders delete permission
4. The request is allowed only when that exact permission is present

![Admin granting a user the precise orders delete permission the permission being embedded into the users access token an endpoint declaring it requires the orders delete permission and the request being allowed only when that exact permission is present](../images/spring-boot-microservices-a-to-z-permission-based-authorization/1788415135525-846728830.png)

---

## 6. Architecture & Components

Permission based authorization needs a permission registry a grant mechanism and endpoint level exact permission checks.

- A registry of named permissions describing specific actions
- A grant mechanism attaching permissions to users or roles
- A claim mapping that embeds granted permissions into tokens
- Endpoint level checks for one exact required permission

| Access Model Choice | Tradeoff |
|---|---|
| Relying on roles alone when actions need finer grained control | Forces a choice between too many roles or too much access per role |
| Layering individual permissions on top of roles instead | Lets access be tuned precisely without multiplying role definitions |

---

## 7. Setup & Configuration

Checking for an exact permission needs only a custom authority matcher inside the security filter chain.

**java**

```java
http.authorizeHttpRequests(auth -> auth
    .requestMatchers(HttpMethod.DELETE, "/orders/**").hasAuthority("orders:delete")
);
```

This exact configuration restricts order deletion to identities carrying the precise orders delete permission.

---

## 8. Basic Implementation

Annotating a method with an exact permission requirement enforces fine grained access at the business logic layer.

**java**

```java
@PreAuthorize("hasAuthority('orders:delete')")
public void deleteOrder(String orderId) {
    orderRepository.deleteById(orderId);
}
```

This exact annotation blocks the delete operation unless the calling identity carries the orders delete permission specifically.

---

## 9. Advanced Concepts

Choosing roles alone versus layered permissions changes how precisely access can be tuned as requirements grow.

### 9.1 Roles Alone

Relying on roles alone when actions need finer grained control forces a choice between too many roles or too much access per role.

### 9.2 Layered Permissions

Layering individual permissions on top of roles instead lets access be tuned precisely without multiplying role definitions.

![Relying on roles alone when actions need finer grained control forcing a choice between too many roles or too much access per role compared to layering individual permissions on top of roles instead which lets access be tuned precisely without multiplying role definitions](../images/spring-boot-microservices-a-to-z-permission-based-authorization/1788415136173-738994565.png)

---

## 10. Practical / Real-World Usage

Giving a junior agent limited access shows exactly how precise permissions avoid an all or nothing role decision.

- A junior agent needs to view refunds but not approve them
- An admin grants only the refunds view permission without a refunds approve permission
- The agent can see refund data but any approval attempt is rejected
- No new role had to be created for this narrow requirement

![Junior agent needing to view refunds but not approve them an admin granting only the refunds view permission without a refunds approve permission and the agent being able to see refund data but any approval attempt is rejected](../images/spring-boot-microservices-a-to-z-permission-based-authorization/1788415136763-480440989.png)

---

## 11. Error Handling & Troubleshooting

Most permission based authorization issues trace back to a missing grant a naming mismatch or a check written against the wrong permission.

| Problem | Likely Cause | Fix |
|---|---|---|
| A user cannot perform an action they should be allowed to | The specific permission was never granted to that user | Grant the precise required permission to the user |
| A permission check always fails even after granting it | The permission name in code does not match the granted claim | Align permission naming between grants and endpoint checks |
| Too many permissions accumulate on one account over time | Permissions were granted individually without periodic review | Review granted permissions periodically and remove unused ones |
| A permission change does not take effect immediately | The users existing token still carries the old permission set | Require re authentication after a permission grant change |

> **Note**
> 
> Permission based authorization only stays precise when permission names and endpoint checks are kept consistently aligned.

---

## 12. Testing Performance & Security

### Testing

Verify a user missing one specific permission is rejected while a user holding it is allowed through.

### Performance

Permission comparisons against claims already present in a token add negligible overhead per request.

### Security

Review granted permissions periodically since individual grants can quietly accumulate into excess access over time.

---

## 13. Best Practices

- Name permissions clearly around one specific action each
- Layer permissions on top of roles rather than replacing them entirely
- Review granted permissions periodically for accumulation
- Keep permission naming consistent between grants and checks
- Require re authentication after a permission grant change

### Key Takeaway

1. Permission based authorization grants access to specific actions
2. It complements roles with finer grained precise control
3. Consistent naming keeps grants and endpoint checks aligned
4. The next topic covers securing internal apis end to end

