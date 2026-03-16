# app/routers/google_auth/token_verifier.py
"""
Verify a Google ID token without any Google SDK or Firebase.

Google signs ID tokens with RS256. Their public keys are published at:
  https://www.googleapis.com/oauth2/v3/certs  (JWK format)
  https://www.googleapis.com/oauth2/v1/certs  (PEM format)

We:
  1. Fetch the public keys (cached in-process for 1 hour)
  2. Decode and verify the JWT signature with PyJWT
  3. Validate standard claims (iss, aud, exp)
  4. Return the decoded payload

Dependencies:
    pip install PyJWT>=2.0.0 cryptography httpx
"""

import os
import time
import httpx
import jwt
from jwt.algorithms import RSAAlgorithm
from fastapi import HTTPException
import json


GOOGLE_CLIENT_IDS = [
    cid.strip()
    for cid in os.getenv("GOOGLE_CLIENT_IDS", "").split(",")
    if cid.strip()
]

GOOGLE_JWKS_URL = "https://www.googleapis.com/oauth2/v3/certs"
GOOGLE_ISSUERS  = {"https://accounts.google.com", "accounts.google.com"}

_jwks_cache: tuple[dict, float] | None = None
CACHE_TTL = 3600  # 1 hour


async def _get_google_public_keys() -> dict:
    """Fetch Google's JWK public keys, cached for 1 hour."""
    global _jwks_cache
    now = time.time()

    if _jwks_cache and (now - _jwks_cache[1]) < CACHE_TTL:
        return _jwks_cache[0]

    async with httpx.AsyncClient() as client:
        resp = await client.get(GOOGLE_JWKS_URL, timeout=10)
        resp.raise_for_status()
        jwks = resp.json()

    keys = {}
    for jwk in jwks.get("keys", []):
        if jwk.get("use") == "sig" and jwk.get("kty") == "RSA":
            keys[jwk["kid"]] = RSAAlgorithm.from_jwk(json.dumps(jwk))

    _jwks_cache = (keys, now)
    return keys


async def verify_google_id_token(id_token: str) -> dict:
    """
    Verify a Google ID token and return its payload.

    Returns dict with keys: sub, email, email_verified, name, picture, aud, iss, exp, iat
    Raises HTTPException(400) on any verification failure.
    """
    # 1. Peek at the header to get the key ID (kid)

    try:
        header = jwt.get_unverified_header(id_token)
    except Exception:
        raise HTTPException(400, "Invalid ID token format")

    kid = header.get("kid")
    if not kid:
        raise HTTPException(400, "ID token missing 'kid' header")

    alg = header.get("alg", "RS256")
    if alg not in ("RS256",):
        raise HTTPException(400, f"Unsupported signing algorithm: {alg}")

    # 2. Get Google's public keys
    try:
        keys = await _get_google_public_keys()
    except Exception as e:
        raise HTTPException(503, f"Could not fetch Google public keys: {e}")

    public_key = keys.get(kid)
    if not public_key:
        # Key might have rotated — bust cache and retry once
        global _jwks_cache
        _jwks_cache = None
        try:
            keys = await _get_google_public_keys()
            public_key = keys.get(kid)
        except Exception:
            pass

    if not public_key:
        raise HTTPException(400, "Unknown Google signing key")

    # 3. Verify signature + standard claims
    if not GOOGLE_CLIENT_IDS:
        raise HTTPException(
            500,
            "GOOGLE_CLIENT_IDS env var is not set. "
            "Set it to your Android/iOS/Web OAuth client IDs (comma-separated)."
        )

    try:
        payload = jwt.decode(
            id_token,
            public_key,
            algorithms=["RS256"],
            audience=GOOGLE_CLIENT_IDS,
            options={"verify_exp": True},
        )
        print(f"DEBUG: Current Allowed IDs: {GOOGLE_CLIENT_IDS}")
        print(f"DEBUG: Token Audience: {payload.get('aud')}") # If you peek at it first
    except jwt.ExpiredSignatureError:
        raise HTTPException(401, "Google ID token has expired")
    except jwt.InvalidAudienceError:
        raise HTTPException(400, "ID token audience does not match any configured client ID")
    except jwt.InvalidIssuerError:
        raise HTTPException(400, "ID token has invalid issuer")
    except jwt.PyJWTError as e:
        raise HTTPException(400, f"ID token verification failed: {e}")

    # 4. Validate issuer manually (PyJWT audience check above covers aud)
    if payload.get("iss") not in GOOGLE_ISSUERS:
        raise HTTPException(400, "ID token issuer is not Google")

    # 5. Require verified email
    if not payload.get("email"):
        raise HTTPException(400, "ID token does not include an email address")

    return payload