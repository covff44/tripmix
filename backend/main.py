"""Точка входа TripMix: FastAPI API + раздача готового frontend."""

import logging
from pathlib import Path

import pymysql
from fastapi import FastAPI, Request, HTTPException
from fastapi.responses import JSONResponse, RedirectResponse
from fastapi.staticfiles import StaticFiles

from backend.routers import auth, catalog, planner

BASE_DIR = Path(__file__).resolve().parents[1]
FRONTEND_DIR = BASE_DIR / "frontend"

logging.basicConfig(level=logging.INFO)
app = FastAPI(
    title="TripMix API",
    version="1.0.0",
    description="Учебный backend для веб-приложения TripMix.",
)

app.include_router(auth.router)
app.include_router(catalog.router)
app.include_router(planner.router)


@app.exception_handler(pymysql.MySQLError)
async def database_error_handler(request: Request, exc: pymysql.MySQLError):
    logging.exception("Ошибка MariaDB/MySQL")
    return JSONResponse(
        status_code=503,
        content={"detail": "Не удалось подключиться к базе данных. Проверьте XAMPP, .env и импорт SQL."},
    )


@app.middleware("http")
async def protect_personal_pages(request: Request, call_next):
    protected_pages = {"/profile.html", "/my-trip.html", "/route.html"}
    if request.url.path in protected_pages:
        from backend.security import get_current_user
        from starlette.concurrency import run_in_threadpool

        try:
            await run_in_threadpool(get_current_user, request, True)
        except HTTPException:
            return RedirectResponse(url="/login.html", status_code=303)
    return await call_next(request)


if not FRONTEND_DIR.exists():
    raise RuntimeError(f"Не найдена папка frontend: {FRONTEND_DIR}")

# Монтируется последней, чтобы не перекрыть API-маршруты.
app.mount("/", StaticFiles(directory=FRONTEND_DIR, html=True), name="frontend")
