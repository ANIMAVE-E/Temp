# What is cross site scripting and how would you mitigate it

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-cross-site-scripting-and-how-would-you-mitigate-it

#### **Interviewer:**

What is cross site scripting and how would you mitigate it?

#### **Himanshu:**

Cross site scripting lets an attacker inject a malicious script that runs in another user's browser.

Mitigating it means properly escaping output and applying a strict content security policy limiting what scripts can run.

#### **Interviewer:**

Why does escaping output specifically prevent injected content from running as executable script?

#### **Himanshu:**

- Escaping converts special characters into their literal text form rather than active markup
- The browser then renders that content as plain text instead of interpreting it as script
- That transformation removes the attacker's ability to inject anything the browser would execute

#### **Interviewer:**

Would escaping output alone be sufficient without a content security policy as a backup layer?

#### **Himanshu:**

Escaping handles the common case well but a content security policy adds real protection if escaping is missed somewhere.

That layered approach matters since a single missed escape point anywhere in a large codebase is a realistic scenario.

#### **Interviewer:**

What would a content security policy restrict specifically to help contain this kind of attack?

#### **Himanshu:**

Which sources scripts are allowed to load from preventing an injected script from an untrusted origin from running.

Even if malicious markup slips through the browser would refuse to execute a script from a disallowed source.

#### **Interviewer:**

Have you found and fixed a real cross site scripting vulnerability in a production application?

#### **Himanshu:**

Yes a page rendered user submitted content without properly escaping it letting a script tag execute in other users' browsers.

Fixing the missing escaping and adding a stricter content security policy closed that vulnerability completely.

It reinforced why both defenses matter together rather than relying on just one alone.
