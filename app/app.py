import os
from flask import Flask, render_template, jsonify

APP_VERSION = os.getenv("APP_VERSION", "1.0")
TEMPLATE_DIR = os.getenv("TEMPLATE_DIR", "templates")

app = Flask(__name__, template_folder=TEMPLATE_DIR)


@app.route("/")
def home():
    return render_template("index.html")


@app.route("/health")
def health():
    return jsonify({
        "status": "healthy",
        "application": "SwitchFlow",
        "version": APP_VERSION
    })


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)