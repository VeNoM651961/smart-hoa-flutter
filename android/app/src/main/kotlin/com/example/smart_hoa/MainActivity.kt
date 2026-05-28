package com.example.smart_hoa

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import com.yandex.mapkit.MapKitFactory

class MainActivity: FlutterActivity() {
  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    MapKitFactory.setApiKey("c6271d83-2df7-42e2-8cb2-d8d919e9124f")
    MapKitFactory.initialize(this)
    super.configureFlutterEngine(flutterEngine)
  }
}
