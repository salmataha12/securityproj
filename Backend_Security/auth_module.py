import pyotp
import bcrypt
import jwt
from datetime import datetime, timedelta
from db_module import users_collection

# ----------------------------
# JWT secret key
# ----------------------------
SECRET_KEY = "this_is_a_super_secret_key_of_32_chars!"  

# ----------------------------
# Register new user with Role-Based Access Control (RBAC)
# ----------------------------
def register_user(username, password, phone_number, role="user"):
    """
    Register a user:
    - username: string
    - password: string
    - phone_number: string, verified via OTP
    - role: "user" (default) or "admin"
    """

    # Check if username already exists
    if users_collection.find_one({"username": username}):
        return "Username already exists"

    #Ensure phone number is verified
    phone_user = users_collection.find_one({"phone_number": phone_number})
    if not phone_user or not phone_user.get("phone_verified", False):
        return "Phone number not verified"  

    # Hash password with bcrypt
    salt = bcrypt.gensalt()
    hashed = bcrypt.hashpw(password.encode(), salt)

    # Generate OTP secret for MFA
    otp_secret = pyotp.random_base32()

    # Insert user into database
    users_collection.insert_one({
        "username": username,
        "password": hashed,
        "phone_number": phone_number,
        "otp_secret": otp_secret,
        "role": role,  # RBAC role field
        "phone_verified": True
    })

    users_collection.delete_one({"phone_number": phone_number, "username": {"$exists": False}})

    return "User registered successfully"

# ----------------------------
# Verify Phone OTP (for demo)
# ----------------------------
def verify_phone_otp(phone_number, otp_code):
    """
    Verify OTP for phone number.
    This is for the initial phone verification before account creation.
    """
    user = users_collection.find_one({"phone_number": phone_number})
    if not user:
        return {"status": "error", "message": "Phone number not found"}

    # Already verified
    if user.get("phone_verified", False):
        return {"status": "success", "message": "Phone already verified"}

    totp = pyotp.TOTP(user["otp_secret"])
    if totp.verify(otp_code):
        # Mark phone as verified
        users_collection.update_one(
            {"phone_number": phone_number},
            {"$set": {"phone_verified": True}}
        )
        return {"status": "success", "message": "Phone verified, you can now create account"}
    else:
        return {"status": "error", "message": "Invalid OTP"}

# ----------------------------
# Login user (MFA check)
# ----------------------------
def login_user(username, password, otp_code):
    """
    Login user with password + MFA (OTP):
    Returns a dictionary with status and token or error message
    """
    user = users_collection.find_one({"username": username})
    if not user:
        return {"status": "error", "message": "User not found"}

    # Check password
    if not bcrypt.checkpw(password.encode(), user["password"]):
        return {"status": "error", "message": "Incorrect password"}

    # Verify OTP
    totp = pyotp.TOTP(user["otp_secret"])
    if not totp.verify(otp_code):
        return {"status": "error", "message": "Invalid OTP"}

    # Generate JWT token with role info
    token = jwt.encode(
        {
            "user": username,
            "role": user.get("role", "user"), 
            "exp": datetime.utcnow() + timedelta(hours=1)
        },
        SECRET_KEY,
        algorithm="HS256"
    )
    return {"status": "success", "token": token}

# ----------------------------
# Decode JWT token and check role
# ----------------------------
def decode_token(token, required_role=None):
    """
    Decode JWT token.
    - required_role: optional, enforce RBAC (e.g., "admin")
    """
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=["HS256"])
        # Check role if required
        if required_role and payload.get("role") != required_role:
            raise Exception("Insufficient permissions")
        return payload
    except jwt.ExpiredSignatureError:
        raise Exception("Token expired")
    except jwt.InvalidTokenError:
        raise Exception("Invalid token")

# ----------------------------
#Check if user is admin
# ----------------------------
def is_admin(username):
    user = users_collection.find_one({"username": username})
    return user is not None and user.get("role") == "admin"