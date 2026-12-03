# How would you securely store and use an API key inside an automation script

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-securely-store-and-use-an-api-key-inside-an-automation-script

#### **Interviewer:**

How would you securely store and use an API key inside an automation script?

#### **Himanshu:**

Pulling the key from a secrets manager or environment variable at runtime rather than hardcoding it directly in the script.

Never committing that key into version control regardless of how convenient hardcoding it might seem in the moment.

#### **Interviewer:**

Why would you prefer pulling from a secrets manager over a simple environment variable for a sensitive key?

#### **Himanshu:**

- A secrets manager supports rotation without needing to manually update every environment where the key is used
- Access to the secret can be audited and controlled far more precisely than a plain environment variable
- Environment variables risk accidentally leaking into logs or process listings more easily

#### **Interviewer:**

What would you do to prevent the key from accidentally being printed in the script's own logs?

#### **Himanshu:**

Masking or omitting the key entirely from any log output and avoiding trace modes that would print variable values.

A deliberate review of what the script logs helps catch an accidental leak before it reaches a real log file.

#### **Interviewer:**

Would you rotate this API key periodically even without a known compromise?

#### **Himanshu:**

Yes periodic rotation limits how long a key stays valid if it were ever compromised without anyone noticing.

That proactive rotation is a standard security practice regardless of whether an actual compromise is even suspected.

#### **Interviewer:**

Have you dealt with a real API key leak and what did you learn from handling it?

#### **Himanshu:**

Yes a key got accidentally logged in plain text during a debugging session and had to be rotated immediately.

That incident reinforced reviewing exactly what a script logs before ever running it against real credentials.

Since then I default to treating any credential handling code with extra scrutiny during review.
