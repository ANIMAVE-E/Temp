from exceptions.domain_exception import DomainException


class DuplicateEmailException(DomainException):
    def __init__(self, email):
        super().__init__(f'Email {email} is already registered')
        self.email = email
