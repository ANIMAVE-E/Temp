# What is certificate based authentication and why is it more secure than passwords

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-certificate-based-authentication-and-why-is-it-more-secure-than-passwords

#### **Interviewer:**

What is certificate based authentication and why is it more secure than passwords?

#### **Himanshu:**

It uses a cryptographic certificate to prove identity rather than a shared secret a user has to remember and type.

Certificates cannot be phished the same way a password can be since there is no secret value to trick someone into revealing.

#### **Interviewer:**

Why does removing that shared secret specifically close off phishing as an attack vector?

#### **Himanshu:**

- A password can be typed into a fake login page and immediately used by an attacker
- A certificate lives on the device and never gets typed or transmitted in a way phishing could capture
- That structural difference removes an entire common attack pattern rather than just making it harder

#### **Interviewer:**

What would you need to protect carefully to keep certificate based authentication truly secure?

#### **Himanshu:**

The private key associated with the certificate since anyone possessing it could impersonate the legitimate identity.

Protecting that private key matters just as much as the certificate mechanism itself being fundamentally strong.

#### **Interviewer:**

Would you consider certificate based authentication a complete replacement for every other authentication method?

#### **Himanshu:**

It fits many scenarios well but some contexts still reasonably combine it with an additional factor for extra assurance.

The core phishing resistance advantage holds regardless of whether it stands alone or gets paired with something else.

#### **Interviewer:**

Have you adopted certificate based authentication for a real system and did it close a real phishing risk?

#### **Himanshu:**

Yes moving SSH access to certificate based authentication removed the risk of a credential being phished entirely for that path.

An earlier phishing attempt targeting engineer credentials would have had nothing useful to capture under that model.

It reinforced why removing the shared secret entirely beats trying to make a shared secret harder to steal.
