from flask import Flask, jsonify
import os
import psycopg2

app = Flask(__name__)

@app.get("/healthz")
def healthz():
    return "ok", 200

@app.get("/")
def root():
    db_url = os.getenv("DATABASE_URL")
    db_status = "not connected"
    try:
        conn = psycopg2.connect(db_url)
        db_status = "connected"
        conn.close()
    except Exception as e:
        db_status = f"error: {str(e)}"
    return jsonify(message="Hello from Galaxy! Database is " + db_status)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
