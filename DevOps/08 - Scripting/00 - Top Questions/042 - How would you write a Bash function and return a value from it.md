# How would you write a Bash function and return a value from it

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-bash-function-and-return-a-value-from-it

#### **Interviewer:**

How would you write a Bash function and return a value from it?

#### **Himanshu:**

Defining the function block then having it echo the actual value which the caller captures through command substitution.

Bash's built in return keyword only supports small integer exit codes rather than returning arbitrary data directly.

#### **Interviewer:**

Why would you need to use echo and command substitution instead of Bash's built in return keyword for real data?

#### **Himanshu:**

- The return keyword is limited to small integer values meant for exit status
- Echoing output and capturing it through command substitution supports actual string data
- That pattern mimics returning a real value even though Bash technically has no native mechanism for it

#### **Interviewer:**

What would you do if a function needed to signal both a success or failure status and return actual data?

#### **Himanshu:**

Using the return keyword for the actual status while echoing the real data separately for the caller to capture.

The caller checks the function's actual exit status first before deciding whether to trust the echoed data at all.

#### **Interviewer:**

Would you consider this pattern clean or does it feel like a workaround compared to a language with real return values?

#### **Himanshu:**

It does feel like a workaround compared to a language with actual native return values for arbitrary data types.

For complex data returning I would often reach for Python instead where returning real structured data is much more natural.

#### **Interviewer:**

Have you used this echo based return pattern in a real Bash script and did it work reliably?

#### **Himanshu:**

Yes a helper function computing a derived value echoed that value and the calling code captured it through command substitution.

It worked reliably for that simple string value though I made sure to also check the function's actual exit status separately.

For anything more complex than a simple string I would have reached for a different language entirely rather than forcing it into Bash.
