const { ReservationRepository } = require('./repositories/ReservationRepository');
const { EventBus } = require('./repositories/EventBus');
const { ShippingConsumer } = require('./services/ShippingConsumer');
const { ReservationService } = require('./services/ReservationService');

const reservationRepository = new ReservationRepository();
const eventBus = new EventBus();
const shippingConsumer = new ShippingConsumer(reservationRepository);
eventBus.subscribe((reservationId) => shippingConsumer.handleEvent(reservationId));
const reservationService = new ReservationService(reservationRepository, eventBus);
module.exports = { reservationRepository, eventBus, shippingConsumer, reservationService };
