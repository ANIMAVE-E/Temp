from models.user import create_user
from validators.email_validator import validate_email
from exceptions.validation_exception import ValidationException


class RegistrationService:
    def __init__(self, user_repository):
        self.user_repository = user_repository
        self.next_id = 1

    def register(self, email, name):
        validation = validate_email(email)
        if not validation['valid']:
            raise ValidationException(', '.join(validation['errors']))
        user = create_user(self.next_id, email, name)
        self.next_id += 1
        self.user_repository.save(user)
        return user
