# device_calendar: R8 strips its model classes in release builds, which makes
# retrieveCalendars() and other calls fail. See device_calendar README.
-keep class com.builttoroam.devicecalendar.** { *; }
