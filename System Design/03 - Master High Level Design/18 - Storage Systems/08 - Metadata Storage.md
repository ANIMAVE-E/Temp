# Metadata Storage

*Master High Level Design › Storage Systems*

Source: https://algorithmxlr8.io/hld/metadata-storage

A photo backup app from Hubballi stores 2 billion photos for its users. The first version kept everything in object storage. Each photo's key looked like a path with the user ID and album name and file name. To show an album the app listed every key under that prefix.

As users grew the cracks showed. Listing a large album needed many slow list calls of 1,000 keys each. Searching for photos from last December or from Goa was impossible without downloading every photo's EXIF data. Renaming an album meant copying every photo to a new key and deleting the old one. A user with 1,200 photos in one album waited minutes.

The photos themselves were fine. The problem was that facts about the photos were buried inside their names.

![The photo app keeps owner and album and date and size and hash and storage key in a metadata database and the 3 MB photo bytes in object storage linked by the storage key](../images/metadata-storage/overview.png)

*Metadata lives in a database and bytes live in object storage*

This topic explains **metadata storage**. You will learn why systems keep data about data apart from the data itself and how real systems such as HDFS and Dropbox and Facebook's photo store do it. You will also learn how to keep metadata and bytes consistent and how to scale metadata when it becomes the bottleneck.

---

## 1. What Is Metadata Storage?

Metadata is data that describes other data. For a photo the bytes are the data. Its owner and album and date taken and size and location and storage key are metadata. Metadata storage is the system that keeps those descriptions so they can be searched and updated quickly.

| Data | Its Metadata |
|---|---|
| A photo | Owner and album and date taken and camera and location and size |
| A file in a shared drive | Name and folder and owner and permissions and versions |
| A video | Title and duration and available qualities and segment locations |
| A block in a distributed file system | Which file it belongs to and which machines hold copies |

> 💡 **Think of a Library Catalogue**
> 
> A library keeps books on shelves and keeps a catalogue at the front desk. The catalogue lists each book's title and author and subject and shelf number.
> 
> To find every book about Indian history you search the catalogue in seconds. You walk to the shelves only for the books you want. Moving a book to a new shelf means changing one catalogue card.
> 
> **Metadata storage is that catalogue. The shelves hold the bytes and the catalogue holds everything you search by.**

---

## 2. Why Separate Metadata From Data

Metadata and data behave so differently that one store rarely suits both.

| Property | Metadata | Data |
|---|---|---|
| Size per item | Hundreds of bytes to a few KB | KB to many GB |
| How it is read | Queried and filtered and sorted | Streamed from start to end |
| How often it changes | Often such as renames and tags and sharing | Rarely or never |
| What it needs | Indexes and transactions and low latency | Cheap capacity and high throughput |
| Best home | A database or an in memory index | Object storage or a block store |

Keeping them apart lets each side use the right tool. The database stays small enough to index well. The object store holds petabytes cheaply. The storage key in the metadata row is the link between the two.

---

## 3. Kinds of Metadata

Metadata comes from three sources.

| Kind | Examples | Where It Comes From |
|---|---|---|
| System metadata | Size and checksum and storage key and created time | Written by the storage service |
| User metadata | File name and album and tags and sharing settings | Set by users |
| Derived metadata | EXIF date and GPS location and detected faces and labels | Extracted later by background jobs |

Derived metadata is often the most valuable. A search for beach photos from December works only because a job read each photo's EXIF data and ran an image labelling model and stored the results as metadata.

---

## 4. How Real Systems Do It

Every large storage system splits metadata from data in its own way.

| System | Metadata | Data |
|---|---|---|
| HDFS | A NameNode keeps the whole namespace and block map in memory | DataNodes store blocks of files |
| Google File System | A single master holds file and chunk metadata in memory | Chunk servers store 64 MB chunks |
| Ceph | Metadata servers handle file system names and the CRUSH algorithm computes object locations | Object storage daemons store objects |
| Facebook Haystack | A compact in memory index maps each photo to its offset in a large file | Large volume files holding many photos |
| Dropbox | A MySQL based metadata system tracks files and folders and versions | Content addressed blocks in its own block store |

Haystack is a good lesson. Facebook found that reading a photo from a normal file system needed several disk seeks just for file system metadata before reaching the bytes. Keeping a tiny metadata record per photo in memory cut each read to about one disk operation.

Ceph shows another idea. Instead of storing where each object lives it computes the location from the object name using CRUSH. That removes a giant lookup table from the hot path.

---

## 5. Choosing a Metadata Store

The right store depends on how metadata is queried.

| Store | Strength | Good For |
|---|---|---|
| Relational database | Rich queries and transactions for moves and renames | File systems and drives and photo libraries up to large scale |
| Distributed key value store | Huge scale with simple lookups by key | Billions of objects looked up by ID |
| In memory index | Very low latency | Hot paths such as a NameNode or a photo index |
| Search engine | Full text and tag and range search | A secondary index for discovery features |

Many systems use two. A relational or key value store is the source of truth. A search engine such as Elasticsearch is fed from it for flexible search. If the search index breaks it can be rebuilt from the source of truth.

---

## 6. Designing the Metadata Schema

A good metadata schema makes common operations cheap.

- **One row per object:** ID and owner and name and size and checksum and storage key and timestamps.
- **Folders as rows:** each folder or album has an ID and a parent ID so the tree lives in the database.
- **Versions table:** each version row points to its own storage key so old versions can be restored.
- **Sharing table:** rows that grant users or groups access to an object or folder.
- **Shard by owner:** almost every query is about one user's files so the owner ID makes a natural shard key.

Separating names from storage keys is the biggest win. The storage key should be an ID or a content hash that never changes. The user facing name and folder live only in metadata.

![Moving the Goa trip album into the Trips folder updates one parent ID row in a few milliseconds with metadata in a database while using paths as object keys means copying 1,200 photos and deleting the old keys over minutes](../images/metadata-storage/rename.png)

*A rename touches one metadata row instead of every file*

With this design renaming or moving a folder of any size is a single change to one metadata row. No bytes move at all. Object storage such as S3 has no rename operation so systems that encode paths in keys must copy and delete every object.

---

## 7. Keeping Metadata and Data Consistent

Metadata and bytes live in two systems with no shared transaction. Every upload and delete must handle failures between the two steps.

### 7.1 Uploads

![The upload service inserts a pending metadata row then puts the bytes in object storage and marks the row ready while a cleanup job removes old pending rows and bytes with no row](../images/metadata-storage/upload.png)

*Pending rows and cleanup keep both sides in step*

1. Insert a metadata row with status pending and a new storage key.
2. Upload the bytes to object storage under that key.
3. Mark the row ready only after the upload succeeds.
4. Show only ready rows to users.

If the server crashes after step 1 a pending row is left behind. If it crashes after step 2 bytes exist with a pending row. A cleanup job handles both by removing pending rows older than a day and their bytes.

### 7.2 Deletes

Delete in the opposite order. First mark the metadata row as deleted so users stop seeing it. Later a garbage collector removes the bytes. Deleting bytes first risks a row that points to nothing if the second step fails.

### 7.3 Reconciliation

A periodic job compares the two sides. It finds objects in storage with no metadata row and rows whose bytes are missing. Orphan bytes cost money and missing bytes are a real data loss that must raise an alert.

---

## 8. Permissions and Change Feeds

Two more jobs fall naturally on the metadata store.

### 8.1 Access Control

Every read starts with a permission check against metadata. Is this user the owner or does a sharing row grant access to the file or to any folder above it? Only after the check passes does the service hand out the bytes usually through a short lived signed URL as the **Signed URLs and Signed Cookies** topic explains. Folder permissions inherit downward so the check walks up the parent chain. Caching the resolved permissions for a short time keeps this fast.

### 8.2 Change Feeds for Sync

Desktop and mobile sync clients need to know what changed since they last looked. The metadata store keeps an ordered journal of changes per user such as created and renamed and deleted. Each client remembers a cursor into that journal. On reconnect it asks for every change after its cursor and applies them locally. Sync tools such as Dropbox work this way. Without a journal a client would have to compare its whole file list with the server every time.

---

## 9. Scaling Metadata

In many large systems metadata becomes the bottleneck long before the data store does.

- **The small files problem:** HDFS keeps about 150 bytes of NameNode memory for each file and each block. A hundred million small files need tens of GB of NameNode memory. HDFS Federation splits the namespace across several NameNodes for this reason.
- **Hot folders:** a shared folder with millions of files or thousands of writers concentrates load. Split large folders or shard their entries by a hash of the name.
- **Listing large folders:** always paginate with a cursor and an index on parent ID and name.
- **Caching:** folder listings and permissions are read far more than they change so short caches help a lot.
- **Sharding:** spread users across metadata shards by owner ID as the **Sharding** topic describes.

---

## 10. Derived Metadata Pipelines

Rich search depends on metadata that no user typed.

1. An upload event lands on a queue.
2. Workers read the photo and extract EXIF date and camera and GPS location.
3. Other workers create thumbnails and run labelling and face grouping models.
4. Results are written back to the metadata store and indexed in the search engine.

Run these steps asynchronously so uploads stay fast. Store the version of each model used so labels can be regenerated when a better model arrives.

Data lakes use the same split at a larger scale. Files in object storage hold the rows and a catalogue such as the Hive Metastore or AWS Glue Data Catalog holds table names and columns and the list of files that make up each table and partition. Query engines read the catalogue first to know which files to open.

---

## 11. A Worked Example

The Hubballi app stores 2 billion photos averaging 3 MB each. Each metadata row with indexes takes about 1 KB.

> 💡 **Dry Run**
> 
> - **Data size:** 2 billion × 3 MB = 6 PB of photos in object storage.
> - **Metadata size:** 2 billion × 1 KB = about 2 TB. That is about 3,000 times smaller than the data.
> - **Sharding:** 2 TB split across 8 database shards by owner ID gives about 250 GB per shard which fits comfortably on modern database servers.
> - **Listing an album of 1,200 photos before:** two list calls of 1,000 keys plus a metadata fetch per photo for dates. Several seconds.
> - **Listing it after:** one indexed query on album ID ordered by date returns the first page of 100 rows in about 10 ms.
> - **Renaming the album:** one row update instead of copying 1,200 objects totalling 3.6 GB.
> - **Search for Goa in December:** a search index built from EXIF location and date answers in about 50 ms.

| Operation | Keys as Paths in Object Storage | Metadata Database |
|---|---|---|
| List an album | Several seconds | About 10 ms per page |
| Rename an album | Copy and delete every photo | One row update |
| Search by place and date | Not practical | About 50 ms |
| Storage for descriptions | Spread across object keys | About 2 TB across 8 shards |

---

## 12. Common Mistakes

Metadata problems tend to appear only at scale.

- **Encoding names and folders in object keys:** renames become copies and listings become slow.
- **Listing object storage to answer user queries:** list calls are slow and cannot filter by date or tag.
- **Writing metadata and bytes with no failure plan:** orphans and dangling rows build up.
- **Deleting bytes before metadata:** users see files that no longer exist.
- **Millions of tiny files in HDFS:** the NameNode runs out of memory.
- **Unpaginated folder listings:** one huge folder times out every request.
- **Search index as the only copy:** it cannot be rebuilt if it breaks.

---

## 13. Questions Interviewers Ask

Metadata storage comes up in designs for Google Drive and Dropbox and photo apps and video platforms. These answers cover the usual follow ups.

- **Why separate metadata from file bytes?** Metadata is small and queried and changed often while bytes are large and rarely change. Each needs a different store.
- **Where would you store metadata?** A sharded relational or key value database as the source of truth with a search engine for discovery.
- **How do you make rename cheap?** Store names and folders only in metadata and use stable IDs or hashes as storage keys.
- **How do you keep metadata and bytes consistent?** Pending rows during upload and soft deletes before byte removal plus a reconciliation job.
- **What is the small files problem?** Metadata per file is fixed so millions of tiny files overwhelm the metadata server.
- **How would you support search by place and date?** Extract EXIF and labels in background jobs and index them in a search engine.

> **Golden Rule**
> 
> Keep facts about your data in a store built for queries and keep the bytes in a store built for capacity. Link them with stable keys and plan for failures between the two.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Metadata | Data that describes other data |
| Split | Metadata in a database and file contents in object storage |
| Link | Stable storage key or content hash |
| Kinds | System and user and derived |
| Rename | One metadata update and no bytes move |
| Upload | Pending row then bytes then mark ready |
| Delete | Soft delete metadata then garbage collect bytes |
| Reconcile | Find orphan bytes and missing bytes |
| Scale | Shard by owner and paginate listings |
| Small files | Fixed metadata cost per file overwhelms masters |
| Search | Derived metadata indexed in a search engine |
| Sync | Ordered change journal with a cursor per client |
