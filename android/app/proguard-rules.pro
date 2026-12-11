# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Keep SharedPreferences plugin
-keep class androidx.datastore.** { *; }

# Dart/Flutter entry points
-keep class com.liveup.app.** { *; }

# Prevent stripping of native methods
-keepclassmembers class * {
    native <methods>;
}

# Flutter references Play Core (deferred components) classes this app does not ship.
-dontwarn com.google.android.play.core.**
