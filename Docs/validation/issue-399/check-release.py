"""Inspect a built .app without launching it or reading any user records."""
import argparse
import plistlib
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("app", type=Path)
args = parser.parse_args()
app = args.app.resolve(strict=True)
bundles = [app, *app.rglob("*.appex"), *app.rglob("*.app")]
names = {bundle.name for bundle in bundles}
if not {"Mulimi.app", "WidgetExtension.appex", "MulimiWatch.app"} <= names:
    parser.error("Expected the iOS app, widget and Watch app together")

for bundle in bundles:
    info = plistlib.loads((bundle / "Info.plist").read_bytes())
    if not (bundle / info["CFBundleExecutable"]).is_file():
        parser.error(f"{bundle.name}: missing executable")
    if any("posthog" in key.lower() for key in info):
        parser.error(f"{bundle.name}: unexpected PostHog setting")
    print(bundle.name, info["CFBundleShortVersionString"], info["CFBundleVersion"])

# Also check embedded frameworks and resources. Never print matched content.
markers = (b"posthog", b"volume_ml", b"daily_goal_ml", b"previous_goal_ml", b"new_goal_ml", b"water_preset_logged")
files = 0
for path in app.rglob("*"):
    if "posthog" in path.name.lower():
        parser.error("Found a PostHog artifact")
    if path.is_file():
        files += 1
        content = path.read_bytes().lower()
        if any(name in content for name in markers):
            parser.error(f"{path.name}: blocked marker found")
print(f"Checked {files} files. No blocked markers. Static check only.")
