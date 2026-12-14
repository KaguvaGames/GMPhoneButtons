{
  "$GMExtension": "",
  "%Name": "GMPhoneButtons",
  "androidactivityinject": null,
  "androidclassname": "GMPhoneButtons",
  "androidcodeinjection": "\r\n<YYAndroidManifestActivityInject>\r\n<toExpand condition='${YYEXTOPT_GMPhoneButtons_android_air_actions}'>\r\n<intent-filter><action android:name=\"com.samsung.android.support.REMOTE_ACTION\" /></intent-filter>\r\n<meta-data android:name=\"com.samsung.android.support.REMOTE_ACTION\" android:resource=\"@xml/gmphonebuttons_air\" />\r\n</toExpand>\r\n</YYAndroidManifestActivityInject>\r\n",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMPhoneButtons",
  "copyToTargets": -1,
  "description": "Headphone and media buttons, capture buttons and pens as game input",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMPhoneButtons.ext",
      "final": "",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__phone_buttons_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__phone_buttons_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__phone_buttons_get_info",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__phone_buttons_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_is_available",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} button\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_is_available",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_is_available",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_get_availability",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} button\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_get_availability",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_get_availability",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__phone_buttons_set_callback",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_set_callback",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__phone_buttons_set_callback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_clear_callback",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_clear_callback",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_clear_callback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_start",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} group\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_start",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_start",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_stop",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} group\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_stop",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_stop",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_is_started",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} group\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_is_started",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_is_started",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_is_ready",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} group\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_check",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} button\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_check",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_check",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_get_time",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_get_time",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_get_time",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_set_merge_play",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} merge\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_set_merge_play",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_set_merge_play",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_set_multi_click",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} multi\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_set_multi_click",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_set_multi_click",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_set_media_info",
          "argCount": 2,
          "args": [
            1,
            1
          ],
          "documentation": "@param {String} title\n@param {String} artist\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_set_media_info",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_set_media_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__phone_buttons_get_pen",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_get_pen",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__phone_buttons_get_pen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_get_pen_action",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} button\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_get_pen_action",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_get_pen_action",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_test_device",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} on\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_test_device",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_test_device",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_test_event",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} button\n@param {Real} phase\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_test_event",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_test_event",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_test_set_availability",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} button\n@param {Real} availability\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_test_set_availability",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_test_set_availability",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_test_pen",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} present\n@param {Real} x\n@param {Real} y\n@param {Real} distance\n@param {Real} pressure\n@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_test_pen",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_test_pen",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "phone_buttons_test_leave",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__phone_buttons_test_leave",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "phone_buttons_test_leave",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMPhoneButtons_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMPhoneButtons_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMPhoneButtons_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMPhoneButtons.js",
          "name": "GMPhoneButtons.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMPhoneButtons.dll",
          "name": "GMPhoneButtons.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMPhoneButtons.dylib",
          "name": "libGMPhoneButtons.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMPhoneButtons.so",
          "name": "libGMPhoneButtons.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "AVFoundation.framework",
      "embed": 0,
      "name": "AVFoundation.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "AVKit.framework",
      "embed": 0,
      "name": "AVKit.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "Foundation.framework",
      "embed": 0,
      "name": "Foundation.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "MediaPlayer.framework",
      "embed": 0,
      "name": "MediaPlayer.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "UIKit.framework",
      "embed": 0,
      "name": "UIKit.framework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMPhoneButtons.xcframework",
      "embed": 0,
      "name": "GMPhoneButtons.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMPhoneButtons",
  "options": [
    {
      "$GMExtensionOption": "",
      "%Name": "android_air_actions",
      "defaultValue": "False",
      "description": "Asks Samsung phones to send the pen gestures in the air (PenAirClick and so on). Players have to allow them once in the settings of their phone. docs/S_PEN.md",
      "displayName": "Android: S Pen air actions",
      "exportToINI": false,
      "extensionId": null,
      "guid": "dc02c55e-1ff1-5ad3-b73b-039912fce419",
      "hidden": false,
      "listItems": [],
      "name": "android_air_actions",
      "optType": 0,
      "resourceType": "GMExtensionOption",
      "resourceVersion": "2.0"
    }
  ],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMPhoneButtons",
    "path": "folders/GMPhoneButtons.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}
