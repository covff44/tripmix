"""Каталоги отелей, билетов, развлечений и направлений."""

from fastapi import APIRouter, Query

from backend.database import fetch_all, fetch_one, to_float

router = APIRouter(prefix="/api", tags=["Каталог"])


def _hotel(row):
    return {
        "id": int(row["hotel_id"]),
        "hotel_id": int(row["hotel_id"]),
        "name": row["hotel_name"],
        "hotel_name": row["hotel_name"],
        "city": row["city_name"],
        "address": row["address"],
        "description": row.get("description") or "",
        "rating": to_float(row.get("rating")),
        "price": to_float(row["price_per_night"]),
        "price_per_night": to_float(row["price_per_night"]),
        "currency": row["currency"],
        "latitude": to_float(row.get("latitude")),
        "longitude": to_float(row.get("longitude")),
        "image_url": row.get("image_url"),
    }


def _ticket(row):
    departure = row["departure_at"].strftime("%d.%m.%Y %H:%M") if row.get("departure_at") else ""
    arrival = row["arrival_at"].strftime("%H:%M") if row.get("arrival_at") else ""
    kind = {"train": "Поезд", "plane": "Самолёт", "bus": "Автобус", "other": "Транспорт"}.get(row["ticket_type"], "Билет")
    carrier = row.get("carrier_name") or "Билет"
    return {
        "id": int(row["ticket_id"]),
        "ticket_id": int(row["ticket_id"]),
        "name": f"{carrier}: {row['departure_city']} — {row['arrival_city']}",
        "city": row["arrival_city"],
        "destination_city": row["destination_city"],
        "departure_city": row["departure_city"],
        "arrival_city": row["arrival_city"],
        "carrier_name": carrier,
        "ticket_type": row["ticket_type"],
        "type": "Билет",
        "transport_label": kind,
        "meta": f"{kind} · {departure}" + (f" · прибытие {arrival}" if arrival else ""),
        "departure_at": row["departure_at"].isoformat(sep=" ") if row.get("departure_at") else None,
        "arrival_at": row["arrival_at"].isoformat(sep=" ") if row.get("arrival_at") else None,
        "price": to_float(row["price"]),
        "currency": row["currency"],
        "description": row.get("description") or "",
    }


def _activity(row):
    return {
        "id": int(row["activity_id"]),
        "activity_id": int(row["activity_id"]),
        "name": row["activity_name"],
        "city": row["city_name"],
        "address": row["address"],
        "description": row.get("description") or "",
        "category": row["category"],
        "type": row["category"],
        "price": to_float(row["price"]),
        "currency": row["currency"],
        "duration_minutes": row.get("duration_minutes"),
        "rating": to_float(row.get("rating")),
        "latitude": to_float(row.get("latitude")),
        "longitude": to_float(row.get("longitude")),
        "image_url": row.get("image_url"),
        "opening_hours": row.get("opening_hours"),
    }


@router.get("/health")
def health():
    return {"status": "ok", "service": "TripMix API"}


@router.get("/health/db")
def database_health():
    row = fetch_one("SELECT DATABASE() AS database_name, VERSION() AS version")
    return {"status": "ok", **row}


@router.get("/destinations")
def destinations():
    return fetch_all("SELECT destination_id AS id, city_name AS city, country_name AS country, description FROM destinations ORDER BY destination_id")


@router.get("/hotels")
def hotels(
    search: str | None = Query(default=None, max_length=100),
    city: str | None = Query(default=None, max_length=100),
    min_price: float | None = Query(default=None, ge=0),
    max_price: float | None = Query(default=None, ge=0),
    min_rating: float | None = Query(default=None, ge=0, le=5),
):
    sql = """SELECT h.*, d.city_name
             FROM hotels h JOIN destinations d ON d.destination_id=h.destination_id
             WHERE 1=1"""
    params = []
    if search:
        like = f"%{search.strip()}%"
        sql += " AND (h.hotel_name LIKE %s OR h.address LIKE %s OR d.city_name LIKE %s)"
        params.extend([like, like, like])
    if city:
        sql += " AND d.city_name=%s"
        params.append(city)
    if min_price is not None:
        sql += " AND h.price_per_night >= %s"
        params.append(min_price)
    if max_price is not None:
        sql += " AND h.price_per_night <= %s"
        params.append(max_price)
    if min_rating is not None:
        sql += " AND h.rating >= %s"
        params.append(min_rating)
    sql += " ORDER BY h.rating DESC, h.price_per_night ASC"
    return [_hotel(row) for row in fetch_all(sql, tuple(params))]


@router.get("/hotels/{hotel_id}")
def hotel_detail(hotel_id: int):
    row = fetch_one(
        """SELECT h.*, d.city_name FROM hotels h
           JOIN destinations d ON d.destination_id=h.destination_id
           WHERE h.hotel_id=%s""",
        (hotel_id,),
    )
    if not row:
        from fastapi import HTTPException
        raise HTTPException(status_code=404, detail="Отель не найден.")
    return _hotel(row)


@router.get("/tickets")
def tickets(city: str | None = Query(default=None, max_length=100)):
    sql = """SELECT t.*, d.city_name AS destination_city
             FROM tickets t JOIN destinations d ON d.destination_id=t.destination_id
             WHERE 1=1"""
    params = []
    if city:
        sql += " AND d.city_name=%s"
        params.append(city)
    sql += " ORDER BY t.departure_at"
    return [_ticket(row) for row in fetch_all(sql, tuple(params))]


@router.get("/activities")
def activities(city: str | None = Query(default=None, max_length=100)):
    sql = """SELECT a.*, d.city_name FROM activities a
             JOIN destinations d ON d.destination_id=a.destination_id
             WHERE 1=1"""
    params = []
    if city:
        sql += " AND d.city_name=%s"
        params.append(city)
    sql += " ORDER BY a.activity_id"
    return [_activity(row) for row in fetch_all(sql, tuple(params))]
