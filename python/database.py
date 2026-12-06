
import os
from flask import Flask, request, jsonify

APP_NAME = os.getenv("APP_NAME", "database")

app = Flask(APP_NAME)

database = {}


@app.route("/add", methods=["POST"])
def add_data():

    data = request.json

    key = data["key"]
    value = data["value"]

    database[key] = value

    return jsonify({
        "message": "Data added successfully",
        "key": key
    })


@app.route("/get/<key>", methods=["GET"])
def get_data(key):

    value = database.get(key)

    if value is None:
        return jsonify({
            "error": "Key not found"
        }), 404

    return jsonify({
        "key": key,
        "value": value
    })


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
