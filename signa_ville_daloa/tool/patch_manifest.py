"""Ajoute les permissions et le nom de l'application dans AndroidManifest.xml."""
import re, pathlib

p = pathlib.Path('android/app/src/main/AndroidManifest.xml')
s = p.read_text(encoding='utf-8')
perms = (
    '    <uses-permission android:name="android.permission.INTERNET"/>\n'
    '    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>\n'
    '    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>\n'
)
if 'ACCESS_FINE_LOCATION' not in s:
    s = s.replace('<application', perms + '    <application', 1)
s = re.sub(r'android:label="[^"]*"', 'android:label="SIGNA-VILLE Daloa"', s, count=1)
if 'allowBackup' not in s:
    s = s.replace('<application', '<application\n        android:allowBackup="false"', 1)
p.write_text(s, encoding='utf-8')
print('Manifeste Android modifié.')
