class JobRepository {
  constructor() { this.lockExpiry = new Map(); }

  getLockExpiry(jobId) { return this.lockExpiry.has(jobId) ? this.lockExpiry.get(jobId) : null; }
  setLock(jobId, expiresAt) { this.lockExpiry.set(jobId, expiresAt); }
}
module.exports = { JobRepository };
