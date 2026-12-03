# What is the principle of separation of duties in access control

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-principle-of-separation-of-duties-in-access-control

#### **Interviewer:**

What is the principle of separation of duties in access control?

#### **Himanshu:**

It splits a sensitive process across multiple people so no single individual can complete it entirely alone.

A common example requires one person to propose a change and a different person to approve it before it takes effect.

#### **Interviewer:**

Why does requiring more than one person specifically help prevent misuse or a mistake?

#### **Himanshu:**

- A single person acting alone could make an error nobody catches until real damage is done
- A malicious insider acting alone has a much harder time completing a harmful action undetected
- The second person provides a real independent check rather than a mere formality

#### **Interviewer:**

Would you apply separation of duties to every action in a system or only certain ones?

#### **Himanshu:**

Reserving it for truly sensitive high impact actions since applying it everywhere would slow down routine work needlessly.

The cost of that extra step should scale with how much damage a mistake or misuse could cause overall.

#### **Interviewer:**

What would you do if the same person ended up able to both propose and approve a sensitive change?

#### **Himanshu:**

Treating that as a real control gap needing a fix rather than a minor technicality to overlook.

A separation of duties control that can be bypassed by one person provides no real protection at all.

#### **Interviewer:**

Have you enforced separation of duties on a real sensitive process and did it catch a real problem?

#### **Himanshu:**

Yes requiring separate approval for production database changes once caught a proposed change containing a real mistake.

The approving reviewer noticed an issue the original author had missed entirely while writing the change.

That catch alone justified the extra friction the separation of duties process added to every sensitive change.
