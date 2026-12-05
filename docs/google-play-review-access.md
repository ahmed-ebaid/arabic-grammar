# Google Play reviewer access (Android)

For app versions submitted to Google Play review, the reviewer can unlock
subscription and lesson-sequence restrictions without an account or Billing
transaction:

1. Open **More → About**.
2. Tap the displayed app version seven times within five seconds.
3. Return to Lessons. Plus levels and lessons are unlocked, including lessons
   normally gated by earlier mastery.

The access is stored on the device and does not expire. It is Android-only,
does not create a purchase or RevenueCat entitlement, and remains available
after restarting the app. Include the steps above in Play Console's **Sign-in
details** for the exact build submitted for review.

This hidden gesture is a reviewer convenience, not an authentication or
security boundary: anyone who discovers it can enable local access on Android.
It affects only on-device access gates; it does not change subscription state.
