# What is the difference between local and global variables in a Bash script

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-local-and-global-variables-in-a-bash-script

#### **Interviewer:**

What is the actual difference between local and global variables in a Bash script?

#### **Himanshu:**

A global variable stays visible and modifiable throughout the entire script including inside every function.

A local variable declared inside a function only exists within that function's own scope.

#### **Interviewer:**

Why would you prefer declaring a variable local inside a function rather than letting it default to global?

#### **Himanshu:**

- A global variable could accidentally get overwritten by another function using the same name
- Local variables keep a function's internal details from leaking into the rest of the script
- That isolation makes functions safer to reuse without worrying about naming collisions

#### **Interviewer:**

What would happen if two functions both used the same variable name without declaring it local?

#### **Himanshu:**

They would share and overwrite the same global variable causing confusing bugs where one function's change leaks into another.

That kind of accidental interaction is exactly what local variable scoping is specifically meant to prevent.

#### **Interviewer:**

Would you declare every variable inside a function as local by default or only when it matters?

#### **Himanshu:**

Defaulting to local unless a variable specifically needs to be shared globally is the safer habit to build.

That default minimizes the risk of accidental global state leaking between unrelated parts of the script.

#### **Interviewer:**

Have you debugged a real bug caused by a missing local declaration in Bash?

#### **Himanshu:**

Yes two separate functions both used the same loop variable name without declaring it local.

One function's loop silently corrupted the other's state causing a confusing bug that took a while to trace.

Adding local declarations to both functions fixed it immediately and became a standard practice I follow ever since.
