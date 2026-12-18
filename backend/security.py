"""Пароли и серверные сессии пользователей."""

import hashlib
import secrets
from datetime import datetime

from argon2 import PasswordHasher
from argon2.exceptions import InvalidHashError, VerificationError, VerifyMismatchError
from fastapi import HTTPException, Request, status

from backend.database import fetch_one

password_hasher = PasswordHasher()
SESSION_COOKIE = "tripmix_session"
SESSION_LIFETIME_SECONDS = 7 * 24 * 60 * 60


def hash_password(password: str) -> str:
    return password_hasher.hash(password)


def verify_password(password: str, password_hash: str) -> bool:
    try:
        return password_hasher.verify(password_hash, password)
    except (VerifyMismatchError, VerificationError, InvalidHashError, TypeError):
        # В дампе есть демонстрационные записи с текстовыми заглушками вместо хеша.
        return False


def create_session_token() -> str:
    return secrets.token_urlsafe(32)


def hash_session_token(token: str) -> str:
    return hashlib.sha256(token.encode("utf-8")).hexdigest()


def get_current_user(request: Request, required: bool = True):
    token = request.cookies.get(SESSION_COOKIE)
    if not token:
        if required:
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Сначала войдите в аккаунт.")
        return None

    user = fetch_one(
        """
        SELECT u.user_id, u.full_name, u.email, u.user_role,
               u.phone, u.city, u.travel_style, u.about
        FROM user_sessions s
        JOIN users u ON u.user_id = s.user_id
        WHERE s.token_hash = %s AND s.expires_at > NOW()
        LIMIT 1
        """,
        (hash_session_token(token),),
    )
    if not user and required:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Сессия истекла. Войдите ещё раз.")
    return user
