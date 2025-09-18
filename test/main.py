'''
import os
import sys
import threading
import sqlite3
import requests
from datetime import datetime
from playsound import playsound
from flask import Flask, request, jsonify
from flask_cors import CORS
import tkinter as tk
from tkinter import messagebox
from PIL import Image, ImageTk


def resource_path(relative_path):
    try:
        base_path = sys._MEIPASS
    except Exception:
        base_path = os.path.abspath(".")
    return os.path.join(base_path, relative_path)


def get_persistent_db_path():
    if sys.platform == "win32":
        base_dir = os.path.join(os.environ['APPDATA'], "W_TIME_data")
    else:
        base_dir = os.path.join(os.path.expanduser("~"), ".W_TIME_data")
    if not os.path.exists(base_dir):
        os.makedirs(base_dir)
    return os.path.join(base_dir, "pointage.db")


DB_PATH = get_persistent_db_path()
SON_BIENVENUE = resource_path("bienvenue.mp3")
SON_AUREVOIR = resource_path("aurevoir.mp3")

app_api = Flask(__name__)
CORS(app_api)


def init_db():
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS employes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT NOT NULL,
            code_pin TEXT UNIQUE NOT NULL,
            role TEXT DEFAULT 'employe',
            cin TEXT
        )
    """)
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS pointages (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            employe_id INTEGER NOT NULL,
            horodatage DATETIME DEFAULT CURRENT_TIMESTAMP,
            type_pointage TEXT CHECK(type_pointage IN ('entrée', 'sortie')) NOT NULL,
            FOREIGN KEY(employe_id) REFERENCES employes(id)
        )
    """)
    conn.commit()
    conn.close()


def jouer_son(fichier):
    threading.Thread(target=lambda: playsound(fichier), daemon=True).start()


@app_api.before_request
def log_request():
    json_data = None
    if request.is_json:
        json_data = request.get_json(silent=True)
    print(f"[{datetime.now()}] {request.method} {request.path} {json_data}")


@app_api.route("/api/analyse_pointages", methods=["GET"])
def analyse_pointages():
    nom = request.args.get("nom", "").strip().lower()
    cin = request.args.get("cin", "").strip()
    date_str = request.args.get("date", "").strip()
    if not nom or not date_str:
        return jsonify({"message": "Nom et date sont requis"}), 400
    try:
        date = datetime.strptime(date_str, "%Y-%m-%d").date()
    except ValueError:
        return jsonify({"message": "Format de date invalide. Utilisez YYYY-MM-DD."}), 400
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    if cin:
        cursor.execute("SELECT id FROM employes WHERE LOWER(nom) = ? AND cin = ?", (nom, cin))
    else:
        cursor.execute("SELECT id FROM employes WHERE LOWER(nom) = ?", (nom,))
    emp = cursor.fetchone()
    if not emp:
        conn.close()
        return jsonify({"message": "Employé non trouvé"}), 404
    employe_id = emp[0]
    cursor.execute("""
        SELECT type_pointage, horodatage FROM pointages
        WHERE employe_id = ? AND DATE(horodatage) = ?
        ORDER BY horodatage ASC
    """, (employe_id, date.isoformat()))
    rows = cursor.fetchall()
    conn.close()
    presence = bool(rows)
    entrees = [r[1] for r in rows if r[0] == "entrée"]
    sorties = [r[1] for r in rows if r[0] == "sortie"]
    minutes_travail = 0
    if entrees and sorties:
        for e, s in zip(entrees, sorties):
            t1 = datetime.strptime(e, "%Y-%m-%d %H:%M:%S")
            t2 = datetime.strptime(s, "%Y-%m-%d %H:%M:%S")
            minutes_travail += int((t2 - t1).total_seconds() // 60)
    return jsonify({
        "presence": presence,
        "retard_minutes": 0,
        "heures_travail": round(minutes_travail / 60, 2),
        "minutes_travail": minutes_travail,
        "pointages": [{"type": r[0], "horodatage": r[1]} for r in rows]
    })


@app_api.route("/api/login", methods=["POST"])
def login():
    data = request.get_json()
    code_pin = data.get("code_pin")
    if not code_pin:
        return jsonify({"message": "Code PIN requis"}), 400
    if not (code_pin.isdigit() and len(code_pin) == 4):
        return jsonify({"message": "Le code PIN doit contenir exactement 4 chiffres"}), 400
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    cursor.execute("SELECT nom, role, cin FROM employes WHERE code_pin = ?", (code_pin,))
    user = cursor.fetchone()
    conn.close()
    if not user:
        return jsonify({"message": "Code PIN invalide"}), 404
    nom, role, cin = user
    return jsonify({
        "nom": nom,
        "role": role,
        "cin": cin,
        "codePin": code_pin
    }), 200


@app_api.route("/api/employes", methods=["GET", "POST"])
def employes():
    if request.method == "GET":
        conn = sqlite3.connect(DB_PATH)
        cursor = conn.cursor()
        cursor.execute("SELECT id, nom, code_pin, role, cin FROM employes")
        rows = cursor.fetchall()
        conn.close()
        employes_list = [
            {"id": r[0], "nom": r[1], "code_pin": r[2], "role": r[3], "cin": r[4]}
            for r in rows
        ]
        return jsonify(employes_list)
    elif request.method == "POST":
        data = request.get_json()
        nom = data.get("nom")
        code_pin = data.get("code_pin")
        role = data.get("role", "employe")
        cin = data.get("cin")
        if not nom or not code_pin:
            return jsonify({"message": "Nom et code PIN requis"}), 400
        if not (code_pin.isdigit() and len(code_pin) == 4):
            return jsonify({"message": "Le code PIN doit contenir exactement 4 chiffres"}), 400
        conn = sqlite3.connect(DB_PATH)
        cursor = conn.cursor()
        try:
            cursor.execute(
                "INSERT INTO employes (nom, code_pin, role, cin) VALUES (?, ?, ?, ?)",
                (nom, code_pin, role, cin)
            )
            conn.commit()
            new_id = cursor.lastrowid
            return jsonify({
                "message": "Compte créé avec succès",
                "id": new_id,
                "nom": nom,
                "code_pin": code_pin,
                "role": role,
                "cin": cin
            }), 201
        except sqlite3.IntegrityError:
            return jsonify({"message": "Ce code PIN existe déjà"}), 400
        finally:
            conn.close()


@app_api.route("/api/pointage", methods=["POST"])
def pointer():
    data = request.get_json()
    code_pin = data.get("code_pin")
    type_pointage = data.get("type_pointage")
    date_heure = data.get("date_heure")
    if not code_pin or not type_pointage or type_pointage not in ("entrée", "sortie"):
        return jsonify({"message": "Code PIN et type_pointage requis"}), 400
    now = datetime.strptime(date_heure, "%Y-%m-%d %H:%M:%S") if date_heure else datetime.now()
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    cursor.execute("SELECT id, nom FROM employes WHERE code_pin = ?", (code_pin,))
    employe = cursor.fetchone()
    if not employe:
        conn.close()
        return jsonify({"message": "Code PIN invalide"}), 404
    employe_id, nom = employe
    date_today = now.strftime("%Y-%m-%d")
    cursor.execute("""
        SELECT type_pointage FROM pointages
        WHERE employe_id = ? AND DATE(horodatage) = ?
    """, (employe_id, date_today))
    pointages_du_jour = [row[0] for row in cursor.fetchall()]
    if type_pointage in pointages_du_jour:
        conn.close()
        return jsonify({"message": f"Vous avez déjà pointé une {type_pointage} aujourd'hui."}), 409
    cursor.execute(
        "INSERT INTO pointages (employe_id, type_pointage, horodatage) VALUES (?, ?, ?)",
        (employe_id, type_pointage, now.strftime("%Y-%m-%d %H:%M:%S"))
    )
    conn.commit()
    conn.close()
    try:
        if type_pointage == "entrée":
            jouer_son(SON_BIENVENUE)
        elif type_pointage == "sortie":
            jouer_son(SON_AUREVOIR)
    except Exception as e:
        print(f"Erreur lecture son : {e}")
    return jsonify({
        "employe": nom,
        "type": type_pointage,
        "date_heure": now.strftime("%Y-%m-%d %H:%M:%S")
    }), 200


@app_api.route("/api/pointages", methods=["GET"])
def get_pointages():
    code_pin = request.args.get("code_pin")
    if not code_pin:
        return jsonify({"message": "Code PIN requis"}), 400
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    cursor.execute("SELECT id, role, nom, code_pin, cin FROM employes WHERE code_pin = ?", (code_pin,))
    user = cursor.fetchone()
    if not user:
        conn.close()
        return jsonify({"message": "Utilisateur non trouvé"}), 404
    user_id, role, nom_user, code_pin_user, cin_user = user
    if role == "admin":
        cursor.execute("""
            SELECT p.id, e.nom, e.cin, p.type_pointage, p.horodatage, e.code_pin
            FROM pointages p
            JOIN employes e ON p.employe_id = e.id
            ORDER BY p.horodatage DESC
        """)
    else:
        cursor.execute("""
            SELECT p.id, e.nom, e.cin, p.type_pointage, p.horodatage, e.code_pin
            FROM pointages p
            JOIN employes e ON p.employe_id = e.id
            WHERE p.employe_id = ?
            ORDER BY p.horodatage DESC
        """, (user_id,))
    rows = cursor.fetchall()
    conn.close()
    return jsonify([
        {
            "id": pid,
            "nom": nom,
            "cin": cin,
            "type": type_pointage,
            "horodatage": horodatage,
            "codePin": code_pin_emp
        }
        for pid, nom, cin, type_pointage, horodatage, code_pin_emp in rows
    ])

@app_api.route("/api/employes/<code_pin>", methods=["DELETE"])
def delete_employe(code_pin):
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    
    # Vérifiez d'abord si l'employé existe
    cursor.execute("SELECT id FROM employes WHERE code_pin = ?", (code_pin,))
    if cursor.fetchone() is None:
        conn.close()
        return jsonify({"message": "Employé non trouvé"}), 404

    # Supprime d'abord les pointages liés
    cursor.execute("DELETE FROM pointages WHERE employe_id IN (SELECT id FROM employes WHERE code_pin = ?)", (code_pin,))
    # Puis supprime l'employé
    cursor.execute("DELETE FROM employes WHERE code_pin = ?", (code_pin,))
    conn.commit()
    conn.close()

    return jsonify({"message": "Employé supprimé avec succès"}), 200


def lancer_interface():
    root = tk.Tk()
    root.title("W-TIME")
    root.attributes("-fullscreen", True)
    root.configure(bg="white")

    top_frame = tk.Frame(root, bg="white")
    top_frame.pack(pady=8)

    try:
        logo_img = Image.open(resource_path("logo.png")).resize((100, 100))
        logo_tk = ImageTk.PhotoImage(logo_img)
        label_logo = tk.Label(top_frame, image=logo_tk, bg="white")
        label_logo.image = logo_tk
        label_logo.pack(side=tk.LEFT, padx=8)
    except Exception as e:
        print("Erreur chargement logo.png :", e)
        tk.Label(top_frame, text="[Logo manquant]", bg="white", fg="red").pack(side=tk.LEFT, padx=8)

    try:
        rfid_img = Image.open(resource_path("rfid.png")).resize((70, 70))
        rfid_tk = ImageTk.PhotoImage(rfid_img)
        label_rfid = tk.Label(top_frame, image=rfid_tk, bg="white")
        label_rfid.image = rfid_tk
        label_rfid.pack(side=tk.LEFT, padx=8)
    except Exception as e:
        print("Erreur chargement rfid.png :", e)
        tk.Label(top_frame, text="[Image RFID manquante]", bg="white", fg="red").pack(side=tk.LEFT, padx=8)

    label_title = tk.Label(root, text="W-TIME", font=("Segoe UI", 18, "bold"), bg="white", fg="#F6B917")
    label_title.pack(pady=4)

    label_societe = tk.Label(root, text="Email : www.wow-soft.com | Tel : +216-22 22 51 61",
                             font=("Segoe UI", 9), bg="white", fg="#555")
    label_societe.pack(pady=(0, 12))

    label_heure = tk.Label(root, font=("Segoe UI", 30, "bold"), bg="white", fg="#F6B917")
    label_heure.pack(pady=8)

    label_date = tk.Label(root, font=("Segoe UI", 14), bg="white", fg="#555")
    label_date.pack()

    def update_time():
        now = datetime.now()
        label_heure.config(text=now.strftime("%H:%M:%S"))
        label_date.config(text=now.strftime("%A %d %B %Y"))
        root.after(1000, update_time)

    # --- CHAMP DE SAISIE AVEC DÉTECTION RFID ---
    entry_code = tk.Entry(root, font=("Segoe UI", 18), width=8, justify="center", show="*")
    entry_code.pack(pady=8)
    tk.Label(root, text="Veuillez passer votre carte ou entrer le code PIN", font=("Segoe UI", 12), bg="white").pack(pady=4)

    var_code = tk.StringVar()
    entry_code.config(textvariable=var_code)

    def clear_code():
        var_code.set("")

    def valider_code_manuel(type_pointage):
        code = var_code.get().strip()
        if not code:
            messagebox.showwarning("Erreur", "Veuillez entrer un code.")
            return
        if not (code.isdigit() and len(code) == 4):
            messagebox.showwarning("Erreur", "Le code PIN doit contenir exactement 4 chiffres.")
            return
        try:
            now_str = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
            r = requests.post(
                f"http://127.0.0.1:5000/api/pointage",
                json={"code_pin": code, "type_pointage": type_pointage, "date_heure": now_str},
                headers={"Content-Type": "application/json"}
            )
            data = r.json()
            if r.status_code == 200:
                messagebox.showinfo("Succès", f"{data['employe']} a pointé une {data['type']} le {data['date_heure']}")
                clear_code()
            elif r.status_code == 409:
                messagebox.showwarning("Attention", data["message"])
            else:
                messagebox.showerror("Erreur", data.get("message", "Erreur inconnue"))
        except Exception as e:
            messagebox.showerror("Erreur", f"Erreur de connexion : {e}")

    # --- DÉTECTION AUTOMATIQUE RFID ---
    def on_rfid_detected(code_long):
        code_pin = code_long[-4:]  # Prendre les 4 derniers chiffres
        if not code_pin.isdigit() or len(code_pin) != 4:
            return

        # Vérifier si le code existe déjà
        try:
            r = requests.post(
                "http://127.0.0.1:5000/api/login",
                json={"code_pin": code_pin},
                headers={"Content-Type": "application/json"}
            )
            if r.status_code == 200:
                # Employé existe → proposer pointage
                reponse = messagebox.askyesno(
                    "Pointage",
                    f"Pointage pour {r.json()['nom']} ?\nCode détecté : {code_pin}",
                    parent=root
                )
                if reponse:
                    top = tk.Toplevel(root)
                    top.title("Type de pointage")
                    tk.Label(top, text="Choisissez le type :", font=("Segoe UI", 12)).pack(pady=10)
                    tk.Button(top, text="Entrée", bg="#28a745", fg="white", font=("Segoe UI", 12),
                              command=lambda: envoyer_pointage(code_pin, "entrée", top)).pack(pady=5)
                    tk.Button(top, text="Sortie", bg="#007bff", fg="white", font=("Segoe UI", 12),
                              command=lambda: envoyer_pointage(code_pin, "sortie", top)).pack(pady=5)
            else:
                # Nouveau badge → proposer création de compte
                reponse = messagebox.askyesno(
                    "Nouveau badge",
                    f"Badge inconnu détecté.\nUtiliser {code_pin} comme code PIN pour créer un compte ?",
                    parent=root
                )
                if reponse:
                    creer_compte_avec_code(code_pin)
        except Exception as e:
            messagebox.showerror("Erreur", f"Erreur réseau : {e}")
        finally:
            clear_code()

    def on_code_change(*args):
        code = var_code.get().strip()
        # Si code long (typique RFID) → traiter comme scan
        if len(code) > 4 and code.isdigit():
            root.after(300, lambda: on_rfid_detected(code))  # Attendre un peu pour être sûr

    var_code.trace_add("write", on_code_change)

    # --- CLAVIER VIRTUEL ---
    def ajouter_chiffre(c):
        entry_code.insert(tk.END, c)

    clavier_frame = tk.Frame(root, bg="white")
    clavier_frame.pack()

    touches = [
        ("1", "2", "3"),
        ("4", "5", "6"),
        ("7", "8", "9"),
        ("AC", "0", "Entrée", "Sortie")
    ]

    for ligne in touches:
        ligne_frame = tk.Frame(clavier_frame, bg="white")
        ligne_frame.pack()
        for btn in ligne:
            if btn == "AC":
                action, couleur = clear_code, "#dc3545"
            elif btn == "Entrée":
                action, couleur = lambda x='entrée': valider_code_manuel(x), "#28a745"
            elif btn == "Sortie":
                action, couleur = lambda x='sortie': valider_code_manuel(x), "#007bff"
            else:
                action, couleur = lambda x=btn: ajouter_chiffre(x), "#F6B917"
            tk.Button(ligne_frame, text=btn, width=7, height=2, font=("Segoe UI", 12),
                      bg=couleur, fg="white" if btn in ["AC", "Entrée", "Sortie"] else "black",
                      command=action).pack(side=tk.LEFT, padx=3, pady=2)

    # --- FONCTIONS AUXILIAIRES ---
    def envoyer_pointage(code_pin, type_pointage, fen):
        try:
            now_str = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
            r = requests.post(
                f"http://127.0.0.1:5000/api/pointage",
                json={"code_pin": code_pin, "type_pointage": type_pointage, "date_heure": now_str},
                headers={"Content-Type": "application/json"}
            )
            data = r.json()
            if r.status_code == 200:
                messagebox.showinfo("Succès", f"{data['employe']} a pointé une {data['type']} le {data['date_heure']}")
            elif r.status_code == 409:
                messagebox.showwarning("Attention", data["message"])
            else:
                messagebox.showerror("Erreur", data.get("message", "Erreur inconnue"))
        except Exception as e:
            messagebox.showerror("Erreur", f"Erreur : {e}")
        finally:
            fen.destroy()
            clear_code()

    def creer_compte_avec_code(code_pin_auto):
        fen = tk.Toplevel(root)
        fen.title("Créer un compte")
        fen.geometry("350x350")
        fen.configure(bg="white")

        tk.Label(fen, text="Nom", font=("Segoe UI", 12), bg="white").pack(pady=5)
        entry_nom = tk.Entry(fen, font=("Segoe UI", 12))
        entry_nom.pack()

        tk.Label(fen, text=f"Code PIN (auto: {code_pin_auto})", font=("Segoe UI", 12), bg="white").pack(pady=5)
        entry_pin = tk.Entry(fen, font=("Segoe UI", 12))
        entry_pin.insert(0, code_pin_auto)
        entry_pin.config(state="disabled")
        entry_pin.pack()

        tk.Label(fen, text="Rôle (admin/employe)", font=("Segoe UI", 12), bg="white").pack(pady=5)
        entry_role = tk.Entry(fen, font=("Segoe UI", 12))
        entry_role.insert(0, "employe")
        entry_role.pack()

        tk.Label(fen, text="CIN", font=("Segoe UI", 12), bg="white").pack(pady=5)
        entry_cin = tk.Entry(fen, font=("Segoe UI", 12))
        entry_cin.pack()

        def envoyer():
            nom = entry_nom.get().strip()
            role = entry_role.get().strip()
            cin = entry_cin.get().strip()

            if not nom:
                messagebox.showwarning("Erreur", "Le nom est obligatoire.")
                return

            try:
                r = requests.post(
                    "http://127.0.0.1:5000/api/employes",
                    json={"nom": nom, "code_pin": code_pin_auto, "role": role, "cin": cin},
                    headers={"Content-Type": "application/json"}
                )
                data = r.json()
                if r.status_code == 201:
                    messagebox.showinfo("Succès", f"Compte créé avec le code PIN : {code_pin_auto}")
                    fen.destroy()
                else:
                    messagebox.showerror("Erreur", data.get("message", "Erreur inconnue"))
            except Exception as e:
                messagebox.showerror("Erreur", f"Erreur réseau : {e}")

        tk.Button(fen, text="Créer", command=envoyer, font=("Segoe UI", 12),
                  bg="#28a745", fg="white").pack(pady=15)

    def creer_compte():
        fen = tk.Toplevel(root)
        fen.title("Créer un compte")
        fen.geometry("350x350")
        fen.configure(bg="white")

        tk.Label(fen, text="Nom", font=("Segoe UI", 12), bg="white").pack(pady=5)
        entry_nom = tk.Entry(fen, font=("Segoe UI", 12))
        entry_nom.pack()

        tk.Label(fen, text="Code PIN", font=("Segoe UI", 12), bg="white").pack(pady=5)
        entry_pin = tk.Entry(fen, font=("Segoe UI", 12))
        entry_pin.pack()

        tk.Label(fen, text="Rôle (admin/employe)", font=("Segoe UI", 12), bg="white").pack(pady=5)
        entry_role = tk.Entry(fen, font=("Segoe UI", 12))
        entry_role.pack()

        tk.Label(fen, text="CIN", font=("Segoe UI", 12), bg="white").pack(pady=5)
        entry_cin = tk.Entry(fen, font=("Segoe UI", 12))
        entry_cin.pack()

        tk.Label(fen, text="Code RFID (optionnel)", font=("Segoe UI", 12), bg="white").pack(pady=5)
        entry_rfid = tk.Entry(fen, font=("Segoe UI", 12))
        entry_rfid.pack()

        def envoyer():
            nom = entry_nom.get().strip()
            pin = entry_pin.get().strip()
            role = entry_role.get().strip() or "employe"
            cin = entry_cin.get().strip()
            rfid_code = entry_rfid.get().strip()
            code_a_valider = rfid_code if rfid_code else pin

            if not code_a_valider.isdigit() or len(code_a_valider) != 4:
                messagebox.showwarning("Erreur", "Le code PIN doit contenir exactement 4 chiffres")
                return
            if not nom or not pin:
                messagebox.showwarning("Erreur", "Nom et Code PIN sont obligatoires")
                return

            code_a_inserer = rfid_code if rfid_code else pin

            try:
                r = requests.post(
                    "http://127.0.0.1:5000/api/employes",
                    json={"nom": nom, "code_pin": code_a_inserer, "role": role, "cin": cin},
                    headers={"Content-Type": "application/json"}
                )
                data = r.json()
                if r.status_code == 201:
                    messagebox.showinfo("Succès", data["message"])
                    fen.destroy()
                else:
                    messagebox.showerror("Erreur", data.get("message", "Erreur inconnue"))
            except Exception as e:
                messagebox.showerror("Erreur", f"Erreur : {e}")

        tk.Button(fen, text="Créer", command=envoyer, font=("Segoe UI", 12),
                  bg="#28a745", fg="white").pack(pady=15)

    footer = tk.Frame(root, bg="white")
    footer.pack(pady=12)

    tk.Button(footer, text="Créer un compte", font=("Segoe UI", 12),
              bg="#F6B917", fg="white", padx=10, pady=4, command=creer_compte).pack(side=tk.LEFT, padx=10)

    tk.Button(footer, text="Quitter", font=("Segoe UI", 12),
              bg="#6c757d", fg="white", padx=10, pady=4, command=root.destroy).pack(side=tk.LEFT, padx=10)

    update_time()
    root.mainloop()


if __name__ == "__main__":
    init_db()
    flask_thread = threading.Thread(
        target=lambda: app_api.run(host="0.0.0.0", port=5000, debug=False, use_reloader=False)
    )
    flask_thread.start()
    lancer_interface()
    flask_thread.join()
    
'''

import os
import sys
import threading
import sqlite3
import requests
from datetime import datetime
from playsound import playsound
from flask import Flask, request, jsonify
from flask_cors import CORS
import tkinter as tk
from tkinter import messagebox
from PIL import Image, ImageTk

# --- Gestion des ressources (pour .exe) ---
def resource_path(relative_path):
    try:
        base_path = sys._MEIPASS
    except Exception:
        base_path = os.path.abspath(".")
    return os.path.join(base_path, relative_path)

# --- Chemin de la base de données persistante ---
def get_persistent_db_path():
    if sys.platform == "win32":
        base_dir = os.path.join(os.environ['APPDATA'], "W_TIME_data")
    else:
        base_dir = os.path.join(os.path.expanduser("~"), ".W_TIME_data")
    if not os.path.exists(base_dir):
        os.makedirs(base_dir)
    return os.path.join(base_dir, "w_time.db")

# --- Constantes ---
DB_PATH = get_persistent_db_path()
SON_BIENVENUE = resource_path("bienvenue.mp3")
SON_AUREVOIR = resource_path("aurevoir.mp3")

# --- Initialisation du serveur Flask ---
app_api = Flask(__name__)
CORS(app_api)  # Autorise les requêtes depuis le mobile

# --- Initialisation de la base de données ---
def init_db():
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS employes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT NOT NULL,
            code_pin TEXT NOT NULL,
            code_rfid TEXT,
            role TEXT DEFAULT 'employe',
            cin TEXT,
            UNIQUE(code_pin),
            UNIQUE(code_rfid)
        )
    """)
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS pointages (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            employe_id INTEGER NOT NULL,
            horodatage DATETIME DEFAULT CURRENT_TIMESTAMP,
            type_pointage TEXT CHECK(type_pointage IN ('entrée', 'sortie')) NOT NULL,
            FOREIGN KEY(employe_id) REFERENCES employes(id)
        )
    """)
    conn.commit()
    conn.close()

# --- Lecture des sons ---
def jouer_son(fichier):
    threading.Thread(target=lambda: playsound(fichier), daemon=True).start()

# --- Journalisation des requêtes ---
@app_api.before_request
def log_request():
    json_data = None
    if request.is_json:
        json_data = request.get_json(silent=True)
    print(f"[{datetime.now()}] {request.method} {request.path} {json_data}")

# --- ROUTE : LOGIN (mobile & interface) ---
@app_api.route("/api/login", methods=["POST"])
def login():
    data = request.get_json()
    # Accepte les deux formats : {"code_pin": "..."} ou {"code": "..."}
    code = data.get("code_pin") or data.get("code")
    if not code:
        return jsonify({"message": "Code requis"}), 400
    if not code.isdigit():
        return jsonify({"message": "Le code doit être numérique"}), 400

    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    # Cherche par code_pin OU code_rfid
    cursor.execute("SELECT nom, role, cin, code_pin FROM employes WHERE code_pin = ? OR code_rfid = ?", (code, code))
    user = cursor.fetchone()
    conn.close()

    if not user:
        return jsonify({"message": "Code invalide"}), 404

    nom, role, cin, code_pin = user
    return jsonify({
        "nom": nom,
        "role": role,
        "cin": cin,
        "codePin": code_pin
    }), 200

# --- ROUTE : ANALYSE DES POINTAGES ---
@app_api.route("/api/analyse_pointages", methods=["GET"])
def analyse_pointages():
    nom = request.args.get("nom", "").strip().lower()
    cin = request.args.get("cin", "").strip()
    date_str = request.args.get("date", "").strip()
    if not nom or not date_str:
        return jsonify({"message": "Nom et date sont requis"}), 400
    try:
        date = datetime.strptime(date_str, "%Y-%m-%d").date()
    except ValueError:
        return jsonify({"message": "Format de date invalide. Utilisez YYYY-MM-DD."}), 400

    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    if cin:
        cursor.execute("SELECT id FROM employes WHERE LOWER(nom) = ? AND cin = ?", (nom, cin))
    else:
        cursor.execute("SELECT id FROM employes WHERE LOWER(nom) = ?", (nom,))
    emp = cursor.fetchone()
    if not emp:
        conn.close()
        return jsonify({"message": "Employé non trouvé"}), 404

    employe_id = emp[0]
    cursor.execute("""
        SELECT type_pointage, horodatage FROM pointages
        WHERE employe_id = ? AND DATE(horodatage) = ?
        ORDER BY horodatage ASC
    """, (employe_id, date.isoformat()))
    rows = cursor.fetchall()
    conn.close()

    presence = bool(rows)
    entrees = [r[1] for r in rows if r[0] == "entrée"]
    sorties = [r[1] for r in rows if r[0] == "sortie"]

    minutes_travail = 0
    if entrees and sorties:
        for e, s in zip(entrees, sorties):
            t1 = datetime.strptime(e, "%Y-%m-%d %H:%M:%S")
            t2 = datetime.strptime(s, "%Y-%m-%d %H:%M:%S")
            minutes_travail += int((t2 - t1).total_seconds() // 60)

    return jsonify({
        "presence": presence,
        "retard_minutes": 0,
        "heures_travail": round(minutes_travail / 60, 2),
        "minutes_travail": minutes_travail,
        "pointages": [{"type": r[0], "horodatage": r[1]} for r in rows]
    })

# --- ROUTE : POINTAGE ---
@app_api.route("/api/pointage", methods=["POST"])
def pointer():
    data = request.get_json()
    code = data.get("code") or data.get("code_pin")
    type_pointage = data.get("type_pointage")
    date_heure = data.get("date_heure")

    if not code or not code.isdigit():
        return jsonify({"message": "Code requis (chiffres uniquement)"}), 400
    if type_pointage not in ("entrée", "sortie"):
        return jsonify({"message": "Type de pointage invalide"}), 400

    now = datetime.strptime(date_heure, "%Y-%m-%d %H:%M:%S") if date_heure else datetime.now()
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    cursor.execute("SELECT id, nom FROM employes WHERE code_pin = ? OR code_rfid = ?", (code, code))
    employe = cursor.fetchone()

    if not employe:
        conn.close()
        return jsonify({"message": "Code non enregistré."}), 404

    employe_id, nom = employe
    date_today = now.strftime("%Y-%m-%d")
    cursor.execute("""
        SELECT type_pointage FROM pointages
        WHERE employe_id = ? AND DATE(horodatage) = ?
    """, (employe_id, date_today))
    pointages_du_jour = [row[0] for row in cursor.fetchall()]

    if type_pointage in pointages_du_jour:
        conn.close()
        return jsonify({"message": f"Vous avez déjà pointé une {type_pointage} aujourd'hui."}), 409

    cursor.execute(
        "INSERT INTO pointages (employe_id, type_pointage, horodatage) VALUES (?, ?, ?)",
        (employe_id, type_pointage, now.strftime("%Y-%m-%d %H:%M:%S"))
    )
    conn.commit()
    conn.close()

    try:
        if type_pointage == "entrée":
            jouer_son(SON_BIENVENUE)
        elif type_pointage == "sortie":
            jouer_son(SON_AUREVOIR)
    except Exception as e:
        print(f"Erreur lecture son : {e}")

    return jsonify({
        "employe": nom,
        "type": type_pointage,
        "date_heure": now.strftime("%Y-%m-%d %H:%M:%S"),
        "codePin": code
    }), 200

# --- ROUTE : LISTE DES POINTAGES ---
@app_api.route("/api/pointages", methods=["GET"])
def get_pointages():
    code = request.args.get("code") or request.args.get("code_pin")
    if not code:
        return jsonify({"message": "Code requis"}), 400

    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    cursor.execute("""
        SELECT id, role, nom, code_pin, code_rfid, cin 
        FROM employes WHERE code_pin = ? OR code_rfid = ?
    """, (code, code))
    user = cursor.fetchone()

    if not user:
        conn.close()
        return jsonify({"message": "Utilisateur non trouvé"}), 404

    user_id, role, nom_user, code_pin_user, code_rfid_user, cin_user = user

    if role == "admin":
        cursor.execute("""
            SELECT p.id, e.nom, e.cin, p.type_pointage, p.horodatage, e.code_pin
            FROM pointages p
            JOIN employes e ON p.employe_id = e.id
            ORDER BY p.horodatage DESC
        """)
    else:
        cursor.execute("""
            SELECT p.id, e.nom, e.cin, p.type_pointage, p.horodatage, e.code_pin
            FROM pointages p
            JOIN employes e ON p.employe_id = e.id
            WHERE p.employe_id = ?
            ORDER BY p.horodatage DESC
        """, (user_id,))

    rows = cursor.fetchall()
    conn.close()

    return jsonify([
        {
            "id": pid,
            "nom": nom,
            "cin": cin,
            "type": type_pointage,
            "horodatage": horodatage,
            "codePin": code_pin_emp
        }
        for pid, nom, cin, type_pointage, horodatage, code_pin_emp in rows
    ])

# --- ROUTE : GESTION DES EMPLOYÉS ---
@app_api.route("/api/employes", methods=["GET", "POST"])
def employes():
    if request.method == "GET":
        conn = sqlite3.connect(DB_PATH)
        cursor = conn.cursor()
        cursor.execute("SELECT id, nom, code_pin, code_rfid, role, cin FROM employes")
        rows = cursor.fetchall()
        conn.close()
        employes_list = [
            {"id": r[0], "nom": r[1], "code_pin": r[2], "code_rfid": r[3], "role": r[4], "cin": r[5]}
            for r in rows
        ]
        return jsonify(employes_list)
    elif request.method == "POST":
        data = request.get_json()
        nom = data.get("nom")
        code_pin = data.get("code_pin", "").strip()
        code_rfid = data.get("code_rfid", "").strip()
        role = data.get("role", "employe")
        cin = data.get("cin")
        if not nom or not code_pin:
            return jsonify({"message": "Nom et code PIN requis"}), 400
        if not code_pin.isdigit():
            return jsonify({"message": "Le code PIN doit être numérique"}), 400
        if code_rfid and not code_rfid.isdigit():
            return jsonify({"message": "Le code RFID doit être numérique"}), 400
        conn = sqlite3.connect(DB_PATH)
        cursor = conn.cursor()
        try:
            cursor.execute(
                "INSERT INTO employes (nom, code_pin, code_rfid, role, cin) VALUES (?, ?, ?, ?, ?)",
                (nom, code_pin, code_rfid or None, role, cin)
            )
            conn.commit()
            new_id = cursor.lastrowid
            return jsonify({
                "message": "Compte créé avec succès",
                "id": new_id,
                "nom": nom,
                "code_pin": code_pin,
                "code_rfid": code_rfid,
                "role": role,
                "cin": cin
            }), 201
        except sqlite3.IntegrityError as e:
            if "code_pin" in str(e):
                return jsonify({"message": "Ce code PIN est déjà utilisé."}), 400
            if "code_rfid" in str(e):
                return jsonify({"message": "Ce code RFID est déjà utilisé."}), 400
            return jsonify({"message": "Erreur base de données"}), 500
        finally:
            conn.close()

@app_api.route("/api/employes/<code>", methods=["DELETE"])
def delete_employe(code):
    if not code.isdigit():
        return jsonify({"message": "Code invalide"}), 400
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    cursor.execute("SELECT id FROM employes WHERE code_pin = ? OR code_rfid = ?", (code, code))
    if cursor.fetchone() is None:
        conn.close()
        return jsonify({"message": "Employé non trouvé"}), 404
    cursor.execute("DELETE FROM pointages WHERE employe_id IN (SELECT id FROM employes WHERE code_pin = ? OR code_rfid = ?)", (code, code))
    cursor.execute("DELETE FROM employes WHERE code_pin = ? OR code_rfid = ?", (code, code))
    conn.commit()
    conn.close()
    return jsonify({"message": "Employé supprimé avec succès"}), 200

# --- INTERFACE TKINTER ---
def lancer_interface():
    root = tk.Tk()
    root.title("W-TIME")
    root.attributes("-fullscreen", True)
    root.configure(bg="white")

    # --- En-tête ---
    top_frame = tk.Frame(root, bg="white")
    top_frame.pack(pady=8)
    try:
        logo_img = Image.open(resource_path("logo.png")).resize((100, 100))
        logo_tk = ImageTk.PhotoImage(logo_img)
        label_logo = tk.Label(top_frame, image=logo_tk, bg="white")
        label_logo.image = logo_tk
        label_logo.pack(side=tk.LEFT, padx=8)
    except Exception as e:
        print("Erreur chargement logo.png :", e)
        tk.Label(top_frame, text="[Logo manquant]", bg="white", fg="red").pack(side=tk.LEFT, padx=8)
    try:
        rfid_img = Image.open(resource_path("rfid.png")).resize((70, 70))
        rfid_tk = ImageTk.PhotoImage(rfid_img)
        label_rfid = tk.Label(top_frame, image=rfid_tk, bg="white")
        label_rfid.image = rfid_tk
        label_rfid.pack(side=tk.LEFT, padx=8)
    except Exception as e:
        print("Erreur chargement rfid.png :", e)
        tk.Label(top_frame, text="[Image RFID manquante]", bg="white", fg="red").pack(side=tk.LEFT, padx=8)

    label_title = tk.Label(root, text="W-TIME", font=("Segoe UI", 18, "bold"), bg="white", fg="#F6B917")
    label_title.pack(pady=4)
    label_societe = tk.Label(root, text="Email : www.wow-soft.com | Tel : +216-22 22 51 61",
                             font=("Segoe UI", 9), bg="white", fg="#555")
    label_societe.pack(pady=(0, 12))

    # --- Affichage de l'heure ---
    label_heure = tk.Label(root, font=("Segoe UI", 30, "bold"), bg="white", fg="#F6B917")
    label_heure.pack(pady=8)
    label_date = tk.Label(root, font=("Segoe UI", 14), bg="white", fg="#555")
    label_date.pack()

    def update_time():
        now = datetime.now()
        label_heure.config(text=now.strftime("%H:%M:%S"))
        label_date.config(text=now.strftime("%A %d %B %Y"))
        root.after(1000, update_time)

    update_time()

    # --- Saisie du code ---
    entry_code = tk.Entry(root, font=("Segoe UI", 18), width=12, justify="center", show="*")
    entry_code.pack(pady=8)
    tk.Label(root, text="Veuillez passer votre carte ou entrer un code", font=("Segoe UI", 12), bg="white").pack(pady=4)
    var_code = tk.StringVar()
    entry_code.config(textvariable=var_code)

    def clear_code():
        var_code.set("")

    # --- Pointage manuel ---
    def valider_code_manuel(type_pointage):
        code = var_code.get().strip()
        if not code or not code.isdigit():
            messagebox.showwarning("Erreur", "Veuillez entrer un code numérique.")
            return
        try:
            now_str = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
            r = requests.post(
                "http://127.0.0.1:5000/api/pointage",
                json={"code": code, "type_pointage": type_pointage, "date_heure": now_str},
                headers={"Content-Type": "application/json"}
            )
            data = r.json()
            if r.status_code == 200:
                messagebox.showinfo("Succès", f"{data['employe']} a pointé une {data['type']} le {data['date_heure']}")
                clear_code()
            elif r.status_code == 404:
                messagebox.showwarning("Inconnu", "Ce code n'est pas enregistré.")
            elif r.status_code == 409:
                messagebox.showwarning("Attention", data["message"])
            else:
                messagebox.showerror("Erreur", data.get("message", "Erreur"))
        except Exception as e:
            messagebox.showerror("Erreur", f"Erreur de connexion : {e}")

    # --- Détection RFID ---
    def on_rfid_detected(code_long):
        if not code_long.isdigit():
            return
        code = code_long.strip()
        try:
            r = requests.post(
                "http://127.0.0.1:5000/api/login",
                json={"code": code},
                headers={"Content-Type": "application/json"}
            )
            if r.status_code == 200:
                nom = r.json()["nom"]
                reponse = messagebox.askyesno(
                    "Pointage",
                    f"Pointage pour {nom} ?\nCode détecté : {code}",
                    parent=root
                )
                if reponse:
                    top = tk.Toplevel(root)
                    top.title("Type de pointage")
                    tk.Label(top, text="Choisissez le type :", font=("Segoe UI", 12)).pack(pady=10)
                    tk.Button(top, text="Entrée", bg="#28a745", fg="white", font=("Segoe UI", 12),
                              command=lambda: envoyer_pointage(code, "entrée", top)).pack(pady=5)
                    tk.Button(top, text="Sortie", bg="#007bff", fg="white", font=("Segoe UI", 12),
                              command=lambda: envoyer_pointage(code, "sortie", top)).pack(pady=5)
            else:
                messagebox.showwarning("Inconnu", "Ce badge n'est pas enregistré.")
        except Exception as e:
            messagebox.showerror("Erreur", f"Erreur réseau : {e}")
        finally:
            clear_code()

    # --- Détection clavier / RFID ---
    def on_code_change(*args):
        code = var_code.get().strip()
        # RFID : > 8 chiffres → détection automatique
        if len(code) > 8 and code.isdigit():
            root.after(300, lambda: on_rfid_detected(code))
        # Code PIN : ≤ 8 chiffres → rien faire ici

    var_code.trace_add("write", on_code_change)

    # --- Clavier virtuel ---
    def ajouter_chiffre(c):
        entry_code.insert(tk.END, c)

    clavier_frame = tk.Frame(root, bg="white")
    clavier_frame.pack()
    touches = [
        ("1", "2", "3"),
        ("4", "5", "6"),
        ("7", "8", "9"),
        ("AC", "0", "Entrée", "Sortie")
    ]
    for ligne in touches:
        ligne_frame = tk.Frame(clavier_frame, bg="white")
        ligne_frame.pack()
        for btn in ligne:
            if btn == "AC":
                action, couleur = clear_code, "#dc3545"
            elif btn == "Entrée":
                action, couleur = lambda x='entrée': valider_code_manuel(x), "#28a745"
            elif btn == "Sortie":
                action, couleur = lambda x='sortie': valider_code_manuel(x), "#007bff"
            else:
                action, couleur = lambda x=btn: ajouter_chiffre(x), "#F6B917"
            tk.Button(ligne_frame, text=btn, width=7, height=2, font=("Segoe UI", 12),
                      bg=couleur, fg="white" if btn in ["AC", "Entrée", "Sortie"] else "black",
                      command=action).pack(side=tk.LEFT, padx=3, pady=2)

    # --- Fonctions auxiliaires ---
    def envoyer_pointage(code, type_pointage, fen):
        try:
            now_str = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
            r = requests.post(
                "http://127.0.0.1:5000/api/pointage",
                json={"code": code, "type_pointage": type_pointage, "date_heure": now_str},
                headers={"Content-Type": "application/json"}
            )
            data = r.json()
            if r.status_code == 200:
                messagebox.showinfo("Succès", f"{data['employe']} a pointé une {data['type']} le {data['date_heure']}")
            elif r.status_code == 409:
                messagebox.showwarning("Attention", data["message"])
            else:
                messagebox.showerror("Erreur", data.get("message", "Erreur"))
        except Exception as e:
            messagebox.showerror("Erreur", f"Erreur : {e}")
        finally:
            fen.destroy()
            clear_code()

    def creer_compte():
        fen = tk.Toplevel(root)
        fen.title("Créer un compte")
        fen.geometry("350x400")
        fen.configure(bg="white")
        tk.Label(fen, text="Nom", font=("Segoe UI", 12), bg="white").pack(pady=5)
        entry_nom = tk.Entry(fen, font=("Segoe UI", 12))
        entry_nom.pack()
        tk.Label(fen, text="Code PIN (obligatoire)", font=("Segoe UI", 12), bg="white").pack(pady=5)
        entry_pin = tk.Entry(fen, font=("Segoe UI", 12))
        entry_pin.pack()
        tk.Label(fen, text="Code RFID (optionnel)", font=("Segoe UI", 12), bg="white").pack(pady=5)
        entry_rfid = tk.Entry(fen, font=("Segoe UI", 12))
        entry_rfid.pack()
        tk.Label(fen, text="Rôle (admin/employe)", font=("Segoe UI", 12), bg="white").pack(pady=5)
        entry_role = tk.Entry(fen, font=("Segoe UI", 12))
        entry_role.insert(0, "employe")
        entry_role.pack()
        tk.Label(fen, text="CIN", font=("Segoe UI", 12), bg="white").pack(pady=5)
        entry_cin = tk.Entry(fen, font=("Segoe UI", 12))
        entry_cin.pack()

        def envoyer():
            nom = entry_nom.get().strip()
            pin = entry_pin.get().strip()
            rfid = entry_rfid.get().strip()
            role = entry_role.get().strip()
            cin = entry_cin.get().strip()
            if not nom or not pin:
                messagebox.showwarning("Erreur", "Nom et Code PIN obligatoires.")
                return
            if not pin.isdigit():
                messagebox.showwarning("Erreur", "Le code PIN doit être numérique.")
                return
            if rfid and not rfid.isdigit():
                messagebox.showwarning("Erreur", "Le code RFID doit être numérique.")
                return
            try:
                r = requests.post(
                    "http://127.0.0.1:5000/api/employes",
                    json={"nom": nom, "code_pin": pin, "code_rfid": rfid, "role": role, "cin": cin},
                    headers={"Content-Type": "application/json"}
                )
                data = r.json()
                if r.status_code == 201:
                    messagebox.showinfo("Succès", "Compte créé avec succès.")
                    fen.destroy()
                else:
                    messagebox.showerror("Erreur", data.get("message", "Erreur"))
            except Exception as e:
                messagebox.showerror("Erreur", f"Erreur réseau : {e}")

        tk.Button(fen, text="Créer", command=envoyer, font=("Segoe UI", 12),
                  bg="#28a745", fg="white").pack(pady=15)

    # --- Footer ---
    footer = tk.Frame(root, bg="white")
    footer.pack(pady=12)
    tk.Button(footer, text="Créer un compte", font=("Segoe UI", 12),
              bg="#F6B917", fg="white", padx=10, pady=4, command=creer_compte).pack(side=tk.LEFT, padx=10)
    tk.Button(footer, text="Quitter", font=("Segoe UI", 12),
              bg="#6c757d", fg="white", padx=10, pady=4, command=root.destroy).pack(side=tk.LEFT, padx=10)

    root.mainloop()

# --- Démarrage principal ---
if __name__ == "__main__":
    init_db()
    flask_thread = threading.Thread(
        target=lambda: app_api.run(host="0.0.0.0", port=5000, debug=False, use_reloader=False)
    )
    flask_thread.start()
    lancer_interface()
    flask_thread.join()
