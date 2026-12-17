"""Configuration d'AureviaFact.  NE PAS publier ce fichier avec un vrai mot de passe (Git !).
Valeurs lues dans les variables d'environnement si elles existent."""
import os

DB = {
    "host":     os.environ.get("AF_HOST", "localhost"),
    "port":     int(os.environ.get("AF_PORT", "5432")),
    "dbname":   os.environ.get("AF_DBNAME", "postgres"),   # <- nom EXACT de la base vue dans pgAdmin
    "user":     os.environ.get("AF_USER", "postgres"),
    "password": os.environ.get("AF_PASSWORD", "emma25"),   # mot de passe local de développement
}
LOGIN_COURANT = os.environ.get("AF_LOGIN", "commercial1")   # utilisateur (table utilisateur) qui crée les devis
