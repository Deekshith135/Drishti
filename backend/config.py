from pydantic_settings import BaseSettings
from functools import lru_cache


class Settings(BaseSettings):
    # Database
    database_url: str = "sqlite:///./vaayu_drishti.db"
    
    # JWT
    secret_key: str = "your-secret-key-change-in-production"
    algorithm: str = "HS256"
    access_token_expire_minutes: int = 30
    
    # Firebase
    firebase_credentials_path: str | None = None
    
    # Server
    # Use 0.0.0.0 to accept connections from other devices on the network
    # If you get WinError 10013, you may need to run as administrator or allow port in firewall
    host: str = "0.0.0.0"
    port: int = 8091
    
    # File Storage
    upload_dir: str = "uploads"
    max_file_size: int = 10485760  # 10MB
    
    class Config:
        env_file = ".env"
        env_file_encoding = "utf-8"


@lru_cache()
def get_settings():
    return Settings()
