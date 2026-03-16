"""
router_id_config.py

Admin endpoints to view and update the ID prefix configuration at runtime.
Only accessible to superusers.
"""

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from typing import Optional
from sqlalchemy.orm import Session

from app.database import get_db
from app.id_generator import ID_CONFIG, generate_id, get_config

router = APIRouter()

class IDConfigEntry(BaseModel):
    table:   str
    prefix:  str
    padding: int
    example: str      # what the next ID would look like


class IDConfigUpdate(BaseModel):
    prefix:  Optional[str] = None
    padding: Optional[int] = None


class NextIDResponse(BaseModel):
    table:   str
    next_id: str


# ── List all table ID configs ─────────────────────────────────
@router.get("/", response_model=list[IDConfigEntry])
def list_id_configs(
    db: Session = Depends(get_db),
):
    """List all table prefix configurations with a preview of the next ID."""
    result = []
    for table, (prefix, padding) in sorted(ID_CONFIG.items()):
        next_id = generate_id(db, table)
        result.append(IDConfigEntry(
            table=table,
            prefix=prefix,
            padding=padding,
            example=next_id,
        ))
    return result


# ── Get config for a single table ────────────────────────────
@router.get("/{table}", response_model=IDConfigEntry)
def get_id_config(
    table: str,
    db: Session = Depends(get_db),
):
    if table not in ID_CONFIG:
        raise HTTPException(status_code=404, detail=f"Table '{table}' not found in ID_CONFIG")
    prefix, padding = get_config(table)
    return IDConfigEntry(
        table=table,
        prefix=prefix,
        padding=padding,
        example=generate_id(db, table),
    )


# ── Update prefix/padding for a table ─────────────────────────
@router.patch("/{table}", response_model=IDConfigEntry)
def update_id_config(
    table: str,
    payload: IDConfigUpdate,
    db: Session = Depends(get_db),
):
    """
    Update the prefix or padding for a table's ID generation.

    WARNING: Changing the prefix after data already exists means new IDs
    will start from 1 again under the new prefix. Existing rows are unaffected.
    Only change this on empty tables or when you understand the implications.
    """
    if table not in ID_CONFIG:
        raise HTTPException(status_code=404, detail=f"Table '{table}' not found in ID_CONFIG")

    prefix, padding = ID_CONFIG[table]

    if payload.prefix is not None:
        new_prefix = payload.prefix.strip().upper()
        if not new_prefix.isalpha():
            raise HTTPException(status_code=400, detail="Prefix must contain only letters")
        # Check no other table uses the same prefix
        for t, (p, _) in ID_CONFIG.items():
            if t != table and p == new_prefix:
                raise HTTPException(
                    status_code=409,
                    detail=f"Prefix '{new_prefix}' is already used by table '{t}'"
                )
        prefix = new_prefix

    if payload.padding is not None:
        if not (2 <= payload.padding <= 10):
            raise HTTPException(status_code=400, detail="Padding must be between 2 and 10")
        padding = payload.padding

    ID_CONFIG[table] = (prefix, padding)

    return IDConfigEntry(
        table=table,
        prefix=prefix,
        padding=padding,
        example=generate_id(db, table),
    )


# ── Preview next ID for any table ────────────────────────────
@router.get("/{table}/next", response_model=NextIDResponse)
def preview_next_id(
    table: str,
    db: Session = Depends(get_db),
):
    """Returns what the next auto-generated ID for this table would be."""
    if table not in ID_CONFIG:
        raise HTTPException(status_code=404, detail=f"Table '{table}' not in ID_CONFIG")
    return NextIDResponse(table=table, next_id=generate_id(db, table))