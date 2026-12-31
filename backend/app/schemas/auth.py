"""Pydantic schemas for authentication and registration endpoints."""

from __future__ import annotations

import re
from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, EmailStr, Field, field_validator

_ARABIC_DIGITS = str.maketrans("٠١٢٣٤٥٦٧٨٩", "0123456789")
_ALGERIAN_MOBILE_RE = re.compile(r"^[567]\d{8}$")


def normalize_algerian_mobile(raw: str) -> str:
    """Normalize an Algerian mobile number to ``+213XXXXXXXXX``."""
    cleaned = re.sub(r"[\s\-\(\)\.]", "", raw.translate(_ARABIC_DIGITS))
    if not cleaned:
        raise ValueError("يرجى إدخال رقم الهاتف.")

    if cleaned.startswith("+213"):
        local = cleaned[4:]
    elif cleaned.startswith("00213"):
        local = cleaned[5:]
    elif cleaned.startswith("213") and len(cleaned) == 12:
        local = cleaned[3:]
    elif cleaned.startswith("0") and len(cleaned) == 10:
        local = cleaned[1:]
    elif len(cleaned) == 9:
        local = cleaned
    else:
        raise ValueError(
            "يرجى إدخال رقم هاتف جزائري صحيح (مثال: 0550 12 34 56)."
        )

    if local.startswith("0") and len(local) == 10:
        local = local[1:]

    if not _ALGERIAN_MOBILE_RE.match(local):
        raise ValueError(
            "يرجى إدخال رقم هاتف جزائري صحيح (مثال: 0550 12 34 56)."
        )

    return f"+213{local}"


class AssociationRegisterRequest(BaseModel):
    """Matches Flutter's ``AssociationRegistrationRequest.toJson()`` payload."""

    model_config = ConfigDict(str_strip_whitespace=True)

    association_name: str = Field(..., min_length=3, max_length=200)
    contact_first_name: str = Field(..., min_length=2, max_length=100)
    contact_last_name: str = Field(..., min_length=2, max_length=100)
    phone_number: str = Field(..., max_length=30)
    email: EmailStr
    password: str = Field(..., min_length=8, max_length=128)
    role: Literal["association"] = "association"

    @field_validator("phone_number")
    @classmethod
    def _validate_phone(cls, value: str) -> str:
        return normalize_algerian_mobile(value)

    @field_validator("email")
    @classmethod
    def _normalize_email(cls, value: EmailStr) -> str:
        return str(value).strip().lower()


class AssociationUserSummary(BaseModel):
    id: int
    first_name: str
    last_name: str
    phone_number: str
    email: str
    role: str
    is_active: bool
    is_verified: bool


class AssociationSummary(BaseModel):
    id: int
    name: str
    active: bool
    created_at: datetime | None = None


class AssociationRegisterResponse(BaseModel):
    message: str
    role: Literal["association"] = "association"
    user: AssociationUserSummary
    association: AssociationSummary
