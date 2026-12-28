# Supabase authentication and database access.
import os

from dotenv import load_dotenv
from supabase import create_client

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
load_dotenv(os.path.join(ROOT, ".env"))

SUPABASE_URL = os.getenv("SUPABASE_URL")
SUPABASE_PUBLISHABLE_KEY = os.getenv("SUPABASE_PUBLISHABLE_KEY")

supabase = None
current_role = None


def get_client():
    """Return the authenticated Supabase client."""
    global supabase

    if supabase is None:
        if not SUPABASE_URL or not SUPABASE_PUBLISHABLE_KEY:
            raise ValueError(
                "SUPABASE_URL or SUPABASE_PUBLISHABLE_KEY is missing from .env."
            )

        supabase = create_client(
            SUPABASE_URL,
            SUPABASE_PUBLISHABLE_KEY
        )

    return supabase


def login(email, password):
    """Authenticate a user and retrieve their assigned role."""
    global current_role

    client = get_client()

    try:
        client.auth.sign_in_with_password({
            "email": email,
            "password": password
        })

        result = client.rpc("get_user_role", {}).execute()
        current_role = result.data

        if current_role not in (
            "Coordinator",
            "Warehouse",
            "Field",
            "Administrator"
        ):
            client.auth.sign_out()
            current_role = None
            raise PermissionError("This account has no valid assigned role.")

        return current_role

    except Exception:
        current_role = None
        raise


def logout():
    """Sign out the current user."""
    global current_role

    if supabase is not None:
        supabase.auth.sign_out()

    current_role = None


def get_role():
    """Return the currently authenticated user's role."""
    if current_role is None:
        raise PermissionError("Please log in first.")

    return current_role


def require_role(allowed_roles):
    """Check whether the logged-in user has permission."""
    role = get_role()

    if role not in allowed_roles:
        raise PermissionError(
            "You do not have permission to perform this operation."
        )


def get_volunteer_id():
    """Get the volunteer ID linked to the authenticated account."""
    role = get_role()

    if role == "Administrator":
        raise PermissionError(
            "Administrator accounts are not volunteer accounts."
        )

    result = get_client().rpc(
        "get_current_volunteer_id", {}
    ).execute()

    if result.data is None:
        raise LookupError("No active volunteer record is linked to this account.")

    return result.data
