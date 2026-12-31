from __future__ import annotations

from datetime import datetime
from typing import TYPE_CHECKING

from geoalchemy2 import Geography
from geoalchemy2.elements import WKBElement
from sqlalchemy import (
    BigInteger,
    Boolean,
    DateTime,
    ForeignKey,
    Identity,
    Index,
    String,
    Text,
    UniqueConstraint,
    func,
    text,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.database import Base

if TYPE_CHECKING:
    from app.models.fulfillment import RequestAssignment, SupportResponse
    from app.models.geography import Region
    from app.models.requests import Request
    from app.models.resources import AssociationResource
    from app.models.users import User, Volunteer


class Association(Base):
    __tablename__ = "association"
    __table_args__ = (
        Index("idx_association_coordinates", "coordinates", postgresql_using="gist"),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    name: Mapped[str] = mapped_column(String(200), nullable=False)
    description: Mapped[str | None] = mapped_column(Text)
    speciality: Mapped[str | None] = mapped_column(Text)
    wilaya: Mapped[str | None] = mapped_column(String(100))
    commune: Mapped[str | None] = mapped_column(String(100))
    coordinates: Mapped[WKBElement | None] = mapped_column(
        Geography(geometry_type="POINT", srid=4326, spatial_index=False)
    )
    active: Mapped[bool | None] = mapped_column(Boolean, server_default=text("true"))
    created_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )

    contacts: Mapped[list[AssociationContact]] = relationship(
        back_populates="association", passive_deletes=True
    )
    association_regions: Mapped[list[AssociationRegion]] = relationship(
        back_populates="association", passive_deletes=True
    )
    association_users: Mapped[list[AssociationUser]] = relationship(
        back_populates="association", passive_deletes=True
    )
    association_resources: Mapped[list[AssociationResource]] = relationship(
        back_populates="association", passive_deletes=True
    )
    request_assignments: Mapped[list[RequestAssignment]] = relationship(
        back_populates="association"
    )
    volunteer_associations: Mapped[list[VolunteerAssociation]] = relationship(
        back_populates="association"
    )
    support_responses: Mapped[list[SupportResponse]] = relationship(
        back_populates="association"
    )


class AssociationContact(Base):
    __tablename__ = "association_contact"

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_association: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey(
            "association.id",
            ondelete="CASCADE",
            name="association_contact_id_association_fkey",
        ),
        nullable=False,
    )
    contact_type: Mapped[str] = mapped_column(String(50), nullable=False)
    contact_info: Mapped[str] = mapped_column(Text, nullable=False)

    association: Mapped[Association] = relationship(back_populates="contacts")


class AssociationRegion(Base):
    __tablename__ = "association_region"
    __table_args__ = (
        UniqueConstraint(
            "id_association",
            "id_region",
            name="association_region_id_association_id_region_key",
        ),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_association: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey(
            "association.id",
            ondelete="CASCADE",
            name="association_region_id_association_fkey",
        ),
        nullable=False,
    )
    id_region: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey(
            "region.id",
            ondelete="CASCADE",
            name="association_region_id_region_fkey",
        ),
        nullable=False,
    )

    association: Mapped[Association] = relationship(
        back_populates="association_regions"
    )
    region: Mapped[Region] = relationship(back_populates="association_regions")


class AssociationUser(Base):
    __tablename__ = "association_user"
    __table_args__ = (
        UniqueConstraint(
            "id_user",
            "id_association",
            name="association_user_id_user_id_association_key",
        ),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_user: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey(
            "user.id",
            ondelete="CASCADE",
            name="association_user_id_user_fkey",
        ),
        nullable=False,
    )
    id_association: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey(
            "association.id",
            ondelete="CASCADE",
            name="association_user_id_association_fkey",
        ),
        nullable=False,
    )
    role: Mapped[str] = mapped_column(String(50), nullable=False)
    is_active: Mapped[bool | None] = mapped_column(Boolean, server_default=text("true"))

    user: Mapped[User] = relationship(back_populates="association_memberships")
    association: Mapped[Association] = relationship(back_populates="association_users")


class VolunteerAssociation(Base):
    __tablename__ = "volunteer_association"
    __table_args__ = (
        Index("idx_volunteer_association_request", "id_request"),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_volunteer: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("volunteer.id", name="volunteer_association_id_volunteer_fkey"),
        nullable=False,
    )
    id_association: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("association.id", name="volunteer_association_id_association_fkey"),
        nullable=False,
    )
    id_request: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("request.id", name="volunteer_association_id_request_fkey"),
        nullable=False,
    )
    participation_date: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )
    role: Mapped[str | None] = mapped_column(String(100))
    is_active: Mapped[bool | None] = mapped_column(Boolean, server_default=text("true"))

    volunteer: Mapped[Volunteer] = relationship(back_populates="volunteer_associations")
    association: Mapped[Association] = relationship(
        back_populates="volunteer_associations"
    )
    request: Mapped[Request] = relationship(back_populates="volunteer_associations")
