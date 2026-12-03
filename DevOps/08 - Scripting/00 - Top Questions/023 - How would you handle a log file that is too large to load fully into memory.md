# How would you handle a log file that is too large to load fully into memory

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-handle-a-log-file-that-is-too-large-to-load-fully-into-memory

#### **Interviewer:**

How would you handle a log file that is too large to load fully into memory?

#### **Himanshu:**

Reading the file line by line using a file iterator rather than calling a method that loads the whole file at once.

That streaming approach keeps memory usage constant regardless of how large the actual file on disk happens to be.

#### **Interviewer:**

Why would a naive read call loading the whole file cause a real problem in practice?

#### **Himanshu:**

- A massive file could exceed available memory and crash the script entirely
- Even if it fits it wastes memory that could be used elsewhere
- Line by line reading lets processing start immediately rather than waiting for the full load to finish

#### **Interviewer:**

What if the log file were compressed rather than a plain text file on disk?

#### **Himanshu:**

Using a streaming decompression reader that decompresses and yields lines on the fly rather than fully decompressing to disk first.

That approach avoids needing double the disk space for both the compressed and decompressed versions of a large file.

#### **Interviewer:**

Would you process the file sequentially or consider splitting the work across multiple processes for speed?

#### **Himanshu:**

For a single massive file splitting it by byte ranges and processing chunks in parallel can meaningfully speed things up.

That parallelism adds complexity though so I would only reach for it once sequential processing proved too slow.

#### **Interviewer:**

Have you processed a massive log file this way and did it work well in practice?

#### **Himanshu:**

Yes a compressed log file several gigabytes in size needed processing for an investigation with limited memory available.

Streaming decompression combined with line by line processing handled it without ever exceeding a small fixed memory footprint.

It finished successfully where a naive full load approach would have crashed the process almost immediately.
