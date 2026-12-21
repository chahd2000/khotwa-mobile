"""Prépare le dossier android/ de Khotwa (sur un PC comme dans la CI GitHub).

Le dossier android/ n'est pas dans le dépôt : Flutter le génère. Ce script
fait en une commande tout ce qu'il faut ensuite :

1. crée android/ avec `flutter create` s'il n'existe pas ;
2. installe les paquets (`flutter pub get`) ;
3. remplace l'icône par défaut par le logo Khotwa (flutter_launcher_icons)
   et vérifie que c'est bien le logo (l'icône de Flutter pèse ~1 Ko) ;
4. règle AndroidManifest.xml : nom « Khotwa », Internet, ouverture des
   liens, rappels des dates limites (tool/android_manifest.py) ;
5. règle Gradle pour les notifications : desugaring, Android 7+
   (tool/android_gradle.py).

Usage (à la racine du projet) :
    python3 tool/setup_android.py        (Mac / Linux)
    python  tool/setup_android.py        (Windows)
"""
import os
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)


def run(*cmd):
    print("$", " ".join(cmd), flush=True)
    exe = shutil.which(cmd[0]) or cmd[0]  # flutter.bat / dart.bat sous Windows
    subprocess.run([exe, *cmd[1:]], check=True)


if shutil.which("flutter") is None:
    sys.exit("Flutter est introuvable : installe-le puis vérifie avec « flutter --version ».")

if not os.path.isdir("android"):
    run("flutter", "create", ".", "--project-name", "khotwa_tn", "--org", "tn.supcom.khotwa", "--platforms", "android")

run("flutter", "pub", "get")
run("dart", "run", "flutter_launcher_icons", "-f", "flutter_launcher_icons.yaml")

icon = os.path.join("android", "app", "src", "main", "res", "mipmap-xxxhdpi", "ic_launcher.png")
if not os.path.exists(icon) or os.path.getsize(icon) < 5000:
    sys.exit("L'icône générée n'est pas le logo Khotwa : vérifier flutter_launcher_icons.yaml.")

run(sys.executable, os.path.join("tool", "android_manifest.py"),
    os.path.join("android", "app", "src", "main", "AndroidManifest.xml"))
run(sys.executable, os.path.join("tool", "android_gradle.py"), os.path.join("android", "app"))

print("\nAndroid est prêt. Lance l'app avec : flutter run --dart-define-from-file=env.json")
