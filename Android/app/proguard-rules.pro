# Proguard / R8 rules for FieldDogWater Android

# 1. Preserve Line Numbers & Source Files for Google Play Deobfuscation
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses,EnclosingMethod

# 2. Room Database
-keep class * extends androidx.room.RoomDatabase { *; }
-keep class * extends androidx.room.migration.Migration { *; }
-keep @androidx.room.Entity class * { *; }
-keep @androidx.room.Dao interface * { *; }
-keepclassmembers class * {
    @androidx.room.TypeConverter *;
}
-keep class com.andy.fielddogwater.data.local.** { *; }
-keep class com.andy.fielddogwater.data.local.entity.** { *; }
-keep class com.andy.fielddogwater.data.local.dao.** { *; }

# 3. Google Play Billing Library
-keep class com.android.vending.billing.** { *; }
-keep class com.android.billingclient.** { *; }
-keep class com.google.android.gms.internal.play_billing.** { *; }

# 4. Domain Models & Catalogs (Entities, Enums, Catalogs)
-keep class com.andy.fielddogwater.domain.model.** { *; }
-keep enum com.andy.fielddogwater.domain.model.** { *; }
-keep class com.andy.fielddogwater.catalog.** { *; }
-keep class com.andy.fielddogwater.domain.pro.** { *; }

# 5. Jetpack Compose
-keepclassmembers class * {
    @androidx.compose.runtime.Composable *;
}

# 6. Android Receivers & App Entry
-keep class com.andy.fielddogwater.FieldDogWaterApp { *; }
-keep class com.andy.fielddogwater.MainActivity { *; }
-keep class com.andy.fielddogwater.notifications.ReminderReceiver { *; }
-keep class com.andy.fielddogwater.notifications.BootReceiver { *; }

# 7. Kotlin Coroutines
-keepnames class kotlinx.coroutines.internal.MainDispatcherFactory {}
-keepnames class kotlinx.coroutines.CoroutineExceptionHandler {}

# 8. Google Mobile Ads & UMP
-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.android.ump.** { *; }
-keep class com.andy.fielddogwater.ads.** { *; }
