# What is a rolling deployment

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-rolling-deployment

#### **Interviewer:**

What is a rolling deployment?

#### **Himanshu:**

A strategy that gradually replaces old instances with new ones. A few at a time rather than all at once.

It keeps some capacity running the old version while other instances update. Avoiding a hard cutover with real downtime.

#### **Interviewer:**

What are the actual practical benefits a rolling deployment delivers over a full stop and start approach?

#### **Himanshu:**

- No downtime since some instances stay available throughout the whole process
- A problem discovered partway through affects only the instances already updated
- The rollout can pause or reverse before every instance has updated

#### **Interviewer:**

What would be a downside of a rolling deployment compared to something like blue green?

#### **Himanshu:**

During the actual rollout both old and new versions run simultaneously. Which requires them to be compatible with each other and any shared resources.

Blue green avoids that simultaneous coexistence entirely by keeping two fully separate environments. A rolling deployment trades that separation for simpler infrastructure requirements.

#### **Interviewer:**

Would a rolling deployment work well for a change that was not backward compatible with the old version?

#### **Himanshu:**

Not well. If old and new versions cannot safely coexist even temporarily a rolling deployment's core assumption breaks down.

For that kind of incompatible change a different strategy like blue green with a clean full cutover would be the more appropriate choice instead.

#### **Interviewer:**

Have you used a rolling deployment for a real service and confirmed compatibility was safe during that transition period?

#### **Himanshu:**

Yes we used rolling deployments for most of our stateless services since our API changes were designed to stay backward compatible during any transition period.

That backward compatibility discipline was exactly what made rolling deployments safe for us. Old and new instances could coexist without any real risk during the gradual rollout.

For one specific service with a breaking database schema change we switched to a different strategy entirely rather than risking that rolling deployment's simultaneous coexistence assumption.
