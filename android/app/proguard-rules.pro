# Flutter and the plugins keep their own rules; this file holds the app's.
# Ads and billing classes are referenced from the manifest and from the
# engine, so keep their entry points.
-keep class com.google.android.gms.ads.** { *; }
-keep class com.android.billingclient.** { *; }
-dontwarn com.google.android.gms.**
