const { DomainException } = require('./DomainException');

class ValidationException extends DomainException {}
module.exports = { ValidationException };
