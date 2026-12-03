# How would you apply defense in depth to a containerized application

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-apply-defense-in-depth-to-a-containerized-application

#### **Interviewer:**

How would you apply defense in depth to a containerized application?

#### **Himanshu:**

Layering image scanning runtime restrictions network policies and least privilege permissions all together.

Each layer covers a different stage from build through deployment through actual runtime behavior.

#### **Interviewer:**

Why would relying only on image scanning leave a real gap for a containerized application?

#### **Himanshu:**

- Scanning only catches known issues present at build time
- It says nothing about how the container behaves once it is running in production
- A runtime layer is needed to catch something scanning could never have seen ahead of time

#### **Interviewer:**

What specific runtime restrictions would you add as a container level layer of defense?

#### **Himanshu:**

Running as a non root user with a read only filesystem and dropping unnecessary kernel capabilities.

Each restriction narrows what a compromised container could do even if something got past the earlier layers.

#### **Interviewer:**

Would network policy count as part of this same defense in depth strategy or something separate?

#### **Himanshu:**

It is very much part of the same strategy limiting what a compromised container can reach over the network.

That containment matters even if every other layer somehow failed to stop the initial compromise.

#### **Interviewer:**

Have you layered these defenses on a real containerized system and did they work together during an incident?

#### **Himanshu:**

Yes a container was compromised through an application level vulnerability that scanning had not caught.

Its read only filesystem and dropped capabilities limited what the attacker could do once inside.

Network policy further contained it preventing any lateral movement toward other more sensitive services.
