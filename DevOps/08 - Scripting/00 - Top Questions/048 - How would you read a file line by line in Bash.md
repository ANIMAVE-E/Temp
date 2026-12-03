# How would you read a file line by line in Bash

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-read-a-file-line-by-line-in-bash

#### **Interviewer:**

How would you read a file line by line in Bash?

#### **Himanshu:**

Using a while loop with read piping the file's content in rather than iterating over it a different fragile way.

That pattern processes each line safely without accidentally splitting on whitespace within the line itself.

#### **Interviewer:**

Why would that while read pattern be safer than a naive for loop iterating over the file's content?

#### **Himanshu:**

- A naive for loop would split on whitespace rather than actual newlines
- That splitting would break any line containing spaces into multiple separate iterations
- The while read pattern respects actual line boundaries correctly

#### **Interviewer:**

What would you do if a line in the file had leading or trailing whitespace you needed to preserve?

#### **Himanshu:**

Using the raw flag on read to avoid interpreting backslashes and being careful about how the variable gets quoted afterward.

Without care whitespace could accidentally get trimmed in ways that change the actual meaning of that line's content.

#### **Interviewer:**

Would you use this pattern for a massive file or consider a different approach at that scale?

#### **Himanshu:**

The while read pattern still works at scale since it processes one line at a time without loading the whole file into memory.

For heavy processing at scale I might still reach for Python instead purely for better performance and clearer logic.

#### **Interviewer:**

Have you used the while read pattern in a real script and did it avoid a bug a naive approach would have hit?

#### **Himanshu:**

Yes a script processing a list of file paths needed the while read pattern since some paths contained spaces.

A naive for loop would have split those paths incorrectly and caused the script to fail on exactly those specific entries.

Switching to the correct pattern fixed it immediately and became my default approach for reading files line by line in Bash.
