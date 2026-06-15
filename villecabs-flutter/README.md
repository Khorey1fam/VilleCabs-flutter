# VilleCabs — Flutter App
Manchester, Jamaica's local ride-hailing platform.

## Project structure
```
lib/
  main.dart                         # App entry, MaterialApp routes
  utils/
    fare_calculator.dart            # Fare formula, J$ rates, Haversine
  models/
    booking_model.dart              # BookingModel, LocationPoint, BookingStatus
    driver_model.dart               # DriverModel, DriverStatus
  services/
    firestore_service.dart          # All Firestore + Storage operations
  screens/
    auth/                           # SplashScreen, RoleSelectScreen, OTP
    customer/
      book_ride_screen.dart         # Google Map pin + vehicle select + booking
      live_ride_screen.dart         # Real-time driver tracking
      ride_history_screen.dart
    driver/
      driver_signup_screen.dart     # TRN, DOB, image_picker doc uploads
      driver_pending_screen.dart
      driver_dashboard_screen.dart  # Streaming available bookings
      active_ride_screen.dart
    admin/
      admin_dashboard_screen.dart   # Approve/reject + live ride table
  widgets/
    shared/                         # VilleButton, FareCard, LocationRow
    customer/                       # VehicleCard
    driver/                         # RideRequestCard, UploadTile
```

## Setup
1. Install Flutter SDK (flutter.dev)
2. `flutter pub get`
3. Add your `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) to the app folders
4. Enable Google Maps:
   - Android: add API key to `android/app/src/main/AndroidManifest.xml`
   - iOS: add to `ios/Runner/AppDelegate.swift`
5. Enable Firebase Auth (Email + Google), Firestore, Storage
6. `flutter run`

## Fare formula
```
fare = (baseFare + distanceKm × perKmRate + waitMin × perMinRate) × surge
driverEarnings = fare × 0.85   // 15% platform fee
```

| Vehicle    | Base (J$) | Per km (J$) | Per min wait (J$) |
|------------|-----------|-------------|-------------------|
| VilleRide  | 300       | 55          | 10                |
| VilleXL    | 400       | 98          | 15                |
| VilleMoto  | 200       | 37          | 8                 |

## Real-time flow
1. Customer creates booking → Firestore `bookings/{id}` status: "searching"
2. Approved drivers receive it via `watchAvailableBookings()` Stream
3. Driver accepts → status: "active", `driverId` saved
4. Customer's LiveRideScreen rebuilds via `watchBooking()` Stream
