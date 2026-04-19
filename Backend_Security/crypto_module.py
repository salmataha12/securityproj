import secrets
from cryptography.fernet import Fernet
import bcrypt
import os

# ----------------------------
# Key management
# ----------------------------
SECRET_KEY = os.getenv("FERNET_SECRET_KEY") or b"z2rL9VxR53pHTqO1VY3cfa0U6y1P8Mfz1e6L9sN3wzU="  # 32-byte base64
cipher = Fernet(SECRET_KEY)

# ----------------------------
# Data Encryption / Decryption
# ----------------------------
def encrypt_data(data: str) -> str:

    return cipher.encrypt(data.encode()).decode()

def decrypt_data(token: str) -> str:
    
    return cipher.decrypt(token.encode()).decode()

# ----------------------------
# Tokenization (for sensitive info like card number + pin)
# ----------------------------
token_map = {}  # In-memory map for demo

def tokenize_data(data: str) -> str:
    
    token = secrets.token_urlsafe(16)  # 16 chars, secure random
    token_map[token] = data
    return token

def detokenize(token: str) -> str:
    return token_map.get(token, "")