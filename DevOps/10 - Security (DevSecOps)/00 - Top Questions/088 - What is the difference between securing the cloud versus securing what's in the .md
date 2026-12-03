# What is the difference between securing the cloud versus securing what's in the cloud

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-difference-between-securing-the-cloud-versus-securing-whats-in-the-cloud

#### **Interviewer:**

What is the difference between securing the cloud versus securing what's in the cloud?

#### **Himanshu:**

Securing the cloud refers to the provider's responsibility for the underlying platform's physical and infrastructure security.

Securing what is in the cloud refers to the customer's responsibility for their own data configuration and applications.

#### **Interviewer:**

Why does this distinction matter beyond just being a definitional exercise?

#### **Himanshu:**

- It clarifies exactly what a customer's own security team needs to actively focus on
- Conflating the two risks assuming the provider covers something the customer must directly handle
- That clarity shapes where a real security team spends its limited time and effort

#### **Interviewer:**

What would a security team focused purely on the provider's side of this line be missing entirely?

#### **Himanshu:**

Every real vulnerability in their own application code configuration and access control which the provider never touches.

That gap represents the vast majority of actual security incidents that happen in real cloud environments.

#### **Interviewer:**

Would you say most real cloud security incidents fall on the customer side or the provider side of this line?

#### **Himanshu:**

Overwhelmingly the customer side since misconfiguration and application level issues dominate real incident statistics.

That pattern is exactly why customer side security deserves the bulk of a security team's actual attention.

#### **Interviewer:**

Have you focused your own security efforts primarily on your side of this shared responsibility line?

#### **Himanshu:**

Yes recognizing that most real risk sat on our side shifted our team's focus toward configuration and application security.

That focus led to catching several real gaps the provider's own infrastructure security would never have addressed.

It reinforced why understanding this line correctly shapes where real security effort truly belongs.
