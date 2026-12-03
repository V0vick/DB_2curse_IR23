from flask import Blueprint, jsonify, request
from my_project.utils.db import get_db_connection

stored_bp = Blueprint("stored_programs", __name__, url_prefix="/api/stored")


# 1. Параметризована вставка міста через процедуру sp_insert_city
@stored_bp.route("/cities", methods=["POST"])
def call_insert_city():
    data = request.get_json() or {}
    name = (data.get("name") or "").strip()
    if not name:
        return jsonify({"error": "City name is required"}), 400

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        cursor.execute("CALL sp_insert_city(%s, @new_id)", (name,))
        cursor.execute("SELECT @new_id")
        row = cursor.fetchone()
        conn.commit()
        new_id = row[0] if row else None
        return jsonify({"id": new_id, "name": name}), 201
    except Exception as e:
        conn.rollback()
        return jsonify({"error": str(e)}), 400
    finally:
        conn.close()


# 2. Зв'язок M:M за іменами через sp_link_animator_program_by_names
@stored_bp.route("/link-program", methods=["POST"])
def call_link_animator_program():
    data = request.get_json() or {}
    animator_name = data.get("animator_name")
    program_title = data.get("program_title")

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        cursor.execute(
            "CALL sp_link_animator_program_by_names(%s, %s)",
            (animator_name, program_title),
        )
        conn.commit()
        return jsonify({"message": "Linked successfully"}), 201
    except Exception as e:
        conn.rollback()
        return jsonify({"error": str(e)}), 400
    finally:
        conn.close()


# 3. Пакетна вставка 10 Noname міст через sp_insert_10_noname_cities
@stored_bp.route("/cities/noname-batch", methods=["POST"])
def call_insert_noname_batch():
    data = request.get_json() or {}
    start_num = int(data.get("start_num", 1))

    conn = get_db_connection()
    try:
        cursor = conn.cursor()
        cursor.execute("CALL sp_insert_10_noname_cities(%s)", (start_num,))
        conn.commit()
        return jsonify({"message": f"Inserted 10 Noname cities starting from {start_num}"}), 201
    except Exception as e:
        conn.rollback()
        return jsonify({"error": str(e)}), 400
    finally:
        conn.close()

@stored_bp.route("/animators/with-avg", methods=["GET"])
def call_animators_with_avg():
    conn = get_db_connection()
    try:
        cursor = conn.cursor(dictionary=True)
        cursor.execute("CALL sp_show_animators_with_avg_rate()", multi=True)
        rows = []
        for result in cursor.stored_results():
            if result.with_rows:
                rows = result.fetchall()
        cursor.close()
        return jsonify(rows), 200
    except Exception as e:
        return jsonify({"error": str(e)}), 400
    finally:
        conn.close()


@stored_bp.route("/cities/split-cursor", methods=["POST"])
def call_split_cursor():
    conn = get_db_connection()
    try:
        cursor = conn.cursor(dictionary=True)
        cursor.execute("CALL sp_split_cities_randomly_cursor()", multi=True)
        row = None
        for result in cursor.stored_results():
            if result.with_rows:
                fetched = result.fetchone()
                if fetched:
                    row = fetched
        cursor.close()
        conn.commit()
        return jsonify(row or {}), 201
    except Exception as e:
        conn.rollback()
        return jsonify({"error": str(e)}), 400
    finally:
        conn.close()