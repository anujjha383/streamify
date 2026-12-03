#!/usr/bin/env python3
"""
Runs in CI after `flutter create` has (re)generated the android/ folder
(that folder is never committed to git — it's regenerated fresh on every
build). Patches AndroidManifest.xml with the permissions and the
background-playback service/receiver the app needs, and writes the native
MainActivity.kt that implements the equalizer/bass-boost bridge.
Safe to re-run: every change is guarded so re-running doesn't duplicate it.
"""
import os
import re

MANIFEST_PATH = "android/app/src/main/AndroidManifest.xml"
ORG = "com.anuj"
PACKAGE = f"{ORG}.streamify"


def patch_manifest():
    with open(MANIFEST_PATH, "r", encoding="utf-8") as f:
        content = f.read()

    # App label.
    content = re.sub(r'android:label="[^"]*"', 'android:label="Streamify"', content, count=1)

    permissions = [
        '<uses-permission android:name="android.permission.INTERNET" />',
        '<uses-permission android:name="android.permission.WAKE_LOCK" />',
        '<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />',
        '<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />',
        '<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />',
        '<uses-permission android:name="android.permission.READ_MEDIA_AUDIO" />',
        '<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />',
    ]
    manifest_open_match = re.search(r'<manifest[^>]*>', content)
    insert_at = manifest_open_match.end()
    for perm in permissions:
        key = perm.split('android:name="')[1].split('"')[0]
        if key not in content:
            content = content[:insert_at] + "\n    " + perm + content[insert_at:]
            insert_at += len("\n    " + perm)

    # Background-playback service + media button receiver (just_audio_background).
    if "com.ryanheise.audioservice.AudioService" not in content:
        block = (
            '\n    <service\n'
            '        android:name="com.ryanheise.audioservice.AudioService"\n'
            '        android:foregroundServiceType="mediaPlayback"\n'
            '        android:exported="true">\n'
            '        <intent-filter>\n'
            '            <action android:name="android.media.browse.MediaBrowserService" />\n'
            '        </intent-filter>\n'
            '    </service>\n\n'
            '    <receiver\n'
            '        android:name="com.ryanheise.audioservice.MediaButtonReceiver"\n'
            '        android:exported="true">\n'
            '        <intent-filter>\n'
            '            <action android:name="android.intent.action.MEDIA_BUTTON" />\n'
            '        </intent-filter>\n'
            '    </receiver>\n'
        )
        content = content.replace("</application>", block + "</application>")

    with open(MANIFEST_PATH, "w", encoding="utf-8") as f:
        f.write(content)
    print("AndroidManifest.xml patched.")


def write_main_activity():
    kotlin_dir = f"android/app/src/main/kotlin/{PACKAGE.replace('.', '/')}"
    os.makedirs(kotlin_dir, exist_ok=True)
    path = os.path.join(kotlin_dir, "MainActivity.kt")
    content = f'''package {PACKAGE}

import android.media.audiofx.BassBoost
import android.media.audiofx.Equalizer
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Small native bridge used only by lib/services/equalizer_service.dart.
 * Wraps the stock Android Equalizer/BassBoost audio effects, attached to
 * the audio session that just_audio is playing through.
 */
class MainActivity : FlutterActivity() {{
    private val channelName = "com.anuj.streamify/equalizer"
    private var equalizer: Equalizer? = null
    private var bassBoost: BassBoost? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {{
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler {{ call, result ->
            try {{
                when (call.method) {{
                    "init" -> {{
                        val sessionId = call.argument<Int>("sessionId") ?: 0
                        releaseEffects()
                        equalizer = Equalizer(0, sessionId).apply {{ enabled = true }}
                        bassBoost = BassBoost(0, sessionId).apply {{ enabled = true }}
                        result.success(true)
                    }}
                    "getBandFrequencies" -> {{
                        val eq = equalizer
                        if (eq == null) {{
                            result.success(listOf<String>())
                        }} else {{
                            val bands = eq.numberOfBands
                            val freqs = (0 until bands).map {{ i ->
                                val centerHz = eq.getCenterFreq(i.toShort()) / 1000
                                if (centerHz >= 1000) "${{centerHz / 1000}}kHz" else "${{centerHz}}Hz"
                            }}
                            result.success(freqs)
                        }}
                    }}
                    "setBandLevel" -> {{
                        val band = call.argument<Int>("band") ?: 0
                        val level = call.argument<Int>("level") ?: 0
                        equalizer?.setBandLevel(band.toShort(), level.toShort())
                        result.success(null)
                    }}
                    "setBassBoost" -> {{
                        val strength = call.argument<Int>("strength") ?: 0
                        bassBoost?.setStrength(strength.toShort())
                        result.success(null)
                    }}
                    "setEnabled" -> {{
                        val enabled = call.argument<Boolean>("enabled") ?: true
                        equalizer?.enabled = enabled
                        bassBoost?.enabled = enabled
                        result.success(null)
                    }}
                    "release" -> {{
                        releaseEffects()
                        result.success(null)
                    }}
                    else -> result.notImplemented()
                }}
            }} catch (e: Exception) {{
                result.error("EQUALIZER_ERROR", e.message, null)
            }}
        }}
    }}

    private fun releaseEffects() {{
        equalizer?.release()
        bassBoost?.release()
        equalizer = null
        bassBoost = null
    }}

    override fun onDestroy() {{
        releaseEffects()
        super.onDestroy()
    }}
}}
'''
    with open(path, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Wrote {path}")


if __name__ == "__main__":
    patch_manifest()
    write_main_activity()
