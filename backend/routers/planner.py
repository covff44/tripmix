"""Создание поездок, добавление услуг и управление точками маршрута."""

from datetime import date, datetime, timedelta

from fastapi import APIRouter, HTTPException, Request

from backend.database import fetch_one, get_connection, to_float
from backend.schemas import RouteOrderData, TripCreateData, TripItemData
from backend.security import get_current_user

router = APIRouter(prefix="/api/trips", tags=["Поездки"])


def _get_latest_trip_row(cursor, user_id: int):
    cursor.execute(
        """SELECT t.*, d.city_name FROM trips t
           JOIN destinations d ON d.destination_id=t.destination_id
           WHERE t.user_id=%s ORDER BY t.trip_id DESC LIMIT 1""",
        (user_id,),
    )
    return cursor.fetchone()


def _trip_for_user(trip_id: int, user_id: int):
    connection = get_connection()
    try:
        with connection.cursor() as cursor:
            cursor.execute(
                """SELECT t.*, d.city_name FROM trips t
                   JOIN destinations d ON d.destination_id=t.destination_id
                   WHERE t.trip_id=%s AND t.user_id=%s LIMIT 1""",
                (trip_id, user_id),
            )
            return cursor.fetchone()
    finally:
        connection.close()


def _serialize_date(value):
    return value.isoformat() if value else None


def _read_trip(trip_row):
    """Читает поездку и все выбранные услуги."""
    trip_id = int(trip_row["trip_id"])
    connection = get_connection()
    try:
        with connection.cursor() as cursor:
            cursor.execute(
                """SELECT th.trip_hotel_id, th.hotel_id, th.check_in, th.check_out,
                          th.rooms_count, th.nightly_price_at_selection,
                          h.hotel_name, h.address, h.rating, d.city_name,
                          DATEDIFF(th.check_out, th.check_in) AS nights
                   FROM trip_hotels th
                   JOIN hotels h ON h.hotel_id=th.hotel_id
                   JOIN destinations d ON d.destination_id=h.destination_id
                   WHERE th.trip_id=%s ORDER BY th.trip_hotel_id""",
                (trip_id,),
            )
            hotel_rows = cursor.fetchall()
            cursor.execute(
                """SELECT tt.trip_ticket_id, tt.ticket_id, tt.passengers_count,
                          tt.price_at_selection, t.ticket_type, t.departure_city,
                          t.arrival_city, t.carrier_name, t.departure_at, t.arrival_at
                   FROM trip_tickets tt JOIN tickets t ON t.ticket_id=tt.ticket_id
                   WHERE tt.trip_id=%s ORDER BY tt.trip_ticket_id""",
                (trip_id,),
            )
            ticket_rows = cursor.fetchall()
            cursor.execute(
                """SELECT ta.trip_activity_id, ta.activity_id, ta.visit_date,
                          ta.participants_count, ta.price_at_selection,
                          a.activity_name, a.category, a.address, d.city_name
                   FROM trip_activities ta JOIN activities a ON a.activity_id=ta.activity_id
                   JOIN destinations d ON d.destination_id=a.destination_id
                   WHERE ta.trip_id=%s ORDER BY ta.trip_activity_id""",
                (trip_id,),
            )
            activity_rows = cursor.fetchall()
            cursor.execute(
                """SELECT route_point_id, point_name, point_type, address,
                          latitude, longitude, point_order, planned_at
                   FROM route_points WHERE trip_id=%s ORDER BY point_order, route_point_id""",
                (trip_id,),
            )
            route_rows = cursor.fetchall()

        hotels = []
        hotel_total = 0.0
        for row in hotel_rows:
            nights = max(1, int(row.get("nights") or 1))
            rooms = int(row["rooms_count"])
            nightly = to_float(row["nightly_price_at_selection"]) or 0
            total = nightly * nights * rooms
            hotel_total += total
            hotels.append({
                "id": int(row["hotel_id"]),
                "name": row["hotel_name"],
                "city": row["city_name"],
                "address": row["address"],
                "rating": to_float(row.get("rating")),
                "price": nightly,
                "check_in": _serialize_date(row["check_in"]),
                "check_out": _serialize_date(row["check_out"]),
                "rooms": rooms,
                "nights": nights,
                "total_price": total,
            })

        tickets = []
        ticket_total = 0.0
        for row in ticket_rows:
            quantity = int(row["passengers_count"])
            price = to_float(row["price_at_selection"]) or 0
            ticket_total += price * quantity
            kind = "Поезд" if row["ticket_type"] == "train" else "Самолёт" if row["ticket_type"] == "plane" else "Билет"
            tickets.append({
                "id": int(row["ticket_id"]),
                "name": f"{row.get('carrier_name') or 'Билет'}: {row['departure_city']} — {row['arrival_city']}",
                "city": row["arrival_city"],
                "type": kind,
                "price": price,
                "passengers": quantity,
                "total_price": price * quantity,
                "departure_at": row["departure_at"].isoformat(sep=" ") if row.get("departure_at") else None,
                "arrival_at": row["arrival_at"].isoformat(sep=" ") if row.get("arrival_at") else None,
            })

        activities = []
        activity_total = 0.0
        for row in activity_rows:
            quantity = int(row["participants_count"])
            price = to_float(row["price_at_selection"]) or 0
            activity_total += price * quantity
            activities.append({
                "id": int(row["activity_id"]),
                "name": row["activity_name"],
                "city": row["city_name"],
                "address": row["address"],
                "type": row["category"],
                "price": price,
                "participants": quantity,
                "visit_date": _serialize_date(row.get("visit_date")),
                "total_price": price * quantity,
            })

        route_points = [{
            "id": int(row["route_point_id"]),
            "name": row["point_name"],
            "type": row["point_type"],
            "address": row["address"],
            "latitude": to_float(row.get("latitude")),
            "longitude": to_float(row.get("longitude")),
            "order": int(row["point_order"]),
            "planned_at": row["planned_at"].isoformat(sep=" ") if row.get("planned_at") else None,
        } for row in route_rows]

        return {
            "trip_id": trip_id,
            "trip_name": trip_row["trip_name"],
            "city": trip_row["city_name"],
            "start_date": _serialize_date(trip_row["start_date"]),
            "end_date": _serialize_date(trip_row["end_date"]),
            "travellers_count": int(trip_row["travellers_count"]),
            "trip_status": trip_row["trip_status"],
            "hotels": hotels,
            "tickets": tickets,
            "activities": activities,
            "route_points": route_points,
            "totals": {
                "hotel_total": hotel_total,
                "ticket_total": ticket_total,
                "activity_total": activity_total,
                "total": hotel_total + ticket_total + activity_total,
            },
        }
    finally:
        connection.close()


@router.post("")
def create_trip(data: TripCreateData, request: Request):
    user = get_current_user(request)
    connection = get_connection()
    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT destination_id FROM destinations WHERE city_name=%s LIMIT 1", (data.city,))
            destination = cursor.fetchone()
            if not destination:
                raise HTTPException(status_code=404, detail="Такой город не найден в каталоге.")
            cursor.execute(
                """INSERT INTO trips
                   (user_id, destination_id, trip_name, start_date, end_date, travellers_count, trip_status)
                   VALUES (%s, %s, %s, %s, %s, %s, 'draft')""",
                (user["user_id"], destination["destination_id"], f"Поездка в {data.city}",
                 data.start_date, data.end_date, data.travellers_count),
            )
            trip_id = cursor.lastrowid
        connection.commit()
    except HTTPException:
        connection.rollback()
        raise
    finally:
        connection.close()
    return {"message": "Поездка создана.", "trip": _read_trip(_trip_for_user(trip_id, user["user_id"]))}


@router.get("/current")
def current_trip(request: Request):
    user = get_current_user(request)
    connection = get_connection()
    try:
        with connection.cursor() as cursor:
            row = _get_latest_trip_row(cursor, user["user_id"])
    finally:
        connection.close()
    return _read_trip(row) if row else None


@router.post("/current/items")
def add_trip_item(data: TripItemData, request: Request):
    user = get_current_user(request)
    connection = get_connection()
    try:
        with connection.cursor() as cursor:
            trip = _get_latest_trip_row(cursor, user["user_id"])

            # Получаем выбранную услугу и её город из базы.
            if data.item_type == "hotel":
                cursor.execute(
                    """SELECT h.hotel_id, h.hotel_name AS item_name, h.destination_id,
                              h.address, h.latitude, h.longitude, h.price_per_night AS price,
                              d.city_name
                       FROM hotels h JOIN destinations d ON d.destination_id=h.destination_id
                       WHERE h.hotel_id=%s""",
                    (data.item_id,),
                )
            elif data.item_type == "ticket":
                cursor.execute(
                    """SELECT t.ticket_id, CONCAT(COALESCE(t.carrier_name,'Билет'), ': ',
                              t.departure_city, ' — ', t.arrival_city) AS item_name,
                              t.destination_id, t.arrival_city AS address, NULL AS latitude,
                              NULL AS longitude, t.price, d.city_name, t.departure_at
                       FROM tickets t JOIN destinations d ON d.destination_id=t.destination_id
                       WHERE t.ticket_id=%s""",
                    (data.item_id,),
                )
            else:
                cursor.execute(
                    """SELECT a.activity_id, a.activity_name AS item_name, a.destination_id,
                              a.address, a.latitude, a.longitude, a.price, d.city_name
                       FROM activities a JOIN destinations d ON d.destination_id=a.destination_id
                       WHERE a.activity_id=%s""",
                    (data.item_id,),
                )
            item = cursor.fetchone()
            if not item:
                raise HTTPException(status_code=404, detail="Выбранный объект не найден.")

            if not trip:
                if data.item_type == "hotel":
                    start_date = data.check_in or date(2027, 5, 10)
                    end_date = data.check_out or (start_date + timedelta(days=4))
                elif data.item_type == "ticket":
                    start_date = getattr(item.get("departure_at"), "date", lambda: None)() or date(2027, 5, 10)
                    end_date = start_date + timedelta(days=4)
                else:
                    start_date = data.visit_date or date(2027, 5, 10)
                    end_date = start_date + timedelta(days=4)
                cursor.execute("SELECT destination_id FROM destinations WHERE city_name=%s", (item["city_name"],))
                destination = cursor.fetchone()
                cursor.execute(
                    """INSERT INTO trips
                       (user_id, destination_id, trip_name, start_date, end_date, travellers_count, trip_status)
                       VALUES (%s, %s, %s, %s, %s, 2, 'draft')""",
                    (user["user_id"], destination["destination_id"], f"Поездка в {item['city_name']}", start_date, end_date),
                )
                trip_id = cursor.lastrowid
                trip = {"trip_id": trip_id, "city_name": item["city_name"], "start_date": start_date, "end_date": end_date}

            if trip["city_name"] != item["city_name"]:
                raise HTTPException(
                    status_code=409,
                    detail=f"Текущая поездка создана для города «{trip['city_name']}». Создайте новую поездку для города «{item['city_name']}» на главной странице.",
                )

            trip_id = int(trip["trip_id"])
            if data.item_type == "hotel":
                cursor.execute("SELECT trip_hotel_id FROM trip_hotels WHERE trip_id=%s AND hotel_id=%s", (trip_id, data.item_id))
                if cursor.fetchone():
                    raise HTTPException(status_code=409, detail="Этот отель уже добавлен в поездку.")
                check_in = data.check_in or trip.get("start_date") or date(2027, 5, 10)
                check_out = data.check_out or trip.get("end_date") or (check_in + timedelta(days=4))
                if check_out <= check_in:
                    raise HTTPException(status_code=422, detail="Дата выезда должна быть позже даты заезда.")
                cursor.execute(
                    """INSERT INTO trip_hotels
                       (trip_id, hotel_id, check_in, check_out, rooms_count, nightly_price_at_selection)
                       VALUES (%s, %s, %s, %s, %s, %s)""",
                    (trip_id, data.item_id, check_in, check_out, data.quantity, item["price"]),
                )
                cursor.execute("SELECT COALESCE(MAX(point_order),0)+1 AS next_order FROM route_points WHERE trip_id=%s", (trip_id,))
                next_order = cursor.fetchone()["next_order"]
                cursor.execute(
                    """INSERT INTO route_points
                       (trip_id, hotel_id, point_name, point_type, address, latitude, longitude, point_order)
                       VALUES (%s, %s, %s, 'hotel', %s, %s, %s, %s)""",
                    (trip_id, data.item_id, item["item_name"], item["address"], item["latitude"], item["longitude"], next_order),
                )
            elif data.item_type == "ticket":
                cursor.execute("SELECT trip_ticket_id FROM trip_tickets WHERE trip_id=%s AND ticket_id=%s", (trip_id, data.item_id))
                if cursor.fetchone():
                    raise HTTPException(status_code=409, detail="Этот билет уже добавлен в поездку.")
                cursor.execute(
                    """INSERT INTO trip_tickets (trip_id, ticket_id, passengers_count, price_at_selection)
                       VALUES (%s, %s, %s, %s)""",
                    (trip_id, data.item_id, data.quantity, item["price"]),
                )
            else:
                cursor.execute("SELECT trip_activity_id FROM trip_activities WHERE trip_id=%s AND activity_id=%s", (trip_id, data.item_id))
                if cursor.fetchone():
                    raise HTTPException(status_code=409, detail="Это место уже добавлено в поездку.")
                cursor.execute(
                    """INSERT INTO trip_activities
                       (trip_id, activity_id, visit_date, participants_count, price_at_selection)
                       VALUES (%s, %s, %s, %s, %s)""",
                    (trip_id, data.item_id, data.visit_date, data.quantity, item["price"]),
                )
                cursor.execute("SELECT COALESCE(MAX(point_order),0)+1 AS next_order FROM route_points WHERE trip_id=%s", (trip_id,))
                next_order = cursor.fetchone()["next_order"]
                cursor.execute(
                    """INSERT INTO route_points
                       (trip_id, activity_id, point_name, point_type, address, latitude, longitude, point_order)
                       VALUES (%s, %s, %s, 'activity', %s, %s, %s, %s)""",
                    (trip_id, data.item_id, item["item_name"], item["address"], item["latitude"], item["longitude"], next_order),
                )
        connection.commit()
    except HTTPException:
        connection.rollback()
        raise
    finally:
        connection.close()

    return {"message": "Добавлено в поездку.", "trip": _read_trip(_trip_for_user(trip_id, user["user_id"]))}


@router.delete("/current/items/{item_type}/{item_id}")
def remove_trip_item(item_type: str, item_id: int, request: Request):
    user = get_current_user(request)
    if item_type not in {"hotel", "ticket", "activity"}:
        raise HTTPException(status_code=422, detail="Неизвестный тип объекта.")
    connection = get_connection()
    try:
        with connection.cursor() as cursor:
            trip = _get_latest_trip_row(cursor, user["user_id"])
            if not trip:
                raise HTTPException(status_code=404, detail="Поездка не найдена.")
            trip_id = int(trip["trip_id"])
            if item_type == "hotel":
                cursor.execute("DELETE FROM trip_hotels WHERE trip_id=%s AND hotel_id=%s", (trip_id, item_id))
                cursor.execute("DELETE FROM route_points WHERE trip_id=%s AND hotel_id=%s", (trip_id, item_id))
            elif item_type == "ticket":
                cursor.execute("DELETE FROM trip_tickets WHERE trip_id=%s AND ticket_id=%s", (trip_id, item_id))
            else:
                cursor.execute("DELETE FROM trip_activities WHERE trip_id=%s AND activity_id=%s", (trip_id, item_id))
                cursor.execute("DELETE FROM route_points WHERE trip_id=%s AND activity_id=%s", (trip_id, item_id))
        connection.commit()
    except HTTPException:
        connection.rollback()
        raise
    finally:
        connection.close()
    return {"message": "Объект удалён из поездки."}


@router.put("/current/route")
def reorder_route(data: RouteOrderData, request: Request):
    user = get_current_user(request)
    connection = get_connection()
    try:
        with connection.cursor() as cursor:
            trip = _get_latest_trip_row(cursor, user["user_id"])
            if not trip:
                raise HTTPException(status_code=404, detail="Сначала создайте поездку.")
            trip_id = int(trip["trip_id"])
            cursor.execute("SELECT route_point_id FROM route_points WHERE trip_id=%s ORDER BY point_order", (trip_id,))
            actual_ids = [int(row["route_point_id"]) for row in cursor.fetchall()]
            if sorted(actual_ids) != sorted(data.point_ids) or len(actual_ids) != len(data.point_ids):
                raise HTTPException(status_code=400, detail="Список точек маршрута изменился. Обновите страницу.")
            # В таблице есть UNIQUE(trip_id, point_order). Сначала временно
            # сдвигаем все номера, чтобы перестановка мест не нарушила уникальность.
            cursor.execute(
                "UPDATE route_points SET point_order=point_order+10000 WHERE trip_id=%s",
                (trip_id,),
            )
            for order, point_id in enumerate(data.point_ids, start=1):
                cursor.execute(
                    "UPDATE route_points SET point_order=%s WHERE route_point_id=%s AND trip_id=%s",
                    (order, point_id, trip_id),
                )
            cursor.execute("UPDATE trips SET trip_status='saved' WHERE trip_id=%s", (trip_id,))
        connection.commit()
    except HTTPException:
        connection.rollback()
        raise
    finally:
        connection.close()
    return {"message": "Порядок маршрута сохранён."}


@router.delete("/current")
def delete_current_trip(request: Request):
    user = get_current_user(request)
    connection = get_connection()
    try:
        with connection.cursor() as cursor:
            trip = _get_latest_trip_row(cursor, user["user_id"])
            if not trip:
                raise HTTPException(status_code=404, detail="Поездка не найдена.")
            cursor.execute("DELETE FROM trips WHERE trip_id=%s AND user_id=%s", (trip["trip_id"], user["user_id"]))
        connection.commit()
    except HTTPException:
        connection.rollback()
        raise
    finally:
        connection.close()
    return {"message": "Поездка удалена."}
