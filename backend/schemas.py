"""Проверка входных данных API."""

from datetime import date
from typing import Literal

from pydantic import BaseModel, ConfigDict, EmailStr, Field, field_validator, model_validator


class RegisterData(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)
    full_name: str = Field(min_length=2, max_length=120)
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)


class LoginData(BaseModel):
    email: EmailStr
    password: str = Field(min_length=1, max_length=128)


class ProfileData(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True)
    full_name: str = Field(min_length=2, max_length=120)
    email: EmailStr
    phone: str = Field(default="", max_length=25)
    city: str = Field(default="", max_length=80)
    travel_style: str = Field(default="", max_length=80)
    about: str = Field(default="", max_length=500)


class TripCreateData(BaseModel):
    city: str = Field(min_length=2, max_length=100)
    start_date: date
    end_date: date
    travellers_count: int = Field(default=2, ge=1, le=20)

    @model_validator(mode="after")
    def validate_dates(self):
        if self.end_date <= self.start_date:
            raise ValueError("Дата окончания должна быть позже даты начала.")
        return self


class TripItemData(BaseModel):
    item_type: Literal["hotel", "ticket", "activity"]
    item_id: int = Field(gt=0)
    quantity: int = Field(default=1, ge=1, le=20)
    check_in: date | None = None
    check_out: date | None = None
    visit_date: date | None = None

    @model_validator(mode="after")
    def validate_hotel_dates(self):
        if self.item_type == "hotel" and self.check_in and self.check_out:
            if self.check_out <= self.check_in:
                raise ValueError("Дата выезда должна быть позже даты заезда.")
        return self


class RouteOrderData(BaseModel):
    point_ids: list[int] = Field(default_factory=list, max_length=100)
