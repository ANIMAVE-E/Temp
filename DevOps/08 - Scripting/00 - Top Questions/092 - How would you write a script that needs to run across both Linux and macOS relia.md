# How would you write a script that needs to run across both Linux and macOS reliably

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-that-needs-to-run-across-both-linux-and-macos-reliably

#### **Interviewer:**

How would you write a script that needs to run across both Linux and macOS reliably?

#### **Himanshu:**

Avoiding platform specific command flags that differ between Linux and macOS versions of common tools.

Testing the script against both platforms directly rather than assuming a command behaves identically everywhere.

#### **Interviewer:**

Why would you need to worry about command flags differing between these two similar Unix like systems?

#### **Himanshu:**

- MacOS ships BSD versions of many common tools while Linux typically ships GNU versions
- Those different implementations sometimes accept different flags for the same conceptual operation
- A script assuming GNU flags could silently behave incorrectly or fail outright on macOS

#### **Interviewer:**

Can you give a concrete example of a command behaving differently between these two platforms?

#### **Himanshu:**

The in place edit flag for a common text processing tool requires a different exact syntax on macOS versus Linux.

A script using that flag without accounting for the difference would work on one platform and fail on the other.

#### **Interviewer:**

Would you write conditional logic detecting the platform or reach for a more portable tool instead?

#### **Himanshu:**

For small differences conditional platform detection works fine. For anything larger a more portable tool avoids the complexity.

Python often sidesteps this entire class of problem since its standard library behaves consistently across both platforms.

#### **Interviewer:**

Have you hit a real cross platform bug like this and how did you fix it?

#### **Himanshu:**

Yes a script worked fine on Linux CI but failed on a developer's macOS machine due to that exact flag difference.

Adding platform detection with the correct flag for each platform fixed it without needing a larger rewrite.

It taught me to always test scripts on every actual platform they are expected to run on rather than assuming compatibility.
