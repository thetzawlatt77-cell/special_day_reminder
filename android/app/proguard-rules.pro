# Keep Flutter and plugin entry points
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep Play Core classes used by Flutter deferred components
-keep class com.google.android.play.core.splitinstall.** { *; }
-keep class com.google.android.play.core.splitcompat.** { *; }
-keep class com.google.android.play.core.tasks.** { *; }

# Keep Kotlin metadata
-keep class kotlin.Metadata { *; }

# Keep parcelables
-keepclassmembers class * implements android.os.Parcelable {
  static ** CREATOR;
}

# Add additional rules for libraries if needed

