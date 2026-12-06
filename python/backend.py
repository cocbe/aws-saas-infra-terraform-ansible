
import os
import requests
from flask import Flask, request
from markupsafe import escape

APP_NAME = os.getenv("APP_NAME", "backend")

app = Flask(APP_NAME)

DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "http://10.0.2.5:5000"
)


@app.route("/", methods=["GET", "POST"])
def home():

    result = ""

    if request.method == "POST":

        if "add" in request.form:

            key = request.form["key"]
            value = request.form["value"]

            response = requests.post(
                f"{DATABASE_URL}/add",
                json={"key": key, "value": value}
            )

            result = response.json()

        elif "retrieve" in request.form:

            key = request.form["retrieve_key"]

            response = requests.get(
                f"{DATABASE_URL}/get/{key}"
            )

            result = response.json()

    return f"""
    <html>
    <body>
        <h1>{escape(APP_NAME)}</h1>

        <h2>Add Data</h2>

        <form method="POST">
            <input name="key" placeholder="Enter key">
            <input name="value" placeholder="Enter value">
            <button name="add">Add</button>
        </form>

        <h2>Retrieve Data</h2>

        <form method="POST">
            <input name="retrieve_key" placeholder="Enter key">
            <button name="retrieve">Retrieve</button>
        </form>

        <h3>Result: {escape(str(result))}</h3>
    </body>
    </html>
    """


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
