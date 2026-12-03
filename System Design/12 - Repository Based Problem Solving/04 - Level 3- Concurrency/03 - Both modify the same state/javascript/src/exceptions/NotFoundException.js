const { DomainException } = require('./DomainException');

class NotFoundException extends DomainException {}
module.exports = { NotFoundException };
