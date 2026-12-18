# TripMix — запуск проекта в VS Code (Windows)

Проект состоит из frontend (HTML/CSS/JavaScript), backend (FastAPI) и базы MariaDB/MySQL. FastAPI раздаёт страницы и обрабатывает API-запросы.

## Структура проекта

```text
TripMix/
├── backend/
│   ├── routers/
│   │   ├── auth.py
│   │   ├── catalog.py
│   │   └── planner.py
│   ├── __init__.py
│   ├── database.py
│   ├── main.py
│   ├── schemas.py
│   └── security.py
├── frontend/
│   ├── images/
│   │   ├── hotels/
│   │   └── illustrations/
│   ├── index.html
│   ├── hotels.html
│   ├── hotel.html
│   ├── tickets.html
│   ├── login.html
│   ├── register.html
│   ├── my-trip.html
│   ├── route.html
│   ├── profile.html
│   ├── script.js
│   └── styles.css
├── database/
│   ├── tripmix_db.sql
│   └── upgrade.sql
├── .env.example
├── .gitignore
├── requirements.txt
├── DEVELOPMENT.md
├── IMAGE_SOURCES.md
├── README.md
```