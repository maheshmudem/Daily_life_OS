# Flutter / Drift / SQLite / Local Notifications / Biometrics R8 Keep Rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# flutter_local_notifications Gson / ScheduledNotificationReceiver
-keep class com.dexterous.** { *; }
-keepattributes Signature
-keepattributes *Annotation*
-keep class sun.misc.Unsafe { *; }

# local_auth / AndroidX Biometric
-keep class androidx.biometric.** { *; }

# sqlite3 native library
-keep class org.sqlite.** { *; }
-keep class com.tekartik.sqflite.** { *; }

# flutter_secure_storage / Tink crypto
-keepclassmembers class * extends com.google.crypto.tink.shaded.protobuf.GeneratedMessageLite {
    <fields>;
}
-dontwarn java.lang.invoke.StringConcatFactory
-dontwarn org.slf4j.**
-dontwarn javax.annotation.**
