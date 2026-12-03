# How does file permission inheritance work with setgid on directories

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-does-file-permission-inheritance-work-with-setgid-on-directories

#### **Interviewer:**

How does setgid work on a directory and why would you use it?

#### **Himanshu:**

Normally a new file created inside a directory takes the primary group of whoever created it.

With setgid set on the directory new files instead inherit the directory's group regardless of who creates them.

#### **Interviewer:**

Where would that matter in practice?

#### **Himanshu:**

Shared team directories are the classic case. Multiple users collaborating on the same set of files.

Without setgid each user's files end up with their own personal group and teammates can end up unable to write to files created by someone else.

With setgid on the shared directory every file created there automatically belongs to the shared team group.

#### **Interviewer:**

How would you set this up?

#### **Himanshu:**

Chmod g+s on the directory sets the setgid bit.

Combined with a shared group having write access and often a default umask adjustment so new files are group writable by default too.

#### **Interviewer:**

Does setgid on a directory propagate to subdirectories created inside it?

#### **Himanshu:**

Yes a subdirectory created inside a setgid directory also gets the setgid bit set on it automatically.

That is important. Without that propagation the inheritance behavior would break as soon as anyone created a nested subdirectory.

#### **Interviewer:**

Have you had to set this up to fix a real permissions headache?

#### **Himanshu:**

Yes a shared data directory kept accumulating files that only their original creator could modify.

Everyone else got permission denied trying to edit them.

Setting setgid on the directory combined with a shared group and a group writable umask fixed it going forward for new files.
