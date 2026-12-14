#!/bin/bash
# Regenerates the glue code after a change of the API (laptop): spec.gmidl -> Mac (extgen) -> back here.
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh macmini 'cd ~/Github/GMPhoneButtons/source/GMPhoneButtons_gml/extensions/GMPhoneButtons/source && ~/tools/extgen/extgen --config config.json'
bash tools/mac/pull_generated.sh
perl tools/mac/patch_ios_min.pl source/GMPhoneButtons_gml/extensions/GMPhoneButtons/source/cmake/apple_mobile/extgen_xcframework_package.cmake
perl tools/patch_extcore_web.pl source/GMPhoneButtons_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml
python tools/patch_callbacks_web.py
python tools/sync_yy.py
