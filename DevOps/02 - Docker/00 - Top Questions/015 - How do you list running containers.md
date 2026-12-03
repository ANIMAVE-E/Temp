# How do you list running containers

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-do-you-list-running-containers

#### **Interviewer:**

How do you list running containers?

#### **Himanshu:**

Docker ps which by default shows only currently running containers.

It lists each container's ID. The image it was created from. The command it is running. When it started. Its current status. Any exposed ports.

#### **Interviewer:**

What if you need more detail than the default columns or want to filter the results?

#### **Himanshu:**

- Docker ps -a shows all containers including stopped ones
- Docker ps --filter status=running explicitly filters by status useful when scripting
- Docker ps --format lets you customize exactly which fields are printed useful for piping into other tools
- Docker ps -q prints only container IDs handy for piping into another docker command

#### **Interviewer:**

Why might someone specifically want just the container IDs rather than the full table output?

#### **Himanshu:**

Scripting is the main reason.

If you want to stop every running container docker stop with docker ps -q piped in chains the ID list directly into another command.

The full table output is meant for a human to read but it is not convenient to parse programmatically.

The -q flag gives you exactly the raw IDs a script needs without extra parsing.

#### **Interviewer:**

Is there a difference in how much information docker ps shows compared to something like docker inspect?

#### **Himanshu:**

Yes. Docker ps gives a quick summary view across potentially many containers meant for a fast overview.

Docker inspect gives the full detailed configuration and state of one specific container.

Environment variables. Mount points. Network settings. And more. In much more depth than ps ever shows.

You would use ps to see what is running at a glance then inspect a specific container once you need to dig into its actual configuration.

#### **Interviewer:**

Do you have a go to docker ps usage pattern you rely on regularly?

#### **Himanshu:**

Docker ps --format table with a custom set of columns is what I usually reach for.

Specifically container name image and status.

The default output includes the full command and port mappings which is useful sometimes but often just adds visual noise.

A trimmed custom format keeps that scan fast.
