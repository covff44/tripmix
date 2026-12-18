"""Регистрация, вход, выход и профиль."""

import os
from datetime import datetime, timedelta

import pymysql
from fastapi import APIRouter, HTTPException, Request, Response, status

from backend.database import execute, fetch_one, get_connection
from backend.schemas import LoginData, ProfileData, RegisterData
from backend.security import (
    SESSION_COOKIE,
    SESSION_LIFETIME_SECONDS,
    create_session_token,
    get_current_user,
    hash_password,
    hash_session_token,
    verify_password,
)

router = APIRouter(prefix="/api", tags=["Аккаунт"])


def _set_session_cookie(response: Response, token: str):
    response.set_cookie(
        key=SESSION_COOKIE,
        value=token,
        max_age=SESSION_LIFETIME_SECONDS,
        httponly=True,
        secure=os.getenv("COOKIE_SECURE", "false").lower() == "true",
        samesite="lax",
        path="/",
    )


def _public_user(user):
    return {
        "user_id": int(user["user_id"]),
        "full_name": user["full_name"],
        "email": user["email"],
        "user_role": user["user_role"],
    }


def _start_session(user_id: int, response: Response):
    token = create_session_token()
    expires_at = datetime.now() + timedelta(seconds=SESSION_LIFETIME_SECONDS)
    execute(
        "INSERT INTO user_sessions (user_id, token_hash, expires_at) VALUES (%s, %s, %s)",
        (user_id, hash_session_token(token), expires_at),
    )
    _set_session_cookie(response, token)


@router.post("/auth/register", status_code=status.HTTP_201_CREATED)
def register(data: RegisterData, response: Response):
    connection = get_connection()
    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT user_id FROM users WHERE email = %s LIMIT 1", (str(data.email).lower(),))
            if cursor.fetchone():
                raise HTTPException(status_code=409, detail="Пользователь с такой почтой уже зарегистрирован.")

            cursor.execute(
                "INSERT INTO users (full_name, email, password_hash) VALUES (%s, %s, %s)",
                (data.full_name, str(data.email).lower(), hash_password(data.password)),
            )
            user_id = cursor.lastrowid
            token = create_session_token()
            expires_at = datetime.now() + timedelta(seconds=SESSION_LIFETIME_SECONDS)
            cursor.execute(
                "INSERT INTO user_sessions (user_id, token_hash, expires_at) VALUES (%s, %s, %s)",
                (user_id, hash_session_token(token), expires_at),
            )
        connection.commit()
    except HTTPException:
        connection.rollback()
        raise
    except pymysql.err.IntegrityError:
        connection.rollback()
        raise HTTPException(status_code=409, detail="Пользователь с такой почтой уже существует.")
    finally:
        connection.close()

    user = fetch_one(
        "SELECT user_id, full_name, email, user_role FROM users WHERE user_id = %s",
        (user_id,),
    )
    _set_session_cookie(response, token)
    return {"message": "Аккаунт создан.", "user": _public_user(user)}


@router.post("/auth/login")
def login(data: LoginData, response: Response):
    user = fetch_one(
        "SELECT user_id, full_name, email, password_hash, user_role FROM users WHERE email = %s LIMIT 1",
        (str(data.email).lower(),),
    )
    if not user or not verify_password(data.password, user["password_hash"]):
        raise HTTPException(status_code=401, detail="Неверная почта или пароль.")

    _start_session(int(user["user_id"]), response)
    return {"message": "Вход выполнен.", "user": _public_user(user)}


@router.post("/auth/logout")
def logout(request: Request, response: Response):
    token = request.cookies.get(SESSION_COOKIE)
    if token:
        execute("DELETE FROM user_sessions WHERE token_hash = %s", (hash_session_token(token),))
    response.delete_cookie(SESSION_COOKIE, path="/", httponly=True, samesite="lax")
    return {"message": "Вы вышли из аккаунта."}


@router.get("/auth/me")
def current_account(request: Request):
    user = get_current_user(request, required=False)
    return {"authenticated": bool(user), "user": _public_user(user) if user else None}


@router.get("/profile")
def get_profile(request: Request):
    user = get_current_user(request)
    return {
        "user_id": int(user["user_id"]),
        "full_name": user["full_name"],
        "email": user["email"],
        "user_role": user["user_role"],
        "phone": user.get("phone") or "",
        "city": user.get("city") or "",
        "travel_style": user.get("travel_style") or "",
        "about": user.get("about") or "",
    }


@router.put("/profile")
def update_profile(data: ProfileData, request: Request):
    user = get_current_user(request)
    try:
        execute(
            """UPDATE users
               SET full_name=%s, email=%s, phone=%s, city=%s, travel_style=%s, about=%s
               WHERE user_id=%s""",
            (
                data.full_name,
                str(data.email).lower(),
                data.phone,
                data.city,
                data.travel_style,
                data.about,
                user["user_id"],
            ),
        )
    except pymysql.err.IntegrityError:
        raise HTTPException(status_code=409, detail="Эта электронная почта уже используется.")
    return {"message": "Профиль сохранён."}
