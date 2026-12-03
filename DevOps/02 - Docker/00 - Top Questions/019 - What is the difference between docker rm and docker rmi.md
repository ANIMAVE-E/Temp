# What is the difference between docker rm and docker rmi

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-docker-rm-and-docker-rmi

#### **Interviewer:**

What is the difference between docker rm and docker rmi?

#### **Himanshu:**

Docker rm removes containers.

Docker rmi removes images.

#### **Interviewer:**

Is there a relationship between the two? Does removing an image automatically clean up its containers or the reverse?

#### **Himanshu:**

No. Neither happens automatically.

Removing a container does not remove the image it was created from. That image can still be used to create other containers.

Removing an image is blocked entirely if a container still exists that was created from it until that container is removed first.

#### **Interviewer:**

Why would Docker design it that way rather than cascading the removal automatically?

#### **Himanshu:**

Because both directions of automatic cascading would be surprising and potentially destructive.

Automatically deleting an image just because one container using it was removed would break every other container still using that same image.

Automatically deleting containers when their image is removed would silently destroy containers and any state in their writable layers.

Requiring explicit removal keeps both operations predictable and intentional.

#### **Interviewer:**

If you want to clean up both a container and its image together what is the actual sequence?

#### **Himanshu:**

Docker rm on the container first then docker rmi on the image in that order.

Docker rm -f can force stop and remove a running container in one step if needed.

The image removal still has to come afterward as a separate step. There is no single combined command for both.

#### **Interviewer:**

Have you seen someone confuse these two commands and run into an error because of it?

#### **Himanshu:**

Yes. Someone tried docker rmi against an image and got a confusing error about the image being referenced by a container they thought they had already cleaned up.

It turned out they had run docker stop but never followed it with docker rm.

A stopped container still counts as a reference to its image. Stopping alone does not remove that dependency.

Once we clarified that stop rm and rmi are three separate steps the confusion cleared up quickly.
