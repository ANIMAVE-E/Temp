const { ResourceRepository } = require('./repositories/ResourceRepository');
const { ReservationRepository } = require('./repositories/ReservationRepository');
const { CancellationService } = require('./services/CancellationService');

const resourceRepository = new ResourceRepository();
const reservationRepository = new ReservationRepository();
const cancellationService = new CancellationService(reservationRepository, resourceRepository);
module.exports = { resourceRepository, reservationRepository, cancellationService };
