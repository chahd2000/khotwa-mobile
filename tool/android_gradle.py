"""Prépare android/app/build.gradle(.kts) créé par `flutter create` (utilisé par la CI).

flutter_local_notifications (rappels des dates limites) a besoin :
1. du « desugaring » Java (isCoreLibraryDesugaringEnabled + desugar_jdk_libs) ;
2. d'Android 7.0 minimum (minSdk 24).

Usage : python3 tool/android_gradle.py android/app
"""
import os
import re
import sys

folder = sys.argv[1]
kts = os.path.join(folder, "build.gradle.kts")
path = kts if os.path.exists(kts) else os.path.join(folder, "build.gradle")
src = open(path, encoding="utf-8").read()
is_kts = path.endswith(".kts")

if "CoreLibraryDesugaringEnabled" not in src:
    flag = "isCoreLibraryDesugaringEnabled = true" if is_kts else "coreLibraryDesugaringEnabled true"
    src, n = re.subn(r"compileOptions\s*\{", "compileOptions {\n        " + flag, src, count=1)
    if n == 0:
        sys.exit("compileOptions introuvable dans " + path)

if "desugar_jdk_libs" not in src:
    dep = ('coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")' if is_kts
           else "coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'")
    src += "\ndependencies {\n    " + dep + "\n}\n"

if is_kts:
    src = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = maxOf(24, flutter.minSdkVersion)", src)
else:
    src = re.sub(r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion Math.max(24, flutter.minSdkVersion)", src)

open(path, "w", encoding="utf-8").write(src)
print("Gradle prêt :", path)
