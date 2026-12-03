class JobRepository {
  constructor() { this.jobs = new Map(); this.totalCredited = 0; }
  createJob(jobId, status) { this.jobs.set(jobId, status); }
  getStatus(jobId) { return this.jobs.get(jobId) || null; }
  setStatus(jobId, status) { this.jobs.set(jobId, status); }
  getTotalCredited() { return this.totalCredited; }
  setTotalCredited(amount) { this.totalCredited = amount; }
}
module.exports = { JobRepository };
