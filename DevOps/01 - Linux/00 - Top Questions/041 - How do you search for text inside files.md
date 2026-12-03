# How do you search for text inside files

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-search-for-text-inside-files

#### **Interviewer:**

How would you search for a piece of text inside a bunch of files?

#### **Himanshu:**

Grep.

Grep -r errorstring var log would search recursively through the logs directory for that specific text.

#### **Interviewer:**

How would you make that search case insensitive?

#### **Himanshu:**

Add the -i flag.

Grep -ri errorstring var log ignores case entirely while searching.

That is useful when you are not sure exactly how something was capitalized in the actual log output.

#### **Interviewer:**

What if you wanted to see a bit of surrounding context around each match and not just the matching line itself?

#### **Himanshu:**

The -A and -B flags handle that.

-A adds a number of lines after the match and -B adds lines before it.

That is really useful when the matching error line alone does not tell the full story and you need the lines around it for context.

#### **Interviewer:**

Are there faster alternatives to grep for searching large codebases or log directories?

#### **Himanshu:**

Yes. Tools like ripgrep have become popular specifically for that.

It is significantly faster on large directory trees and it respects gitignore files automatically. So it skips irrelevant files by default.

For a quick one off search on a server though and plain grep is still almost always already installed and good enough. So I default to it out of habit.
