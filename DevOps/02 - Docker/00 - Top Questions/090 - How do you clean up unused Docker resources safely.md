# How do you clean up unused Docker resources safely

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-do-you-clean-up-unused-docker-resources-safely

#### **Interviewer:**

How would you clean up unused Docker resources safely without risking removing something you still need?

#### **Himanshu:**

Starting narrow and specific then broadening only as needed is generally the safer approach.

Docker container prune for stopped containers and docker image prune for dangling images each target a specific category.

#### **Interviewer:**

Why would starting narrow like that be safer than just running the more comprehensive docker system prune right away?

#### **Himanshu:**

Docker system prune is more aggressive by default.

On a shared host that scope can occasionally catch something someone else was still relying on.

#### **Interviewer:**

What specific flags or filters would you use to make a prune operation safer and more targeted?

#### **Himanshu:**

- An age filter only removes things older than a specific threshold rather than everything unused
- The -a flag on image prune is worth being especially cautious with since it removes all unused images not just dangling ones
- Reviewing docker ps -a and docker images output manually before running anything destructive

#### **Interviewer:**

Is there a good way to automate this cleanup on a schedule while still keeping it safe?

#### **Himanshu:**

Yes. A scheduled job using a conservative age filter running during a low traffic window gives you most of the real benefit.

Logging exactly what got removed each time is also worth doing.

#### **Interviewer:**

Have you ever had a prune operation accidentally remove something that was still needed?

#### **Himanshu:**

Yes. An overly aggressive image prune run manually without much thought removed a base image a build in progress on a different CI job was actively relying on.

Since that specific incident we standardized on age filtered scheduled prune jobs rather than ever running a broad unfiltered prune manually.
