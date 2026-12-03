class JobRepository {
  constructor() { this.locks = new Map(); }

  isLocked(jobId) { return this.locks.get(jobId) === true; }
  setLocked(jobId, locked) { this.locks.set(jobId, locked); }
}
module.exports = { JobRepository };
