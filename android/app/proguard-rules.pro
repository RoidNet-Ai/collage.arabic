# Flutter and the plugins keep their own rules; this file holds the app's.
# Ads and billing classes are referenced from the manifest and from the
# engine, so keep their entry points.
-keep class com.google.android.gms.ads.** { *; }
-keep class com.android.billingclient.** { *; }
-dontwarn com.google.android.gms.**
# WorkManager/Room init via androidx.startup before Flutter; R8 full mode
# strips reflective WorkDatabase_Impl and release dies on open (fleet
# lesson 2026-12-15, reproduced here run 50309529268).
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
-keep class androidx.work.** { *; }
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keepclasseswithmembernames class * { @androidx.room.* <methods>; }
-dontwarn androidx.work.**
-dontwarn androidx.room.**
