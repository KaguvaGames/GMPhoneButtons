"""Puts back into GMPhoneButtons.yy what extgen's output lacks (run by tools/mac/extgen.sh; twice does no harm):
the iOS frameworks, the S Pen option, and the HTML5 file."""
import json, pathlib, re, subprocess, sys, uuid
ROOT = pathlib.Path(__file__).resolve().parents[1]
F = ROOT / 'source/GMPhoneButtons_gml/extensions/GMPhoneButtons/GMPhoneButtons.yy'
d = json.loads(re.sub(r',(\s*[}\]])', r'\1', F.read_text(encoding='utf-8')))


def framework(n):
    return {"$GMExtensionFrameworkEntry": "", "%Name": n, "embed": 0, "name": n, "resourceType": "GMExtensionFrameworkEntry", "resourceVersion": "2.0",
            "weakReference": False}


def option(name, kind, value, title, text):
    return {"$GMExtensionOption": "", "%Name": name, "defaultValue": value, "description": text, "displayName": title, "exportToINI": False, "extensionId": None,
            "guid": str(uuid.uuid5(uuid.NAMESPACE_URL, 'gmphonebuttons-option-' + name)), "hidden": False, "listItems": [], "name": name, "optType": kind,
            "resourceType": "GMExtensionOption", "resourceVersion": "2.0"}


d['description'] = 'Headphone and media buttons, capture buttons and pens as game input'
d['androidPermissions'] = []
# the resource file is always there, the system only looks at it with the option on
d['androidcodeinjection'] = ("\r\n<YYAndroidManifestActivityInject>\r\n<toExpand condition='${YYEXTOPT_GMPhoneButtons_android_air_actions}'>\r\n"
                             '<intent-filter><action android:name="com.samsung.android.support.REMOTE_ACTION" /></intent-filter>\r\n'
                             '<meta-data android:name="com.samsung.android.support.REMOTE_ACTION" android:resource="@xml/gmphonebuttons_air" />\r\n'
                             '</toExpand>\r\n</YYAndroidManifestActivityInject>\r\n')
d['iosSystemFrameworkEntries'] = [framework(n + '.framework') for n in ('AVFoundation', 'AVKit', 'Foundation', 'MediaPlayer', 'UIKit')]
d['iosThirdPartyFrameworkEntries'] = [framework('GMPhoneButtons.xcframework')]
d['options'] = [option('android_air_actions', 0, 'False', 'Android: S Pen air actions',
                       'Asks Samsung phones to send the pen gestures in the air (PenAirClick and so on). Players have to allow them once in the '
                       'settings of their phone. docs/S_PEN.md')]
d['ioscodeinjection'] = ''
F.write_text(json.dumps(d, indent=2, ensure_ascii=False) + '\n', encoding='utf-8', newline='\n')
subprocess.check_call([sys.executable, str(ROOT / 'tools/web/make_web.py'), '--yy'])
print('GMPhoneButtons.yy: frameworks, options, HTML5 file;', len(d['files'][0]['functions']), 'functions')
