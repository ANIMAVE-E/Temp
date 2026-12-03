class JobRepository {
  constructor() { this.jobs = new Map(); this.totalCredited = 0; }
  createJob(jobId, status) { this.jobs.set(jobId, status); }
  getStatus(jobId) { return this.jobs.get(jobId) || null; }
  setStatus(jobId, status) { this.jobs.set(jobId, status); }
  creditAccount(amount) { this.totalCredited += amount; }
  getTotalCredited() { return this.totalCredited; }
}
module.exports = { JobRepository };
