# What is the difference between docker start and docker run

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-docker-start-and-docker-run

#### **Interviewer:**

What is the difference between docker start and docker run?

#### **Himanshu:**

Docker run creates a brand new container from an image and starts it.

Docker start restarts an existing previously stopped container. It does not create anything new.

#### **Interviewer:**

Why would you ever need docker start instead of just running docker run again?

#### **Himanshu:**

If a stopped container had accumulated some state in its writable layer that you want to keep.

Docker start resumes that exact same container preserving whatever is in that writable layer.

Docker run by contrast always creates a fresh container with a brand new empty writable layer.

Anything that existed only in the previous container's writable layer would be gone.

#### **Interviewer:**

Can you give an example where that distinction mattered in practice?

#### **Himanshu:**

Debugging a container that crashed is a good example.

If you docker run a fresh container from the same image you get a clean environment with none of the state that led up to the crash.

Docker start on the actual crashed container instead brings back that exact same container with the exact filesystem state it had right before it stopped.

That is often much more useful for figuring out what went wrong.

#### **Interviewer:**

Is docker start commonly used for regular day to day container operations or is it mostly for edge cases like that?

#### **Himanshu:**

In typical production usage containers are usually treated as disposable.

Orchestration tools generally use something closer to docker run patterns creating fresh containers rather than resuming old stopped ones.

Docker start tends to come up more in local development or debugging scenarios where you specifically want to preserve a container's exact prior state.

#### **Interviewer:**

Have you used docker start deliberately to debug something?

#### **Himanshu:**

Yes. A container had crashed with a partially written file that looked related to the actual failure.

I wanted to inspect that file exactly as it was at the moment of the crash.

Docker start on that specific stopped container followed by docker exec to get a shell inside it let me look at the file in its exact crashed state.

Docker run on a fresh container from the same image would not have preserved that at all.

That confirmed the actual cause was a partial write from an interrupted operation.
