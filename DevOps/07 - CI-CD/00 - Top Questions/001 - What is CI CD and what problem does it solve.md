# What is CI CD and what problem does it solve

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-ci-cd-and-what-problem-does-it-solve

#### **Interviewer:**

What is CI CD and what problem does it solve?

#### **Himanshu:**

Continuous Integration and Continuous Delivery or Deployment. A practice of automatically building testing and delivering code changes rather than doing it manually.

It solves the problem of slow error prone manual releases where integration and deployment steps were done inconsistently by hand.

#### **Interviewer:**

What does that manual release process break down on as a team and codebase grow?

#### **Himanshu:**

- Integration conflicts discovered late since changes were merged infrequently
- Manual deployment steps that were easy to get wrong or skip
- No consistent record of exactly what was tested before something reached production

#### **Interviewer:**

How does CI CD address each of these specific problems?

#### **Himanshu:**

Continuous Integration merges and tests changes frequently so integration conflicts surface early rather than accumulating.

Continuous Delivery or Deployment automates the release process itself so it happens consistently the exact same way every single time.

#### **Interviewer:**

Why would a team invest in building this automation rather than continuing with a working manual process?

#### **Himanshu:**

Because a manual process does not scale as team size and release frequency grow. What worked for occasional releases breaks down under frequent ones.

The upfront investment in automation pays off through faster more reliable releases and fewer human errors over time.

#### **Interviewer:**

Have you helped a team move from a manual release process to a proper CI CD pipeline and what changed?

#### **Himanshu:**

Yes a team previously deployed by manually running a checklist of commands that occasionally got skipped or run out of order.

Building an automated pipeline around that same checklist meant every deployment happened identically regardless of who triggered it or what time of day it was.

Our deployment frequency increased once the process stopped depending on someone manually finding time to carefully execute every step correctly.
