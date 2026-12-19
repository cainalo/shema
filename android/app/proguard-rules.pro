# Shemá: protege plugins de câmera/QR (ML Kit) e áudio do R8.
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.mlkit.**
-keep class io.flutter.** { *; }
