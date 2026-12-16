import os

from flask import Flask, jsonify

app = Flask(__name__)


@app.get("/")
def index():
    return jsonify(message="Hello from Hamza", version=os.getenv("APP_VERSION", "dev"))


@app.get("/healthz")
def healthz():
    return jsonify(status="ok"), 200


@app.get("/version")
def version():
    return jsonify(version=os.getenv("APP_VERSION", "dev"))
