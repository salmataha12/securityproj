from flask import Flask, request, jsonify
import auth_module
import transaction_module
import db_module
import pyotp
import bcrypt
import jwt
from datetime import datetime, timedelta
from crypto_module import encrypt_data  # ✅ ADD THIS

app = Flask(__name__)

# --------------------------
# Health check
# --------------------------
@app.route("/")
def home():
    return "Backend is running successfully"


# --------------------------
# Rate-limiter decorator
# --------------------------
def rate_limited(f):
    def wrapper(*args, **kwargs):
        token = request.headers.get("Authorization", "")
        if token:
            token = token.replace("Bearer ", "")
            try:
                payload = auth_module.decode_token(token)
                username = payload["user"]
                if db_module.is_rate_limited(username):
                    return jsonify({"error": "Too many requests. Please wait."}), 429
            except Exception as e:
                return jsonify({"error": str(e)}), 401
        return f(*args, **kwargs)
    wrapper.__name__ = f.__name__
    return wrapper


# --------------------------
# Request OTP
# --------------------------
@app.route("/request-phone-otp", methods=["POST"])
def request_phone_otp():
    data = request.json
    phone_number = data.get("phone_number")

    if not phone_number:
        return jsonify({"error": "Phone number required"}), 400

    if not phone_number.isdigit() or len(phone_number) != 11:
        return jsonify({"error": "Phone number must be 11 digits"}), 400

    user = auth_module.users_collection.find_one({"phone_number": phone_number})

    if not user:
        otp_secret = pyotp.random_base32()
        auth_module.users_collection.insert_one({
            "phone_number": phone_number,
            "otp_secret": otp_secret,
            "phone_verified": False
        })
        user = auth_module.users_collection.find_one({"phone_number": phone_number})

    totp = pyotp.TOTP(user["otp_secret"])
    otp_code = totp.now()

    print(f"[DEBUG] OTP for {phone_number}: {otp_code}")

    return jsonify({"otp": otp_code})


# --------------------------
# Verify OTP
# --------------------------
@app.route("/verify-phone-otp", methods=["POST"])
def verify_phone_otp():
    data = request.json
    phone_number = data.get("phone_number")
    otp_code = data.get("otp_code")

    if not phone_number or not otp_code:
        return jsonify({"error": "Phone number and OTP required"}), 400

    result = auth_module.verify_phone_otp(phone_number, otp_code)

    if result["status"] == "success":
        return jsonify({"message": result["message"]})
    else:
        return jsonify({"error": result["message"]}), 400


# --------------------------
# Register
# --------------------------
@app.route("/register", methods=["POST"])
def register():
    data = request.json
    username = data.get("username")
    password = data.get("password")
    phone_number = data.get("phone_number")
    role = data.get("role", "user")

    if not isinstance(username, str) or not username.strip():
        return jsonify({"error": "Invalid username"}), 400

    if not isinstance(password, str) or len(password) < 6:
        return jsonify({"error": "Password must be at least 6 characters"}), 400

    if not isinstance(phone_number, str) or not phone_number.strip():
        return jsonify({"error": "Invalid phone number"}), 400

    if not phone_number.isdigit() or len(phone_number) != 11:
        return jsonify({"error": "Phone number must be 11 digits"}), 400

    if role not in ["user", "admin"]:
        return jsonify({"error": "Invalid role"}), 400

    if auth_module.users_collection.find_one({"username": username}):
        return jsonify({"error": "Username already exists"}), 400

    existing_user = auth_module.users_collection.find_one({
        "phone_number": phone_number,
        "username": {"$exists": True}
    })
    if existing_user:
        return jsonify({"error": "Phone number already registered"}), 400

    user_with_phone = auth_module.users_collection.find_one({"phone_number": phone_number})
    if not user_with_phone or not user_with_phone.get("phone_verified", False):
        return jsonify({"error": "Phone number not verified"}), 400

    result = auth_module.register_user(username, password, phone_number, role)

    auth_module.users_collection.delete_one({
        "phone_number": phone_number,
        "username": {"$exists": False}
    })

    token = jwt.encode(
        {
            "user": username,
            "role": role,
            "exp": datetime.utcnow() + timedelta(hours=1)
        },
        auth_module.SECRET_KEY,
        algorithm="HS256"
    )

    return jsonify({
        "message": result,
        "token": token
    })


# --------------------------
# Login
# --------------------------
@app.route("/login", methods=["POST"])
def login():
    data = request.json
    username = data.get("username")
    password = data.get("password")
    phone_number = data.get("phone_number")
    otp_code = data.get("otp_code")

    if not username or not password or not otp_code or not phone_number:
        return jsonify({"error": "All fields required"}), 400

    user = auth_module.users_collection.find_one({
        "username": username,
        "phone_number": phone_number
    })

    if not user:
        return jsonify({"error": "User not found"}), 404

    if not bcrypt.checkpw(password.encode(), user["password"]):
        return jsonify({"error": "Incorrect password"}), 400

    totp = pyotp.TOTP(user["otp_secret"])
    if not totp.verify(otp_code, valid_window=2):
        return jsonify({"error": "Invalid OTP"}), 400

    token = jwt.encode(
        {
            "user": username,
            "role": user.get("role", "user"),
            "exp": datetime.utcnow() + timedelta(hours=1)
        },
        auth_module.SECRET_KEY,
        algorithm="HS256"
    )

    return jsonify({"token": token})


# ==========================
# 🔥 NEW: LINK BANK
# ==========================
@app.route("/link-bank", methods=["POST"])
def link_bank():
    data = request.json

    token = request.headers.get("Authorization", "")
    if not token:
        return jsonify({"error": "Missing token"}), 401

    try:
        token = token.replace("Bearer ", "")
        payload = auth_module.decode_token(token)
        username = payload["user"]
    except Exception as e:
        return jsonify({"error": str(e)}), 401

    bank = data.get("bank")
    card_number = data.get("card_number")
    card_pin = data.get("card_pin")

    if not bank or not card_number or not card_pin:
        return jsonify({"error": "All fields required"}), 400

    encrypted_card = encrypt_data(card_number)
    hashed_pin = bcrypt.hashpw(card_pin.encode(), bcrypt.gensalt())

    auth_module.users_collection.update_one(
        {"username": username},
        {"$set": {
            "bank": bank,
            "card_number": encrypted_card,
            "card_pin": hashed_pin,
            "card_last4": card_number[-4:]  # 🔥 IMPORTANT
        }}
    )

    return jsonify({"message": "Bank linked successfully"})


# ==========================
# 🔥 NEW: GET PROFILE
# ==========================
@app.route("/profile", methods=["GET"])
def get_profile():
    token = request.headers.get("Authorization", "")
    if not token:
        return jsonify({"error": "Missing token"}), 401

    try:
        token = token.replace("Bearer ", "")
        payload = auth_module.decode_token(token)
        username = payload["user"]
    except Exception as e:
        return jsonify({"error": str(e)}), 401

    user = auth_module.users_collection.find_one({"username": username})

    if not user:
        return jsonify({"error": "User not found"}), 404

    return jsonify({
        "username": username,
        "bank": user.get("bank", ""),
        "card": "XXXX XXXX XXXX " + user.get("card_last4", "----")
    })

# ==========================
# 🔥 NEW: SEND MONEY
# ==========================
@app.route("/send", methods=["POST"])
def send_money():
    token = request.headers.get("Authorization", "")

    if not token:
        return jsonify({"error": "Missing token"}), 401

    try:
        token = token.replace("Bearer ", "")
        payload = auth_module.decode_token(token)
        sender = payload["user"]
    except:
        return jsonify({"error": "Invalid token"}), 401

    data = request.json
    recipient = data.get("recipient")
    amount = data.get("amount")
    tx_type = data.get("type")

    if not recipient or not amount or not tx_type:
        return jsonify({"error": "Missing fields"}), 400

    transaction = {
        "sender": sender,
        "recipient": recipient,
        "amount": amount,
        "type": tx_type,
        "date": datetime.utcnow().strftime("%d %b %Y %I:%M %p"),
        "status": "Successful"
    }

    db_module.transactions_collection.insert_one(transaction)

    return jsonify({"message": "Transaction successful"})



# ==========================
# GET USER TRANSACTIONS
# ==========================
@app.route("/transactions", methods=["GET"])
def get_transactions():
    token = request.headers.get("Authorization", "")

    if not token:
        return jsonify({"error": "Missing token"}), 401

    try:
        token = token.replace("Bearer ", "")
        payload = auth_module.decode_token(token)
        username = payload["user"]
    except:
        return jsonify({"error": "Invalid token"}), 401

    transactions = list(
        db_module.transactions_collection.find({"sender": username})
    )

    for t in transactions:
        t["_id"] = str(t["_id"])

    return jsonify(transactions)
# --------------------------
# Run
# --------------------------
if __name__ == "__main__":
    app.run(debug=True)