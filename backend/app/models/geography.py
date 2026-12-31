from __future__ import annotations

from typing import TYPE_CHECKING

from geoalchemy2 import Geography
from geoalchemy2.elements import WKBElement
from sqlalchemy import (
    BigInteger,
    Boolean,
    Identity,
    Index,
    String,
    UniqueConstraint,
    text,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.database import Base

if TYPE_CHECKING:
    from app.models.associations import AssociationRegion
    from app.models.requests import Request


class Location(Base):
    __tablename__ = "location"
    __table_args__ = (
        Index("idx_location_coordinates", "coordinates", postgresql_using="gist"),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    wilaya: Mapped[str | None] = mapped_column(String(100))
    commune: Mapped[str | None] = mapped_column(String(100))
    coordinates: Mapped[WKBElement | None] = mapped_column(
        Geography(geometry_type="POINT", srid=4326, spatial_index=False)
    )
    automatically_retrieved: Mapped[bool | None] = mapped_column(
        Boolean, server_default=text("false")
    )

    requests: Mapped[list[Request]] = relationship(back_populates="location")


class Region(Base):
    __tablename__ = "region"
    __table_args__ = (
        UniqueConstraint("wilaya", "commune", name="region_wilaya_commune_key"),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    wilaya: Mapped[str] = mapped_column(String(100), nullable=False)
    commune: Mapped[str] = mapped_column(String(100), nullable=False)

    association_regions: Mapped[list[AssociationRegion]] = relationship(
        back_populates="region", passive_deletes=True
    )
