from __future__ import annotations

from datetime import date, datetime
from decimal import Decimal
from typing import TYPE_CHECKING

from sqlalchemy import (
    BigInteger,
    Boolean,
    CheckConstraint,
    Date,
    DateTime,
    ForeignKey,
    Identity,
    Numeric,
    String,
    Text,
    UniqueConstraint,
    func,
    text,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.database import Base

if TYPE_CHECKING:
    from app.models.associations import AssociationUser, VolunteerAssociation
    from app.models.fulfillment import SupportResponse
    from app.models.requests import Request, RequestFeedback, RequestStatusHistory


class User(Base):
    __tablename__ = "user"
    __table_args__ = (UniqueConstraint("email", name="user_email_key"),)

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    first_name: Mapped[str | None] = mapped_column(String(100))
    last_name: Mapped[str | None] = mapped_column(String(100))
    date_of_birth: Mapped[date | None] = mapped_column(Date)
    phone_number: Mapped[str | None] = mapped_column(String(30))
    email: Mapped[str | None] = mapped_column(String(255))
    password_hash: Mapped[str | None] = mapped_column(Text)
    urgency_contact: Mapped[str | None] = mapped_column(String(100))
    is_active: Mapped[bool | None] = mapped_column(Boolean, server_default=text("true"))
    is_verified: Mapped[bool | None] = mapped_column(
        Boolean, server_default=text("false")
    )
    created_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )

    help_seeker: Mapped[HelpSeeker | None] = relationship(
        back_populates="user", uselist=False, passive_deletes=True
    )
    volunteer: Mapped[Volunteer | None] = relationship(
        back_populates="user", uselist=False, passive_deletes=True
    )
    association_memberships: Mapped[list[AssociationUser]] = relationship(
        back_populates="user", passive_deletes=True
    )
    status_changes: Mapped[list[RequestStatusHistory]] = relationship(
        back_populates="changed_by_user"
    )


class HelpSeeker(Base):
    __tablename__ = "help_seeker"
    __table_args__ = (UniqueConstraint("id_user", name="help_seeker_id_user_key"),)

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_user: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("user.id", ondelete="CASCADE", name="help_seeker_id_user_fkey"),
        nullable=False,
    )

    user: Mapped[User] = relationship(back_populates="help_seeker")
    requests: Mapped[list[Request]] = relationship(back_populates="help_seeker")
    request_feedbacks: Mapped[list[RequestFeedback]] = relationship(
        back_populates="help_seeker"
    )


class Volunteer(Base):
    __tablename__ = "volunteer"
    __table_args__ = (
        UniqueConstraint("id_user", name="volunteer_id_user_key"),
        CheckConstraint(
            "availability_status IN ('available', 'unavailable', 'busy')",
            name="volunteer_availability_status_check",
        ),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_user: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("user.id", ondelete="CASCADE", name="volunteer_id_user_fkey"),
        nullable=False,
    )
    availability_status: Mapped[str | None] = mapped_column(
        String(30), server_default=text("'available'")
    )

    user: Mapped[User] = relationship(back_populates="volunteer")
    skills: Mapped[list[VolunteerSkill]] = relationship(
        back_populates="volunteer", passive_deletes=True
    )
    volunteer_associations: Mapped[list[VolunteerAssociation]] = relationship(
        back_populates="volunteer"
    )
    support_responses: Mapped[list[SupportResponse]] = relationship(
        back_populates="volunteer"
    )


class VolunteerSkill(Base):
    __tablename__ = "volunteer_skill"

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_volunteer: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey(
            "volunteer.id",
            ondelete="CASCADE",
            name="volunteer_skill_id_volunteer_fkey",
        ),
        nullable=False,
    )
    skill: Mapped[str] = mapped_column(String(150), nullable=False)
    description: Mapped[str | None] = mapped_column(Text)
    value: Mapped[Decimal | None] = mapped_column(Numeric(12, 2))
    unit: Mapped[str | None] = mapped_column(String(50))

    volunteer: Mapped[Volunteer] = relationship(back_populates="skills")
