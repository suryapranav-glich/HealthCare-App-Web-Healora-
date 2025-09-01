# Keep all annotations and required classes for Tink
-keep class com.google.crypto.tink.** { *; }
-keep class com.google.api.client.http.** { *; }
-keep class com.google.api.client.** { *; }
-keep class org.joda.time.** { *; }
-keep class javax.annotation.** { *; }
-keep class javax.lang.model.element.Modifier

# Optional: prevent R8 from removing error prone annotations
-keep class com.google.errorprone.annotations.** { *; }

# Do not strip out any class referenced by Tink
-dontwarn com.google.crypto.tink.**
-dontwarn com.google.api.client.**
-dontwarn org.joda.time.**
