# How would you design a rollback strategy if a new container image is faulty in production

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-design-a-rollback-strategy-if-a-new-container-image-is-faulty-in-production

#### **Interviewer:**

How would you design a rollback strategy for when a newly deployed image turns out to be faulty in production?

#### **Himanshu:**

The foundation is always keeping the previous known good image available and easily deployable.

Never overwriting or deleting a previous version tag the moment a new one goes out.

#### **Interviewer:**

What would that actual rollback mechanism look like concretely in something like a Kubernetes context?

#### **Himanshu:**

- Kubectl rollout undo reverts a Deployment back to its previous revision automatically
- Alternatively explicitly redeploying with the previous specific image tag directly
- Either approach needs to be tested and rehearsed beforehand

#### **Interviewer:**

How would you know quickly enough that a rollback is needed at all?

#### **Himanshu:**

Automated monitoring watching key metrics like error rate and latency right after every deploy is essential.

A canary or gradual rolling deployment strategy also helps by exposing only a small fraction of traffic to the new version first.

#### **Interviewer:**

Is a rollback always necessarily the correct right response to a bad deploy?

#### **Himanshu:**

Not always automatically the right call.

If the new deploy included a real database migration a naive rollback could make the situation considerably worse.

#### **Interviewer:**

Have you had to execute a real rollback under real pressure during an actual live incident?

#### **Himanshu:**

Yes. A deploy caused a real spike in error rate and because we already had a well rehearsed rollback procedure we reverted within minutes.

What made that go smoothly was that we had already practiced that same procedure during a calm low stakes game day exercise.
