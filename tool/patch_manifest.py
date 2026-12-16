
from pathlib import Path

manifest = Path("android/app/src/main/AndroidManifest.xml")

content = manifest.read_text(encoding="utf-8")

permissions = """    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
"""

if "android.permission.INTERNET" not in content:
    content = content.replace("<application", permissions + "\n    <application", 1)

manifest.write_text(content, encoding="utf-8")

print("Manifest Android mis à jour avec succès.")
