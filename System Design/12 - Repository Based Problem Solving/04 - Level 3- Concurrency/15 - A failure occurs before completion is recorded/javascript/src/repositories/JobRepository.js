class JobRepository {
  constructor() {
    this.jobs = new Map();
    this.totalCredited = 0;
    this.creditedJobIds = new Set();
  }
  createJob(jobId, status) { this.jobs.set(jobId, status); }
  getStatus(jobId) { return this.jobs.get(jobId) || null; }
  setStatus(jobId, status) { this.jobs.set(jobId, status); }
  // Crediting a job's account is recorded as its own durable ledger
  // entry, independent of whatever the job's status field says.
  creditAccount(jobId, amount) {
    this.totalCredited += amount;
    this.creditedJobIds.add(jobId);
  }
  hasBeenCredited(jobId) { return this.creditedJobIds.has(jobId); }
  getTotalCredited() { return this.totalCredited; }
}
module.exports = { JobRepository };
