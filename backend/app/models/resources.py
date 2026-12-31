from __future__ import annotations

from datetime import datetime
from decimal import Decimal
from typing import TYPE_CHECKING

from sqlalchemy import (
    BigInteger,
    CheckConstraint,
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
    from app.models.associations import Association


class Resource(Base):
    __tablename__ = "resource"
    __table_args__ = (
        CheckConstraint("type IN ('physical', 'human')", name="resource_type_check"),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    name: Mapped[str] = mapped_column(String(150), nullable=False)
    type: Mapped[str] = mapped_column(String(30), nullable=False)
    unit: Mapped[str | None] = mapped_column(String(50))
    description: Mapped[str | None] = mapped_column(Text)

    association_resources: Mapped[list[AssociationResource]] = relationship(
        back_populates="resource"
    )


class AssociationResource(Base):
    __tablename__ = "association_resource"
    __table_args__ = (
        UniqueConstraint(
            "id_association",
            "id_resource",
            name="association_resource_id_association_id_resource_key",
        ),
        CheckConstraint(
            "owned_quantity >= 0",
            name="association_resource_owned_quantity_check",
        ),
        CheckConstraint(
            "available_quantity >= 0",
            name="association_resource_available_quantity_check",
        ),
        CheckConstraint(
            "reserved_quantity >= 0",
            name="association_resource_reserved_quantity_check",
        ),
        CheckConstraint(
            "maximum_capacity IS NULL OR maximum_capacity >= 0",
            name="association_resource_maximum_capacity_check",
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
            name="association_resource_id_association_fkey",
        ),
        nullable=False,
    )
    id_resource: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("resource.id", name="association_resource_id_resource_fkey"),
        nullable=False,
    )
    owned_quantity: Mapped[Decimal | None] = mapped_column(
        Numeric(12, 2), server_default=text("0")
    )
    available_quantity: Mapped[Decimal | None] = mapped_column(
        Numeric(12, 2), server_default=text("0")
    )
    reserved_quantity: Mapped[Decimal | None] = mapped_column(
        Numeric(12, 2), server_default=text("0")
    )
    maximum_capacity: Mapped[Decimal | None] = mapped_column(Numeric(12, 2))
    updated_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )

    association: Mapped[Association] = relationship(
        back_populates="association_resources"
    )
    resource: Mapped[Resource] = relationship(back_populates="association_resources")
