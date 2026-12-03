# What is the difference between authentication and authorization

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-difference-between-authentication-and-authorization

#### **Interviewer:**

What is the difference between authentication and authorization?

#### **Himanshu:**

Authentication confirms who someone is while authorization determines what that confirmed identity is allowed to do.

One answers who you are and the other answers what you can access once that identity is established.

#### **Interviewer:**

Why is it important to keep these two concepts clearly separate when designing a system?

#### **Himanshu:**

- A system with strong authentication but weak authorization still leaks access to things it should not
- Conflating the two often leads to assuming a logged in user should have broad access by default
- Clear separation forces an explicit decision about access rather than an implicit assumption

#### **Interviewer:**

What would a real system look like where authentication is strong but authorization is weak?

#### **Himanshu:**

Requiring solid credentials to log in but then granting every logged in user the same broad access regardless of role.

That gap means a legitimate low privilege user could reach data or actions they were never meant to touch.

#### **Interviewer:**

Would you ever design a system needing authorization without any authentication at all?

#### **Himanshu:**

Rarely for anything sensitive since authorization decisions depend on knowing who is asking in the first place.

A truly anonymous public resource might skip authentication but that is the narrow exception rather than the rule.

#### **Interviewer:**

Have you found a real system with strong authentication but noticeably weak authorization?

#### **Himanshu:**

Yes an internal tool required solid login credentials but granted every authenticated user full administrative access.

Introducing proper role based authorization on top of that existing authentication closed a real unnecessary exposure.

It reinforced that strong login alone says nothing about whether access itself is properly controlled.
