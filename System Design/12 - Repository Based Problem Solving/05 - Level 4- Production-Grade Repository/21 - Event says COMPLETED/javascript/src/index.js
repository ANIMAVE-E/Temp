const { EventRepository } = require('./repositories/EventRepository');
const { EventService } = require('./services/EventService');

const eventRepository = new EventRepository();
const eventService = new EventService(eventRepository);
module.exports = { eventRepository, eventService };
