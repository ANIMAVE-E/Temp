# What is a tmpfs mount used for

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-tmpfs-mount-used-for

#### **Interviewer:**

What is a tmpfs mount and what is it used for?

#### **Himanshu:**

It mounts storage that lives entirely in host memory not on disk at all.

Anything written there disappears the instant the container stops. It never touches the disk.

#### **Interviewer:**

Why would you deliberately want storage that disappears when the container stops rather than persisting it?

#### **Himanshu:**

Sensitive temporary data is a good example.

Secrets or session tokens that a process needs briefly but that should never end up written to disk where they might linger even after being deleted.

Performance is another reason. Memory backed storage is much faster than disk.

Useful for a scratch space a process uses heavily during processing but does not need to keep afterward.

#### **Interviewer:**

Can you give a concrete production example where tmpfs specifically made sense?

#### **Himanshu:**

A service that decrypts a payload temporarily during processing.

Writing the decrypted intermediate data to a tmpfs mount meant that sensitive plaintext data never touched persistent disk storage at all even briefly.

If that host's disk were ever compromised there would be no trace of that decrypted data recoverable from it.

It never existed on disk in the first place.

#### **Interviewer:**

Is there a downside to using tmpfs beyond the fact that data does not survive a restart?

#### **Himanshu:**

It consumes actual host RAM not disk space.

Writing a large amount of data to a tmpfs mount can contribute to memory pressure on the host.

Potentially triggering the OOM killer if it grows too large.

You typically want to set an explicit size limit on a tmpfs mount for exactly this reason.

#### **Interviewer:**

Have you used tmpfs deliberately to solve a specific problem and what was it?

#### **Himanshu:**

Yes. An application needed a scratch directory for temporary file processing.

Using a tmpfs mount for that specific directory noticeably sped up processing compared to writing scratch files to the container's regular disk backed writable layer.

We set an explicit size limit on it. Without one a burst of unusually large files being processed at once could have pushed memory usage high enough to risk the container getting OOM killed.

Capping the size kept that risk bounded and predictable.
