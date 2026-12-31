"""Business logic for authentication and registration workflows."""

from __future__ import annotations

from sqlalchemy import func, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.models.associations import Association, AssociationContact, AssociationUser
from app.models.users import User
from app.schemas.auth import AssociationRegisterRequest
from app.services.security import hash_password


class DuplicateAccountError(Exception):
    """Raised when an account with the same email or phone number already exists."""

    def __init__(self, message: str) -> None:
        super().__init__(message)
        self.message = message


def register_association(
    db: Session,
    payload: AssociationRegisterRequest,
) -> tuple[User, Association, AssociationUser]:
    """Atomically create a contact ``User``, ``Association``, membership, and contacts."""
    existing_email = db.execute(
        select(User.id).where(func.lower(User.email) == payload.email.lower())
    ).scalar_one_or_none()
    if existing_email is not None:
        raise DuplicateAccountError(
            "يوجد حساب مسجل بهذا البريد الإلكتروني بالفعل."
        )

    existing_phone = db.execute(
        select(User.id).where(User.phone_number == payload.phone_number)
    ).scalar_one_or_none()
    if existing_phone is not None:
        raise DuplicateAccountError(
            "يوجد حساب مسجل برقم الهاتف هذا بالفعل."
        )

    user = User(
        first_name=payload.contact_first_name,
        last_name=payload.contact_last_name,
        phone_number=payload.phone_number,
        email=payload.email,
        password_hash=hash_password(payload.password),
        is_active=True,
        is_verified=False,
    )
    association = Association(
        name=payload.association_name,
        active=True,
    )

    try:
        db.add(user)
        db.add(association)
        db.flush()

        membership = AssociationUser(
            id_user=user.id,
            id_association=association.id,
            role="admin",
            is_active=True,
        )
        db.add(membership)
        db.add(
            AssociationContact(
                id_association=association.id,
                contact_type="phone",
                contact_info=payload.phone_number,
            )
        )
        db.add(
            AssociationContact(
                id_association=association.id,
                contact_type="email",
                contact_info=payload.email,
            )
        )

        db.commit()
    except IntegrityError as exc:
        db.rollback()
        raise DuplicateAccountError(
            "تعذّر إنشاء الحساب لأن البريد الإلكتروني أو رقم الهاتف مستخدم مسبقاً."
        ) from exc

    db.refresh(user)
    db.refresh(association)
    db.refresh(membership)
    return user, association, membership
