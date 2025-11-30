import os
import psycopg2
from flask import Flask, request, jsonify
from flask_cors import CORS

app = Flask(__name__)
CORS(app)  # This allows the Frontend to access this API

# 1. Database Connection Configuration
# We get these values from the Environment (Kubernetes will provide them later)
def get_db_connection():
    try:
        conn = psycopg2.connect(
            host=os.environ.get('DB_HOST', 'localhost'),
            database=os.environ.get('DB_NAME', 'notesdb'),
            user=os.environ.get('DB_USER', 'postgres'),
            password=os.environ.get('DB_PASSWORD', 'password')
        )
        return conn
    except Exception as e:
        print(f"Error connecting to database: {e}")
        return None

# Initialize the Database Table (Create if not exists)
def init_db():
    conn = get_db_connection()
    if conn:
        cur = conn.cursor()
        cur.execute("""
            CREATE TABLE IF NOT EXISTS notes (
                id SERIAL PRIMARY KEY,
                content TEXT NOT NULL
            );
        """)
        conn.commit()
        cur.close()
        conn.close()
        print("Database initialized successfully.")
    else:
        print("Could not initialize database - connection failed.")

# Run DB init on startup
init_db()

# --- ROUTES ---

# Route 1: Get all notes 
@app.route('/notes', methods=['GET'])
def get_notes():
    conn = get_db_connection()
    if not conn:
        return jsonify({"error": "Database connection failed"}), 500
    
    cur = conn.cursor()
    cur.execute('SELECT id, content FROM notes ORDER BY id DESC;')
    rows = cur.fetchall()
    cur.close()
    conn.close()
    
    # Convert list of tuples to list of dictionaries
    notes_list = [{'id': row[0], 'content': row[1]} for row in rows]
    return jsonify(notes_list)

# Route 2: Add a note 
@app.route('/add', methods=['POST'])
def add_note():
    data = request.get_json()
    content = data.get('content')
    
    if not content:
        return jsonify({"error": "No content provided"}), 400

    conn = get_db_connection()
    if not conn:
        return jsonify({"error": "Database connection failed"}), 500
        
    cur = conn.cursor()
    cur.execute('INSERT INTO notes (content) VALUES (%s)', (content,))
    conn.commit()
    cur.close()
    conn.close()
    
    return jsonify({"message": "Note added successfully"}), 201

# Route 3: Delete a note 
@app.route('/delete', methods=['DELETE', 'POST'])
def delete_note():
    # We accept both DELETE method or POST with 'id' in body
    # (To be flexible with the requirements)
    
    data = request.get_json() or request.args
    note_id = data.get('id')
    
    if not note_id:
        return jsonify({"error": "No note ID provided"}), 400

    conn = get_db_connection()
    if not conn:
        return jsonify({"error": "Database connection failed"}), 500

    cur = conn.cursor()
    cur.execute('DELETE FROM notes WHERE id = %s', (note_id,))
    conn.commit()
    cur.close()
    conn.close()
    
    return jsonify({"message": "Note deleted successfully"}), 200

if __name__ == '__main__':
    # Run on 0.0.0.0 to be accessible inside the container
    app.run(host='0.0.0.0', port=5000)