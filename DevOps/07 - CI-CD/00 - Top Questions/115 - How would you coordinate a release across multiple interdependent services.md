# How would you coordinate a release across multiple interdependent services

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-coordinate-a-release-across-multiple-interdependent-services

#### **Interviewer:**

How would you coordinate a release across multiple interdependent services?

#### **Himanshu:**

Mapping out the dependency order first so services deploy in a sequence that avoids breaking anything mid rollout.

Using backward compatible changes wherever possible so services do not need to deploy at the exact same instant.

#### **Interviewer:**

Why would backward compatibility matter so much for coordinating a multi service release?

#### **Himanshu:**

- It removes the need for a risky perfectly synchronized simultaneous deployment
- Each service can deploy independently without breaking others still on the older version
- It gives the team room to roll back one service without dragging down the rest

#### **Interviewer:**

What would you do if two services could not avoid a breaking interface change between them?

#### **Himanshu:**

Introducing the change behind a versioned interface so both old and new versions coexist temporarily during rollout.

Once every dependent service upgrades the old interface version can be retired safely without any real coordination risk.

#### **Interviewer:**

How would you validate that a coordinated multi service release worked as intended before fully rolling out?

#### **Himanshu:**

Running integration tests across the actual service boundaries in a staging environment before ever touching production.

Staged rollout with health checks at each step catches an actual problem before it reaches every dependent service in production.

#### **Interviewer:**

Have you coordinated a real multi service release and did backward compatibility save you from a problem?

#### **Himanshu:**

Yes we once needed to change an API contract between two interdependent services during a larger release.

Versioning that interface let both services deploy independently and a delay in one service's rollout never broke the other.

Without that backward compatible approach we would have needed a risky synchronized deployment across both services at once.
