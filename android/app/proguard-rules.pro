# Flutter & WorkManager / Local Notifications 릴리스 빌드 충돌 방지
-keep class androidx.work.** { *; }
-keep class com.dexterous.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn androidx.work.**
