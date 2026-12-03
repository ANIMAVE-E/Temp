const { JobRepository } = require('./repositories/JobRepository');
const { JobService } = require('./services/JobService');

const jobRepository = new JobRepository();
const jobService = new JobService(jobRepository);
module.exports = { jobRepository, jobService };
