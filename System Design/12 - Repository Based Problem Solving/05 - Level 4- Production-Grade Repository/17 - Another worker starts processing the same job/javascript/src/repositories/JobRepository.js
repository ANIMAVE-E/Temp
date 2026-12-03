class JobRepository {
  constructor() { this.locks = new Map(); }

  getLock(jobId) { return this.locks.has(jobId) ? this.locks.get(jobId) : null; }
  setLock(jobId, ownerId, expiresAt) { this.locks.set(jobId, { ownerId, expiresAt }); }
  clearLock(jobId) { this.locks.delete(jobId); }
}
module.exports = { JobRepository };
