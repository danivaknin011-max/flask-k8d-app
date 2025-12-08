from flask import Flask, jsonify

app = Flask(__name__)

@app.route('/')
def hello():
    return jsonify({"message": "Hello from Flask!", "status": "success"})

if __name__ == '__main__':
    # Run slightly different for local dev if needed, 
    # but container will use gunicorn
    app.run(host='0.0.0.0', port=5005)
