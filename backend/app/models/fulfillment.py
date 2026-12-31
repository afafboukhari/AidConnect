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
    Index,
    Numeric,
    String,
    Text,
    func,
    text,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.database import Base

if TYPE_CHECKING:
    from app.models.associations import Association
    from app.models.requests import Need, Request
    from app.models.users import Volunteer


class RequestAssignment(Base):
    __tablename__ = "request_assignment"
    __table_args__ = (
        CheckConstraint(
            "status IN ('proposed', 'pending_acceptance', 'accepted', 'in_progress', 'partially_delivered', 'completed', 'declined', 'cancelled')",
            name="request_assignment_status_check",
        ),
        Index("idx_request_assignment_request", "id_request"),
        Index("idx_request_assignment_association", "id_association"),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_request: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("request.id", name="request_assignment_id_request_fkey"),
        nullable=False,
    )
    id_association: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("association.id", name="request_assignment_id_association_fkey"),
        nullable=False,
    )
    description: Mapped[str | None] = mapped_column(Text)
    status: Mapped[str | None] = mapped_column(
        String(30), server_default=text("'proposed'")
    )
    assigned_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )
    completed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    request: Mapped[Request] = relationship(back_populates="assignments")
    association: Mapped[Association] = relationship(
        back_populates="request_assignments"
    )
    taken_needs: Mapped[list[TakenNeed]] = relationship(
        back_populates="request_assignment", passive_deletes=True
    )
    support_requests: Mapped[list[SupportRequest]] = relationship(
        back_populates="request_assignment", passive_deletes=True
    )


class TakenNeed(Base):
    __tablename__ = "taken_need"
    __table_args__ = (
        CheckConstraint(
            "committed_value > 0",
            name="taken_need_committed_value_check",
        ),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_request_assignment: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey(
            "request_assignment.id",
            ondelete="CASCADE",
            name="taken_need_id_request_assignment_fkey",
        ),
        nullable=False,
    )
    id_need: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("need.id", name="taken_need_id_need_fkey"),
        nullable=False,
    )
    committed_value: Mapped[Decimal] = mapped_column(Numeric(12, 2), nullable=False)
    unit: Mapped[str | None] = mapped_column(String(50))

    request_assignment: Mapped[RequestAssignment] = relationship(
        back_populates="taken_needs"
    )
    need: Mapped[Need] = relationship(back_populates="taken_needs")
    covered_needs: Mapped[list[CoveredNeed]] = relationship(
        back_populates="taken_need", passive_deletes=True
    )


class CoveredNeed(Base):
    __tablename__ = "covered_need"
    __table_args__ = (
        CheckConstraint(
            "delivered_value > 0",
            name="covered_need_delivered_value_check",
        ),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_taken_need: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey(
            "taken_need.id",
            ondelete="CASCADE",
            name="covered_need_id_taken_need_fkey",
        ),
        nullable=False,
    )
    delivered_value: Mapped[Decimal] = mapped_column(Numeric(12, 2), nullable=False)
    delivery_date: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )
    description: Mapped[str | None] = mapped_column(Text)

    taken_need: Mapped[TakenNeed] = relationship(back_populates="covered_needs")


class SupportRequest(Base):
    __tablename__ = "support_request"
    __table_args__ = (
        CheckConstraint(
            "status IN ('open', 'in_progress', 'closed', 'cancelled')",
            name="support_request_status_check",
        ),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_request_assignment: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey(
            "request_assignment.id",
            ondelete="CASCADE",
            name="support_request_id_request_assignment_fkey",
        ),
        nullable=False,
    )
    description: Mapped[str | None] = mapped_column(Text)
    status: Mapped[str | None] = mapped_column(
        String(30), server_default=text("'open'")
    )
    created_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )
    closed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    request_assignment: Mapped[RequestAssignment] = relationship(
        back_populates="support_requests"
    )
    responses: Mapped[list[SupportResponse]] = relationship(
        back_populates="support_request", passive_deletes=True
    )


class SupportResponse(Base):
    __tablename__ = "support_response"
    __table_args__ = (
        CheckConstraint(
            "(id_association IS NOT NULL) <> (id_volunteer IS NOT NULL)",
            name="support_response_check",
        ),
        CheckConstraint(
            "status IN ('pending', 'accepted', 'declined', 'cancelled')",
            name="support_response_status_check",
        ),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_support_request: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey(
            "support_request.id",
            ondelete="CASCADE",
            name="support_response_id_support_request_fkey",
        ),
        nullable=False,
    )
    id_association: Mapped[int | None] = mapped_column(
        BigInteger,
        ForeignKey("association.id", name="support_response_id_association_fkey"),
    )
    id_volunteer: Mapped[int | None] = mapped_column(
        BigInteger,
        ForeignKey("volunteer.id", name="support_response_id_volunteer_fkey"),
    )
    description: Mapped[str | None] = mapped_column(Text)
    status: Mapped[str | None] = mapped_column(
        String(30), server_default=text("'pending'")
    )
    created_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )

    support_request: Mapped[SupportRequest] = relationship(back_populates="responses")
    association: Mapped[Association | None] = relationship(
        back_populates="support_responses"
    )
    volunteer: Mapped[Volunteer | None] = relationship(
        back_populates="support_responses"
    )
