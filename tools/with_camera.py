"""Adds the GMCamera extension to a COPY of this repository, and its picture behind the demo's page "Birds":
    python tools/with_camera.py <copy of this repository> <GMCamera repository>
iPhones give the volume buttons and Camera Control only while a camera runs, so this is how to try them."""
import os, re, shutil, sys

copy, camera = sys.argv[1:3]
src, dst = os.path.join(camera, 'source', 'GMCamera_gml'), os.path.join(copy, 'source', 'GMPhoneButtons_gml')
assert os.path.abspath(copy) != os.path.abspath(os.path.join(os.path.dirname(__file__), '..')), 'a copy, not the repository itself'
lines = []
for p in ['extensions/GMCamera', 'scripts/GMCamera_API', 'scripts/GMCamera_tools', 'shaders/shd_device_camera']:
    name = p.split('/')[1]
    shutil.copytree(os.path.join(src, p), os.path.join(dst, p), dirs_exist_ok=True, ignore=lambda d, names: ['source'] if os.path.basename(d) == 'GMCamera' else [])
    yy = os.path.join(dst, p, name + '.yy')
    t = open(yy, encoding='utf-8').read()
    open(yy, 'w', encoding='utf-8', newline='\n').write(re.sub(r'"parent"\s*:\s*\{[^}]*\}', '"parent":{"name":"GMPhoneButtons","path":"GMPhoneButtons.yyp",}', t, count=1))
    lines.append('    {"id":{"name":"%s","path":"%s/%s.yy",},},\n' % (name, p, name))
p = os.path.join(dst, 'GMPhoneButtons.yyp')
t = open(p, encoding='utf-8').read()
open(p, 'w', encoding='utf-8', newline='\n').write(t.replace('  "resources":[\n', '  "resources":[\n' + ''.join(l for l in lines if l not in t), 1))
p = os.path.join(dst, 'scripts', 'scr_gpb_demo', 'scr_gpb_demo.gml')
t = open(p, encoding='utf-8').read()
for mark, code in {
    'open': 'camera = device_camera_open("", {}, function(_e) { if (_e.error != 0) show_debug_message("GPB: camera " + _e.message); });\n'
            '    help = "Volume down, volume up or Camera Control takes the picture";',
    'draw': 'if (camera > 0)\n        {\n            device_camera_update(camera);\n            draw_set_alpha(0.6);\n            device_camera_draw(camera, 0, 60, DEMO_W, DEMO_H - 60);\n            draw_set_alpha(1);\n        }',
    'close': 'if (camera > 0) device_camera_free(camera);'}.items():
    assert t.count('// with_camera: ' + mark) == 1
    t = t.replace('// with_camera: ' + mark, code)
open(p, 'w', encoding='utf-8', newline='\n').write(t)
print('added GMCamera to', dst)
