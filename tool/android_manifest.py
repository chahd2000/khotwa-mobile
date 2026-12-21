"""Prépare le AndroidManifest.xml créé par `flutter create` (utilisé par la CI).

1. Nom affiché sous l'icône : « Khotwa ».
2. Permission INTERNET (Supabase, liens officiels).
3. Blocs <queries> pour http et https : sans eux, Android 11+ peut refuser
   d'ouvrir Chrome depuis l'app (url_launcher).
4. Rappels des dates limites (flutter_local_notifications) : permission
   RECEIVE_BOOT_COMPLETED et les 2 « receivers » qui affichent les
   notifications programmées, même après un redémarrage du téléphone.

Usage : python3 tool/android_manifest.py android/app/src/main/AndroidManifest.xml
"""
import re
import sys

path = sys.argv[1]
xml = open(path, encoding="utf-8").read()

xml = re.sub(r'android:label="[^"]*"', 'android:label="Khotwa"', xml, count=1)

if "android.permission.INTERNET" not in xml:
    xml = xml.replace(
        "<application",
        '<uses-permission android:name="android.permission.INTERNET"/>\n    <application',
        1,
    )

LINKS = """
        <intent>
            <action android:name="android.intent.action.VIEW"/>
            <data android:scheme="https"/>
        </intent>
        <intent>
            <action android:name="android.intent.action.VIEW"/>
            <data android:scheme="http"/>
        </intent>"""

if 'android:scheme="https"' not in xml:
    if "<queries>" in xml:
        xml = xml.replace("<queries>", "<queries>" + LINKS, 1)
    else:
        xml = xml.replace("</manifest>", "    <queries>" + LINKS + "\n    </queries>\n</manifest>", 1)

# Appeler un numéro d'aide depuis un conseil (lien tel:).
DIAL = """
        <intent>
            <action android:name="android.intent.action.DIAL"/>
            <data android:scheme="tel"/>
        </intent>"""
if 'android:scheme="tel"' not in xml:
    xml = xml.replace("<queries>", "<queries>" + DIAL, 1)

if "android.permission.RECEIVE_BOOT_COMPLETED" not in xml:
    xml = xml.replace(
        "<application",
        '<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>\n    <application',
        1,
    )

RECEIVERS = """
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
"""
if "ScheduledNotificationReceiver" not in xml:
    xml = xml.replace("</application>", RECEIVERS + "    </application>", 1)

open(path, "w", encoding="utf-8").write(xml)
print("AndroidManifest.xml prêt :", path)
