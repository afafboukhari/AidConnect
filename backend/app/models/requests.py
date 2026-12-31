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
    from app.models.associations import VolunteerAssociation
    from app.models.fulfillment import RequestAssignment, TakenNeed
    from app.models.geography import Location
    from app.models.users import HelpSeeker, User


class AIAnalysis(Base):
    __tablename__ = "ai_analysis"

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    generated_text: Mapped[str] = mapped_column(Text, nullable=False)
    created_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )
    model_version: Mapped[str | None] = mapped_column(String(100))

    requests: Mapped[list[Request]] = relationship(back_populates="ai_analysis")


class Request(Base):
    __tablename__ = "request"
    __table_args__ = (
        CheckConstraint(
            "urgency IN ('low', 'normal', 'high', 'critical')",
            name="request_urgency_check",
        ),
        CheckConstraint(
            "status IN ('pending', 'processing', 'assigned', 'partially_fulfilled', 'fulfilled', 'cancelled')",
            name="request_status_check",
        ),
        Index("idx_request_help_seeker", "id_help_seeker"),
        Index("idx_request_location", "id_location"),
        Index("idx_request_status", "status"),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_help_seeker: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("help_seeker.id", name="request_id_help_seeker_fkey"),
        nullable=False,
    )
    id_location: Mapped[int | None] = mapped_column(
        BigInteger,
        ForeignKey("location.id", name="request_id_location_fkey"),
    )
    id_ai_analysis: Mapped[int | None] = mapped_column(
        BigInteger,
        ForeignKey("ai_analysis.id", name="request_id_ai_analysis_fkey"),
    )
    description: Mapped[str | None] = mapped_column(Text)
    type: Mapped[str | None] = mapped_column(String(100))
    urgency: Mapped[str | None] = mapped_column(
        String(30), server_default=text("'normal'")
    )
    status: Mapped[str | None] = mapped_column(
        String(30), server_default=text("'pending'")
    )
    created_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )
    updated_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )

    help_seeker: Mapped[HelpSeeker] = relationship(back_populates="requests")
    location: Mapped[Location | None] = relationship(back_populates="requests")
    ai_analysis: Mapped[AIAnalysis | None] = relationship(back_populates="requests")
    inputs: Mapped[list[RequestInput]] = relationship(
        back_populates="request", passive_deletes=True
    )
    needs: Mapped[list[Need]] = relationship(
        back_populates="request", passive_deletes=True
    )
    status_history: Mapped[list[RequestStatusHistory]] = relationship(
        back_populates="request", passive_deletes=True
    )
    assignments: Mapped[list[RequestAssignment]] = relationship(
        back_populates="request"
    )
    feedbacks: Mapped[list[RequestFeedback]] = relationship(back_populates="request")
    volunteer_associations: Mapped[list[VolunteerAssociation]] = relationship(
        back_populates="request"
    )


class RequestInput(Base):
    __tablename__ = "request_input"
    __table_args__ = (
        CheckConstraint(
            "input_type IN ('text', 'voice', 'image')",
            name="request_input_input_type_check",
        ),
        CheckConstraint(
            "(input_type = 'text' AND content_text IS NOT NULL AND file_path IS NULL) "
            "OR (input_type IN ('voice', 'image') AND file_path IS NOT NULL AND content_text IS NULL)",
            name="request_input_check",
        ),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_request: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey(
            "request.id",
            ondelete="CASCADE",
            name="request_input_id_request_fkey",
        ),
        nullable=False,
    )
    input_type: Mapped[str] = mapped_column(String(20), nullable=False)
    content_text: Mapped[str | None] = mapped_column(Text)
    file_path: Mapped[str | None] = mapped_column(Text)
    created_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )

    request: Mapped[Request] = relationship(back_populates="inputs")


class Need(Base):
    __tablename__ = "need"
    __table_args__ = (
        CheckConstraint(
            "requested_value IS NULL OR requested_value >= 0",
            name="need_requested_value_check",
        ),
        Index("idx_need_request", "id_request"),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_request: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("request.id", ondelete="CASCADE", name="need_id_request_fkey"),
        nullable=False,
    )
    description: Mapped[str | None] = mapped_column(Text)
    type: Mapped[str] = mapped_column(String(100), nullable=False)
    requested_value: Mapped[Decimal | None] = mapped_column(Numeric(12, 2))
    unit: Mapped[str | None] = mapped_column(String(50))

    request: Mapped[Request] = relationship(back_populates="needs")
    taken_needs: Mapped[list[TakenNeed]] = relationship(back_populates="need")


class RequestStatusHistory(Base):
    __tablename__ = "request_status_history"

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_request: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey(
            "request.id",
            ondelete="CASCADE",
            name="request_status_history_id_request_fkey",
        ),
        nullable=False,
    )
    old_status: Mapped[str | None] = mapped_column(String(30))
    new_status: Mapped[str] = mapped_column(String(30), nullable=False)
    changed_by: Mapped[int | None] = mapped_column(
        BigInteger,
        ForeignKey("user.id", name="request_status_history_changed_by_fkey"),
    )
    changed_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )
    note: Mapped[str | None] = mapped_column(Text)

    request: Mapped[Request] = relationship(back_populates="status_history")
    changed_by_user: Mapped[User | None] = relationship(
        back_populates="status_changes"
    )


class RequestFeedback(Base):
    __tablename__ = "request_feedback"
    __table_args__ = (
        CheckConstraint(
            "confirmation_status IN ('confirmed', 'partially_received', 'not_received')",
            name="request_feedback_confirmation_status_check",
        ),
    )

    id: Mapped[int] = mapped_column(
        BigInteger, Identity(always=True), primary_key=True
    )
    id_request: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("request.id", name="request_feedback_id_request_fkey"),
        nullable=False,
    )
    id_help_seeker: Mapped[int] = mapped_column(
        BigInteger,
        ForeignKey("help_seeker.id", name="request_feedback_id_help_seeker_fkey"),
        nullable=False,
    )
    confirmation_status: Mapped[str] = mapped_column(String(30), nullable=False)
    comment: Mapped[str | None] = mapped_column(Text)
    created_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )

    request: Mapped[Request] = relationship(back_populates="feedbacks")
    help_seeker: Mapped[HelpSeeker] = relationship(back_populates="request_feedbacks")
