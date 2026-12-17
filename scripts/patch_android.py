#!/usr/bin/env python3
"""Applies Suraksha's Android settings on top of the project that
`flutter create` generated. Idempotent: safe to run twice.

We patch the generated files instead of shipping our own Gradle files, so the
build always matches whatever AGP/Gradle/Kotlin versions Flutter 3.50.3 ships.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "android/app/src/main/AndroidManifest.xml"
MARK = "<!-- suraksha:patched -->"

PERMISSIONS = """    <!-- Suraksha permissions (PRD section 10). Nothing else is requested. -->
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    <!-- Deliberately NOT requested: SEND_SMS, READ_SMS, RECEIVE_SMS,
         READ_CONTACTS, ACCESS_BACKGROUND_LOCATION, CAMERA, RECORD_AUDIO,
         SYSTEM_ALERT_WINDOW, BIND_DEVICE_ADMIN, BIND_ACCESSIBILITY_SERVICE. -->
"""

QUERIES = """        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="sms"/></intent>
        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="tel"/></intent>
        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>
"""


def patch_manifest() -> None:
    text = MANIFEST.read_text(encoding="utf-8")
    if MARK in text:
        print("manifest: already patched")
        return

    # 1) permissions right after the opening <manifest ...> tag
    m = re.search(r"<manifest\b[^>]*>", text)
    if not m:
        sys.exit("manifest: <manifest> tag not found")
    text = text[: m.end()] + "\n" + PERMISSIONS + text[m.end():]

    # 2) application: label + no cloud backup of encrypted prefs
    app = re.search(r"<application\b[^>]*>", text)
    if not app:
        sys.exit("manifest: <application> tag not found")
    tag = app.group(0)
    if "android:label=" in tag:
        new_tag = re.sub(r'android:label="[^"]*"', 'android:label="Suraksha"', tag)
    else:
        new_tag = tag[:-1] + ' android:label="Suraksha">'
    if "android:allowBackup" not in new_tag:
        new_tag = new_tag[:-1] + ' android:allowBackup="false">'
    text = text.replace(tag, new_tag, 1)

    # 3) package visibility so sms:/tel:/https: links can be opened
    if "</queries>" in text:
        text = text.replace("</queries>", QUERIES + "    </queries>", 1)
    else:
        text = text.replace(
            "</manifest>", "    <queries>\n" + QUERIES + "    </queries>\n</manifest>", 1
        )

    text = text.replace("</manifest>", "    " + MARK + "\n</manifest>", 1)
    MANIFEST.write_text(text, encoding="utf-8")
    print("manifest: patched")


def patch_min_sdk() -> None:
    """PRD: Android 10+ baseline (API 29). Flutter's default is lower."""
    for name in ("build.gradle.kts", "build.gradle"):
        f = ROOT / "android/app" / name
        if not f.exists():
            continue
        s = f.read_text(encoding="utf-8")
        new = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 29", s)
        new = re.sub(
            r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 29", new
        )
        if new != s:
            f.write_text(new, encoding="utf-8")
            print(f"{name}: minSdk set to 29")
        elif re.search(r"minSdk(Version)?\s*=?\s*29", s):
            print(f"{name}: minSdk already 29")
        else:
            print(f"WARNING {name}: could not find minSdk line; set minSdk to 29 by hand")
        return
    print("WARNING: no android/app/build.gradle(.kts) found")



NOTIF_MARK = "<!-- suraksha:notifications -->"
NOTIF_PERMS = """    <!-- Safe Walk reminder (flutter_local_notifications). Inexact alarms only:
         no SCHEDULE_EXACT_ALARM / USE_EXACT_ALARM needed. -->
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
"""
NOTIF_RECEIVERS = """        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
"""


def patch_manifest_notifications() -> None:
    text = MANIFEST.read_text(encoding="utf-8")
    if NOTIF_MARK in text:
        print("manifest: notifications already patched")
        return
    app = re.search(r"<application\b", text)
    if not app or "</application>" not in text:
        sys.exit("manifest: <application> block not found")
    text = text[: app.start()] + NOTIF_PERMS + "\n    " + text[app.start():]
    text = text.replace("</application>", NOTIF_RECEIVERS + "    </application>", 1)
    text = text.replace("</manifest>", "    " + NOTIF_MARK + "\n</manifest>", 1)
    MANIFEST.write_text(text, encoding="utf-8")
    print("manifest: notification permissions + receivers added")


DESUGAR_DEP = 'coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")'


def patch_gradle_desugaring() -> None:
    """flutter_local_notifications needs core library desugaring (plugin README)."""
    f = ROOT / "android/app/build.gradle.kts"
    if not f.exists():
        print("WARNING: android/app/build.gradle.kts not found. Enable core library "
              "desugaring by hand (see flutter_local_notifications README).")
        return
    s = f.read_text(encoding="utf-8")
    changed = False
    if "isCoreLibraryDesugaringEnabled" not in s:
        new, n = re.subn(r"(compileOptions\s*\{)", r"\1\n        isCoreLibraryDesugaringEnabled = true", s, count=1)
        if n == 0:
            print("WARNING: no compileOptions block found; add isCoreLibraryDesugaringEnabled = true by hand")
        else:
            s, changed = new, True
    if "coreLibraryDesugaring(" not in s:
        if re.search(r"^dependencies\s*\{", s, re.M):
            s = re.sub(r"^(dependencies\s*\{)", r"\1\n    " + DESUGAR_DEP, s, count=1, flags=re.M)
        else:
            s = s.rstrip() + "\n\ndependencies {\n    " + DESUGAR_DEP + "\n}\n"
        changed = True
    if changed:
        f.write_text(s, encoding="utf-8")
        print("build.gradle.kts: core library desugaring enabled")
    else:
        print("build.gradle.kts: desugaring already enabled")

if __name__ == "__main__":
    if not MANIFEST.exists():
        sys.exit(f"{MANIFEST} not found - run `flutter create` first")
    patch_manifest()
    patch_min_sdk()
    patch_manifest_notifications()
    patch_gradle_desugaring()
