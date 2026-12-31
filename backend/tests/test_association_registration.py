"""End-to-end verification tests for association registration."""

from __future__ import annotations

import unittest
import uuid

from fastapi.testclient import TestClient
from sqlalchemy import delete, select

from app.database import SessionLocal
from app.main import app
from app.models.associations import Association, AssociationContact, AssociationUser
from app.models.users import User
from app.services.security import hash_password, verify_password


class TestAssociationRegistration(unittest.TestCase):
    def test_password_hashing_round_trip(self) -> None:
        hashed = hash_password("TestPass123!")
        self.assertTrue(hashed.startswith("scrypt$"))
        self.assertTrue(verify_password("TestPass123!", hashed))
        self.assertFalse(verify_password("WrongPass123!", hashed))

    def test_register_association_flow_and_duplicates(self) -> None:
        client = TestClient(app)
        suffix = uuid.uuid4().hex[:8]
        email = f"assoc-{suffix}@test.aidconnect.dz"
        other_email = f"assoc2-{suffix}@test.aidconnect.dz"
        phone_raw = "0550 98 76 54"
        phone_norm = "+213550987654"

        # Invalid Algerian phone -> 422
        bad_resp = client.post(
            "/api/v1/auth/register/association",
            json={
                "association_name": "جمعية اختبار",
                "contact_first_name": "أحمد",
                "contact_last_name": "بن علي",
                "phone_number": "12345",
                "email": email,
                "password": "Password123",
            },
        )
        self.assertEqual(bad_resp.status_code, 422, bad_resp.text)

        created_user_id: int | None = None
        created_assoc_id: int | None = None
        try:
            # Valid registration -> 201
            ok_resp = client.post(
                "/api/v1/auth/register/association",
                json={
                    "association_name": "جمعية الإحسان التجريبية",
                    "contact_first_name": "سارة",
                    "contact_last_name": "مرابط",
                    "phone_number": phone_raw,
                    "email": email.upper(),
                    "password": "Password123",
                    "role": "association",
                },
            )
            self.assertEqual(ok_resp.status_code, 201, ok_resp.text)
            body = ok_resp.json()
            self.assertEqual(body["role"], "association")
            self.assertEqual(body["user"]["email"], email)
            self.assertEqual(body["user"]["phone_number"], phone_norm)
            self.assertEqual(body["user"]["role"], "admin")
            self.assertNotIn("password", body["user"])
            self.assertNotIn("password_hash", body["user"])

            created_user_id = body["user"]["id"]
            created_assoc_id = body["association"]["id"]

            # Verify all related PostgreSQL rows exist and password is hashed
            with SessionLocal() as db:
                user = db.get(User, created_user_id)
                self.assertIsNotNone(user)
                assert user is not None and user.password_hash is not None
                self.assertTrue(verify_password("Password123", user.password_hash))

                assoc = db.get(Association, created_assoc_id)
                self.assertIsNotNone(assoc)
                assert assoc is not None
                self.assertEqual(assoc.name, "جمعية الإحسان التجريبية")

                membership = db.execute(
                    select(AssociationUser).where(
                        AssociationUser.id_user == created_user_id
                    )
                ).scalar_one()
                self.assertEqual(membership.id_association, created_assoc_id)
                self.assertEqual(membership.role, "admin")

                contacts = db.execute(
                    select(AssociationContact).where(
                        AssociationContact.id_association == created_assoc_id
                    )
                ).scalars().all()
                self.assertEqual({c.contact_type for c in contacts}, {"phone", "email"})

            # Duplicate email -> 409
            dup_email = client.post(
                "/api/v1/auth/register/association",
                json={
                    "association_name": "جمعية أخرى",
                    "contact_first_name": "خالد",
                    "contact_last_name": "قاسم",
                    "phone_number": "0661112233",
                    "email": email,
                    "password": "Password123",
                },
            )
            self.assertEqual(dup_email.status_code, 409, dup_email.text)

            # Duplicate phone -> 409
            dup_phone = client.post(
                "/api/v1/auth/register/association",
                json={
                    "association_name": "جمعية أخرى",
                    "contact_first_name": "خالد",
                    "contact_last_name": "قاسم",
                    "phone_number": phone_norm,
                    "email": other_email,
                    "password": "Password123",
                },
            )
            self.assertEqual(dup_phone.status_code, 409, dup_phone.text)
        finally:
            with SessionLocal() as db:
                if created_assoc_id is not None:
                    db.execute(
                        delete(Association).where(Association.id == created_assoc_id)
                    )
                if created_user_id is not None:
                    db.execute(delete(User).where(User.id == created_user_id))
                db.commit()


if __name__ == "__main__":
    unittest.main()
