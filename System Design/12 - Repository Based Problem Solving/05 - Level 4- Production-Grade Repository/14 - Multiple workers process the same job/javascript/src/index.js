const { JobRepository } = require('./repositories/JobRepository');
const { WorkerService } = require('./services/WorkerService');

const jobRepository = new JobRepository();
const workerService = new WorkerService(jobRepository);
module.exports = { jobRepository, workerService };
