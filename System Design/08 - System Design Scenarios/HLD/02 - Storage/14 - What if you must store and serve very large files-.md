# What if you must store and serve very large files?

*HLD › Storage*

Difficulty: **Medium** · Read: 10 min · Tags: blobstorage, chunking, cdn

> Storing and serving large files with object storage, chunked resumable uploads, and CDN delivery.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-large-file-storage

#### **Interviewer:**

What if you must store and serve very large files, like videos or backups?

#### **Himanshu:**

Large files do not belong in a normal database. Databases are built for small structured records, and stuffing big binary files into them bloats the database, slows queries, and makes backups painful. Instead, large files go into object storage, which is built exactly for this, and you keep only a reference to each file in the database.

The basic split is:

- store the actual file bytes in object storage built for large objects
- keep only metadata and the storage path in the database
- serve the file to users through a delivery layer, not directly from the application

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Think of a library. The librarian keeps a small card for each book in a card catalog, with the title and the shelf location. The heavy books themselves sit on the shelves, not in the catalog. To find a book you check the small card, then go to the shelf.

The database is the card catalog holding small references, and object storage is the shelves holding the heavy files.

#### **Interviewer:**

How do you handle uploading a very large file reliably?

#### **Himanshu:**

You do not upload it as one giant request, because if the connection drops near the end, you would have to start over. Instead you split the file into chunks and upload them in parts.

- break the file into smaller chunks and upload each one separately
- retry only the chunks that fail, not the whole file
- let uploads resume from where they stopped instead of restarting
- reassemble the chunks into the final object once all parts arrive

#### **Interviewer:**

How do you serve large files efficiently to many users?

#### **Himanshu:**

I would not stream them through the application servers, because that wastes their bandwidth and capacity. Instead I put a content delivery network in front of the storage, so files are cached at edge locations near users and served directly from there. For private files I hand the client a short lived signed URL that lets them download straight from storage or the edge for a limited time, so the application never has to relay the bytes itself.

#### **Interviewer:**

What else should you consider?

#### **Himanshu:**

- store large media in multiple sizes or formats so clients fetch what they need
- set lifecycle rules to move old files to cheaper cold storage
- replicate important files across locations for durability
- track metadata like size, type, and owner in the database for access control

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

Large files should live in object storage, not the database, with the database holding only references.

My approach is to:

- store the file bytes in object storage and metadata in the database
- upload in resumable chunks so failures do not restart the whole transfer
- serve files through a content delivery network with signed URLs for private ones
- use lifecycle rules and replication for cost and durability

The key idea is to keep the database small and let storage and delivery layers handle the heavy bytes.
