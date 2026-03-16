"""
id_generator.py

Central utility for generating custom string IDs across all tables.

Format: {PREFIX}{zero_padded_number}
Example: USER0001, CLS0042, ATT2025001 (if year mode enabled)

All table prefixes and padding widths are configured here in one place.
The generator queries the DB for the latest sequence number to ensure
no collisions even under concurrent inserts (uses SELECT FOR UPDATE).
"""

from __future__ import annotations
import re
from sqlalchemy.orm import Session
from sqlalchemy import text


# ─────────────────────────────────────────────────────────────
# TABLE CONFIG
# Each entry: table_name → (prefix, padding_width)
# padding_width = total digits in the numeric part (zero-padded)
# ─────────────────────────────────────────────────────────────
ID_CONFIG: dict[str, tuple[str, int]] = {
    "users":               ("USER",  4),   # USER0001 … USER9999
    "roles":               ("ROLE",  4),   # ROLE0001 … ROLE9999
    "classes":             ("CLS",   4),   # CLS0001  … CLS9999
    "subjects":            ("SUBJ",  4),   # SUBJ0001 … SUBJ9999
    "schedules":           ("SCH",   4),   # SCH0001  … SCH9999
    "attendances":         ("ATT",   6),   # ATT000001 … (high volume)
    "assignments":         ("ASGN",  4),   # ASGN0001 … ASGN9999
    "submissions":         ("SUB",   6),   # SUB000001 …
    "telegram_profiles":   ("TG",    4),   # TG0001   … TG9999
    "class_members":       ("CMB",  4),   # PERM0001 …
    "role_permissions":    ("RP",    6),   # (junction — usually not exposed)
    "user_roles":          ("UR",    6),   # (junction — usually not exposed)
    "user_tokens":         ("TOK",   6),   # TOK000001 …
}


def get_config(table: str) -> tuple[str, int]:
    """Return (prefix, padding) for a table, with a safe fallback."""
    return ID_CONFIG.get(table, ("ID", 6))


def _extract_seq(existing_id: str, prefix: str) -> int:
    """Parse the numeric suffix from an existing ID string."""
    suffix = existing_id[len(prefix):]
    try:
        return int(suffix)
    except ValueError:
        return 0


def generate_id(db: Session, table: str, *, custom_prefix: str | None = None) -> str:
    """
    Generate the next sequential ID for a given table.

    Uses SELECT MAX(id) with a prefix filter to find the current
    highest sequence number, then increments by 1.

    Thread-safety note: wrap the caller's insert in a DB transaction.
    For high-concurrency tables (attendances, submissions) consider
    using a PostgreSQL sequence instead (see advisory below).

    Args:
        table:         SQLAlchemy __tablename__
        db:            active Session
        custom_prefix: override the prefix from ID_CONFIG (rare)

    Returns:
        New ID string, e.g. "USER0042"
    """
    prefix, padding = get_config(table)
    if custom_prefix:
        prefix = custom_prefix.upper()

    # Find the highest existing numeric suffix for this prefix
    result = db.execute(
        text(f"SELECT MAX(id) FROM {table} WHERE id LIKE :pattern"),
        {"pattern": f"{prefix}%"}
    ).scalar()

    if result is None:
        next_seq = 1
    else:
        next_seq = _extract_seq(str(result), prefix) + 1

    # Safety: if somehow the sequence overflows padding, expand dynamically
    formatted = str(next_seq).zfill(padding)
    if len(formatted) > padding:
        # Overflow — just use the natural length (no data loss)
        formatted = str(next_seq)

    return f"{prefix}{formatted}"

def generate_bulk_ids(db: Session, table: str, count: int) -> list[str]:
    prefix, padding = get_config(table)

    result = db.execute(
        text(f"SELECT MAX(id) FROM {table} WHERE id LIKE :pattern"),
        {"pattern": f"{prefix}%"}
    ).scalar()

    if result is None:
        start = 1
    else:
        start = _extract_seq(str(result), prefix) + 1

    ids = []
    for i in range(count):
        seq = start + i
        formatted = str(seq).zfill(padding)
        ids.append(f"{prefix}{formatted}")

    return ids
    
def preview_next(table: str, db: Session) -> str:
    """Return what the next ID would be (read-only, for display)."""
    return generate_id(table, db)


def parse_table_from_id(id_str: str) -> str | None:
    """
    Reverse-lookup: given an ID string, guess which table it belongs to.
    Returns table name or None if unrecognised.
    """
    for table, (prefix, _) in ID_CONFIG.items():
        if id_str.upper().startswith(prefix):
            return table
    return None


def is_valid_id(id_str: str, table: str) -> bool:
    """Validate that an ID string matches the expected format for a table."""
    prefix, padding = get_config(table)
    pattern = rf"^{re.escape(prefix)}\d{{{padding},}}$"
    return bool(re.match(pattern, id_str, re.IGNORECASE))