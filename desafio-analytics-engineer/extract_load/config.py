import os

# API Configuration
API_BASE_URL = "http://localhost:8000"

# Database Configuration
DB_HOST = "localhost"
DB_PORT = "5432"
DB_NAME = "datawarehouse"
DB_USER = "postgres"
DB_PASS = "admin"

DB_CONNECTION_STRING = f"postgresql://{DB_USER}:{DB_PASS}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
