from passlib.context import CryptContext
from database import SessionLocal
from models import User

pwd = CryptContext(schemes=["bcrypt"], deprecated="auto")

def hash_password(password: str):
    return pwd.hash(password)

def verify(password, hashed):
    return pwd.verify(password, hashed)

def authenticate(username, password):
    db = SessionLocal()
    user = db.query(User).filter(User.username == username).first()
    if user and verify(password, user.password):
        return user
    return None
