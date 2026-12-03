# What is the difference between sh and bash as a shebang interpreter

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-sh-and-bash-as-a-shebang-interpreter

#### **Interviewer:**

What is the actual difference between sh and bash as a shebang interpreter?

#### **Himanshu:**

Sh refers to the more minimal POSIX shell while bash is a fuller featured shell with extra syntax and capabilities.

A script written using bash specific features will break if run under a stricter sh interpreter instead.

#### **Interviewer:**

What bash specific features would break if the script accidentally ran under sh instead?

#### **Himanshu:**

- Arrays are not supported the same way in a strict POSIX sh
- Certain bash only string manipulation syntax would fail outright
- Double bracket conditional tests behave differently or are unsupported under plain sh

#### **Interviewer:**

Why would this distinction matter for portability across different systems?

#### **Himanshu:**

Some systems symlink sh to a stricter shell like dash rather than bash which would break a bash specific script.

Explicitly using the bash shebang ensures the script always runs with the interpreter it was written for.

#### **Interviewer:**

Would you write a script targeting sh for portability even if it means avoiding convenient bash features?

#### **Himanshu:**

Only if broad portability matters for that specific script's use case across many different systems.

For most internal automation running on known systems bash's extra features are worth the tradeoff of losing strict portability.

#### **Interviewer:**

Have you seen a script fail specifically because sh and bash were assumed to be interchangeable?

#### **Himanshu:**

Yes a script used bash arrays but had a shebang pointing at sh which happened to be symlinked to dash on that system.

It failed immediately with a confusing syntax error until someone traced it back to that sh versus bash mismatch.

Fixing the shebang to explicitly target bash resolved it and became a standard check during script reviews after that.
