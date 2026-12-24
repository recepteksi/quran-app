//
//  Generated file. Do not edit.
//

import FlutterMacOS
import Foundation

import app_host
import audio_session
import just_audio
import open_on_wake
import shared_preferences_foundation

func RegisterGeneratedPlugins(registry: FlutterPluginRegistry) {
  AppHostPlugin.register(with: registry.registrar(forPlugin: "AppHostPlugin"))
  AudioSessionPlugin.register(with: registry.registrar(forPlugin: "AudioSessionPlugin"))
  JustAudioPlugin.register(with: registry.registrar(forPlugin: "JustAudioPlugin"))
  OpenOnWakePlugin.register(with: registry.registrar(forPlugin: "OpenOnWakePlugin"))
  SharedPreferencesPlugin.register(with: registry.registrar(forPlugin: "SharedPreferencesPlugin"))
}
