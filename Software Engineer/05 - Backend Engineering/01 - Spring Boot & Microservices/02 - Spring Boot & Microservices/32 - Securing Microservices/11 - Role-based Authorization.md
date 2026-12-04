# Role-based Authorization

*Spring Boot & Microservices › Securing Microservices*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-32-securing-microservices/spring-boot-microservices-a-to-z-role-based-authorization

*Role based authorization decides access using named job functions since a users job function often maps cleanly onto what they should be allowed to do.*

![Token relay handled forwarding identity between services while role based authorization decides access using named job functions since a users job function often maps cleanly onto what they should be allowed to do](../images/spring-boot-microservices-a-to-z-role-based-authorization/1788414973041-242523689.png)

---

## 1. What is Role-based Authorization?

A user is assigned one or more named roles such as admin or viewer.

Endpoints declare which roles are allowed to reach them.

Access is granted whenever the users roles intersect the allowed set.

> 💡 **Definition**
> 
> Role based authorization is a model where a user is assigned one or more named roles such as admin or viewer endpoints declare which roles are allowed to reach them and access is granted whenever the users roles intersect the allowed set.

---

## 2. Why Role-based Authorization Matters

Creating a broad catch all role that covers many unrelated responsibilities grants far more access than most holders of that role need.

Defining narrower roles aligned to real job functions instead keeps each role close to the minimum access its holders require.

### What Narrow Role Definitions Provide

- Access aligned closely to a real job function rather than a broad grant
- Easier reasoning about what a given role can reach
- Lower risk if a single account is ever compromised
- Simpler audits since role names map directly to responsibilities

---

## 3. Analogy: Colored Hospital Badges

Picture a hospital where nurses doctors and admin staff wear different colored badges where the badge color alone tells security which wings someone can enter and no one needs a personalized rule written for each individual employee.

> 💡 **Analogy**
> 
> A hospital where nurses doctors and admin staff wear different colored badges has the badge color alone tell security which wings someone can enter. No one needs a personalized rule written for each individual employee in that hospital. Role based authorization gives a system that same simple color coded access model.

![A hospital where nurses doctors and admin staff wear different colored badges where the badge color alone tells security which wings someone can enter and no one needs a personalized rule written for each individual employee](../images/spring-boot-microservices-a-to-z-role-based-authorization/1788414973682-473208521.png)

---

## 4. Core Concepts

A few core ideas define exactly how role based authorization behaves.

### 4.1 Named Roles

A user is assigned one or more named roles such as admin or viewer.

### 4.2 Endpoint Declarations

Endpoints declare which roles are allowed to reach them.

### 4.3 Intersection Based Access

Access is granted whenever the users roles intersect the allowed set.

![Core role based ideas including a user is assigned one or more named roles such as admin or viewer endpoints declare which roles are allowed to reach them and access is granted whenever the users roles intersect the allowed set](../images/spring-boot-microservices-a-to-z-role-based-authorization/1788414974277-490945486.png)

---

## 5. How It Works

A role assigned at onboarding rides along inside the token and drives a simple match check at every protected endpoint.

1. A user is assigned a role such as admin during onboarding
2. The role is embedded as a claim in the users access token
3. An endpoint declares it requires the admin role to proceed
4. The request is allowed only if the token carries that exact role

![User being assigned a role such as admin during onboarding the role being embedded as a claim in the users access token an endpoint declaring it requires the admin role to proceed and the request being allowed only if the token carries that exact role](../images/spring-boot-microservices-a-to-z-role-based-authorization/1788414974895-164825223.png)

---

## 6. Architecture & Components

Role based authorization needs a role registry a claim mapping and endpoint level role declarations.

- A registry of named roles maintained by the identity provider
- A claim mapping that embeds assigned roles into issued tokens
- Per endpoint role requirements declared inside each service
- An onboarding process that assigns the correct role to new users

| Role Design Choice | Tradeoff |
|---|---|
| Creating a broad catch all role that covers many unrelated responsibilities | Grants far more access than most holders of that role need |
| Defining narrower roles aligned to real job functions instead | Keeps each role close to the minimum access its holders require |

---

## 7. Setup & Configuration

Restricting an endpoint to a named role needs only a hasRole matcher inside the security filter chain.

**java**

```java
http.authorizeHttpRequests(auth -> auth
    .requestMatchers("/admin/**").hasRole("ADMIN")
    .requestMatchers("/reports/**").hasAnyRole("ADMIN", "VIEWER")
);
```

This exact configuration restricts admin routes to one role while report routes accept either of two related roles.

---

## 8. Basic Implementation

Annotating a method with a role requirement enforces access directly at the business logic layer.

**java**

```java
@PreAuthorize("hasRole('ADMIN')")
public void deleteUser(String userId) {
    userRepository.deleteById(userId);
}
```

This exact annotation blocks the delete operation unless the calling identity carries the admin role.

---

## 9. Advanced Concepts

Choosing a broad catch all role versus narrow aligned roles changes how much access a single compromised account exposes.

### 9.1 Broad Catch All Roles

Creating a broad catch all role that covers many unrelated responsibilities grants far more access than most holders of that role need.

### 9.2 Narrow Aligned Roles

Defining narrower roles aligned to real job functions instead keeps each role close to the minimum access its holders require.

![Creating a broad catch all role that covers many unrelated responsibilities granting far more access than most holders of that role need compared to defining narrower roles aligned to real job functions instead which keeps each role close to the minimum access its holders require](../images/spring-boot-microservices-a-to-z-role-based-authorization/1788414975594-130277451.png)

---

## 10. Practical / Real-World Usage

Onboarding a new support team shows exactly how an existing narrow role removes the need for custom configuration.

- A new support team joins and needs access to ticketing tools only
- An admin assigns them the existing support role instead of a new one
- The team gets exactly the right access without any custom configuration
- No new endpoint rules had to be written for this onboarding

![New support team joining and needing access to ticketing tools only an admin assigning them the existing support role instead of a new one and the team getting exactly the right access without any custom configuration](../images/spring-boot-microservices-a-to-z-role-based-authorization/1788414976272-642839037.png)

---

## 11. Error Handling & Troubleshooting

Most role based authorization issues trace back to a missing role assignment a naming mismatch or an overly broad role definition.

| Problem | Likely Cause | Fix |
|---|---|---|
| A user cannot reach an endpoint they should access | The user was never assigned the required role | Assign the correct role to the user during onboarding |
| Role checks pass locally but fail in production | Role naming differs between environments | Align role naming consistently across every environment |
| Too many users can reach a sensitive endpoint | The endpoint accepts an overly broad catch all role | Restrict the endpoint to a narrower more specific role |
| A role change does not take effect immediately | The users existing token still carries the old role claim | Require re authentication after a role assignment change |

> **Note**
> 
> Role based authorization only stays effective when roles map closely to real job functions rather than becoming a catch all grant.

---

## 12. Testing Performance & Security

### Testing

Verify a user without the required role is rejected while a user with it is allowed through.

### Performance

Role comparisons against claims already present in a token add negligible overhead per request.

### Security

Review role definitions periodically to catch roles that have quietly grown broader than intended over time.

---

## 13. Best Practices

- Align role names closely with real job functions
- Avoid broad catch all roles that grant excess access
- Review role definitions periodically for scope creep
- Require re authentication after a role assignment change
- Keep role naming consistent across every environment

### Key Takeaway

1. Role based authorization grants access using named job functions
2. Narrow roles aligned to real responsibilities limit exposure
3. Endpoint level role declarations drive a simple access check
4. The next topic covers permission based authorization in more detail

