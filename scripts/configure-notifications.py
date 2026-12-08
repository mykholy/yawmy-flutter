"""Apply idempotent notification configuration to generated Android runner."""
from pathlib import Path
import re
import xml.etree.ElementTree as ET

root = Path(__file__).resolve().parents[1]
manifest = root / "android/app/src/main/AndroidManifest.xml"
ns = "http://schemas.android.com/apk/res/android"
ET.register_namespace("android", ns)
tree = ET.parse(manifest)
node = tree.getroot()
name = f"{{{ns}}}name"
for permission in ("android.permission.POST_NOTIFICATIONS", "android.permission.RECEIVE_BOOT_COMPLETED"):
    if not any(x.get(name) == permission for x in node.findall("uses-permission")):
        node.insert(0, ET.Element("uses-permission", {name: permission}))
app = node.find("application")
for suffix, actions in (
    ("ScheduledNotificationReceiver", ()),
    ("ScheduledNotificationBootReceiver", ("android.intent.action.BOOT_COMPLETED", "android.intent.action.MY_PACKAGE_REPLACED", "android.intent.action.QUICKBOOT_POWERON", "com.htc.intent.action.QUICKBOOT_POWERON")),
):
    full = "com.dexterous.flutterlocalnotifications." + suffix
    if any(x.get(name) == full for x in app.findall("receiver")):
        continue
    receiver = ET.SubElement(app, "receiver", {name: full, f"{{{ns}}}exported": "false"})
    if actions:
        intent = ET.SubElement(receiver, "intent-filter")
        for action in actions:
            ET.SubElement(intent, "action", {name: action})
tree.write(manifest, encoding="utf-8", xml_declaration=True)

gradle = root / "android/app/build.gradle.kts"
if not gradle.exists():
    raise RuntimeError("Expected Flutter Kotlin Gradle template")
source = gradle.read_text()
source = re.sub(r"compileSdk\s*=\s*flutter\.compileSdkVersion", "compileSdk = maxOf(flutter.compileSdkVersion, 35)", source)
if "isCoreLibraryDesugaringEnabled = true" not in source:
    source = source.replace("compileOptions {", "compileOptions {\n        isCoreLibraryDesugaringEnabled = true")
if "coreLibraryDesugaring(" not in source:
    source += '\n dependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
gradle.write_text(source)
