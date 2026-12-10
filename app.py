from flask import Flask, jsonify

app = Flask(__name__)


@app.get("/")
def index():
    return jsonify({"message": "Cloud Final Project API is running"}), 200


@app.get("/health")
def health():
    return jsonify({"status": "ok"}), 200


@app.get("/version")
def version():
    return jsonify({"version": "1.0"}), 200


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
