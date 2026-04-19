from pymongo import MongoClient, errors
from datetime import datetime, timedelta
from collections import defaultdict

# ----------------------------
# Connect to MongoDB securely
# ----------------------------
client = MongoClient(
    "mongodb+srv://salmataha16_db_user:Nw7dBQRtfBq2riSZ@cluster0.esedkty.mongodb.net/?retryWrites=true&w=majority",
    tls=True,  # ensures TLS 
    tlsAllowInvalidCertificates=True  
)
db = client["instapay_db"]

# ----------------------------
# Collections
# ----------------------------
users_collection = db["users"]
transactions_collection = db["transactions"]

# ----------------------------
# Demo rate-limiting tracker (per user)
# ----------------------------
request_log = defaultdict(list)  
RATE_LIMIT = 5  
WINDOW_SECONDS = 30  

def is_rate_limited(username: str) -> bool:
    
    now = datetime.utcnow()
    request_log[username] = [t for t in request_log[username] if (now - t).total_seconds() < WINDOW_SECONDS]
    if len(request_log[username]) >= RATE_LIMIT:
        return True
    request_log[username].append(now)
    return False

# ----------------------------
# Safe query wrappers
# ----------------------------
def safe_insert(collection, data: dict):
    
    if not isinstance(data, dict):
        raise ValueError("Data must be a dictionary")
    try:
        collection.insert_one(data)
    except errors.PyMongoError as e:
        print(f"Insert error: {e}")
        return False
    return True

def safe_find_one(collection, query: dict):
    
    if not isinstance(query, dict):
        raise ValueError("Query must be a dictionary")
    try:
        return collection.find_one(query)
    except errors.PyMongoError as e:
        print(f"Query error: {e}")
        return None

def safe_find(collection, query: dict):
    
    if not isinstance(query, dict):
        raise ValueError("Query must be a dictionary")
    try:
        return list(collection.find(query))
    except errors.PyMongoError as e:
        print(f"Find error: {e}")
        return []