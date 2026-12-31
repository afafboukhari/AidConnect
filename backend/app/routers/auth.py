"""Authentication and registration API routes."""

from __future__ import annotations

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.schemas.auth import (
    AssociationRegisterRequest,
    AssociationRegisterResponse,
    AssociationSummary,
    AssociationUserSummary,
)
from app.services.auth_service import DuplicateAccountError, register_association

router = APIRouter(prefix="/api/v1/auth", tags=["Authentication"])


@router.post(
    "/register/association",
    response_model=AssociationRegisterResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Register an association account and its primary contact user",
)
def register_association_endpoint(
    payload: AssociationRegisterRequest,
    db: Session = Depends(get_db),
) -> AssociationRegisterResponse:
    try:
        user, association, membership = register_association(db, payload)
    except DuplicateAccountError as exc:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=exc.message,
        ) from exc

    return AssociationRegisterResponse(
        message="تم إنشاء حساب الجمعية بنجاح.",
        user=AssociationUserSummary(
            id=user.id,
            first_name=user.first_name or "",
            last_name=user.last_name or "",
            phone_number=user.phone_number or "",
            email=user.email or "",
            role=membership.role,
            is_active=bool(user.is_active),
            is_verified=bool(user.is_verified),
        ),
        association=AssociationSummary(
            id=association.id,
            name=association.name,
            active=bool(association.active),
            created_at=association.created_at,
        ),
    )
