# What is a deployment strategy and why does it matter

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-deployment-strategy-and-why-does-it-matter

#### **Interviewer:**

What is a deployment strategy and why does it matter?

#### **Himanshu:**

The specific approach used to roll out a new version of an application to production. Things like rolling blue green or canary deployments.

It matters because the wrong approach for a given situation could mean real downtime or exposing every user at once to a broken release.

#### **Interviewer:**

What are the actual key concerns a deployment strategy is designed to address?

#### **Himanshu:**

- Minimizing or eliminating downtime during the actual rollout
- Limiting the blast radius if the new version turns out to have a real problem
- Providing a clean way to roll back if something goes wrong

#### **Interviewer:**

Why would a team choose a more sophisticated deployment strategy over simply stopping the old version and starting the new one?

#### **Himanshu:**

Because that simplest approach causes real downtime and exposes every single user immediately to whatever the new version's actual behavior turns out to be.

A more sophisticated strategy trades some added complexity for meaningfully reduced real risk and downtime during that transition.

#### **Interviewer:**

Does every single deployment need a sophisticated strategy or is a simpler approach sometimes appropriate?

#### **Himanshu:**

Depends on the actual stakes. A low traffic internal tool might reasonably tolerate a brief simple restart. A critical customer facing service almost certainly should not.

Matching the deployment strategy's actual sophistication to the real stakes of that specific service is more sensible than applying maximum sophistication everywhere uniformly.

#### **Interviewer:**

Have you chosen different deployment strategies for different services based on their actual differing stakes?

#### **Himanshu:**

Yes our critical customer facing API used a careful canary deployment strategy given how much real risk a bad release there would carry.

A lower stakes internal admin tool used a much simpler rolling deployment since the cost of a brief hiccup there was meaningfully lower than for our critical customer facing service.

That deliberate matching of strategy sophistication to actual stakes felt like a much more sensible use of our engineering effort than applying the same heavy strategy everywhere regardless of real need.
