# Cantine Universitaire - Flutter/Firebase Project Plan

## Tech Stack
- **Frontend**: Flutter 3.x with Dart
- **State Management**: Riverpod 2.x
- **Backend**: Firebase (Firestore, Realtime Database, Auth, Cloud Messaging)
- **UI**: Material Design 3
- **Payment**: Baridimob/CCP Mock System

---

## 1. Project Architecture

### Folder Structure
```
lib/
├── main.dart
├── app/
│   ├── app.dart                    # MaterialApp with routing
│   ├── routes.dart                 # Route definitions
│   └── theme.dart                  # MD3 theme configuration
├── core/
│   ├── constants/
│   │   ├── app_colors.dart         # Color palette
│   │   ├── app_strings.dart        # Text constants
│   │   ├── firebase_collections.dart
│   │   └── api_constants.dart
│   ├── utils/
│   │   ├── validators.dart         # Form validation
│   │   ├── formatters.dart         # Date/price formatting
│   │   └── qr_generator.dart       # QR code generation
│   └── extensions/
│       └── context_extensions.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── models/user_model.dart
│   │   │   └── repositories/auth_repository.dart
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   ├── login_screen.dart
│   │   │   │   └── register_screen.dart
│   │   │   └── providers/auth_providers.dart
│   │   └── providers/
│   │       └── auth_state_provider.dart
│   ├── crowd_level/
│   │   ├── data/
│   │   │   ├── models/crowd_model.dart
│   │   │   └── repositories/crowd_repository.dart
│   │   └── presentation/
│   │       ├── screens/crowd_screen.dart
│   │       ├── widgets/crowd_indicator.dart
│   │       └── providers/crowd_providers.dart
│   ├── menu/
│   │   ├── data/
│   │   │   ├── models/menu_model.dart
│   │   │   └── repositories/menu_repository.dart
│   │   └── presentation/
│   │       ├── screens/menu_screen.dart
│   │       ├── widgets/menu_card.dart
│   │       └── providers/menu_providers.dart
│   ├── pre_order/
│   │   ├── data/
│   │   │   ├── models/order_model.dart
│   │   │   └── repositories/order_repository.dart
│   │   └── presentation/
│   │       ├── screens/order_screen.dart
│   │       ├── screens/order_history_screen.dart
│   │       ├── widgets/qr_ticket.dart
│   │       └── providers/order_providers.dart
│   ├── payment/
│   │   ├── data/
│   │   │   ├── models/transaction_model.dart
│   │   │   └── repositories/payment_repository.dart
│   │   └── presentation/
│   │       ├── screens/checkout_screen.dart
│   │       ├── screens/payment_success_screen.dart
│   │       ├── widgets/payment_method_selector.dart
│   │       └── providers/payment_providers.dart
│   └── home/
│       └── presentation/
│           ├── screens/home_screen.dart
│           └── widgets/quick_action_card.dart
├── shared/
│   ├── widgets/
│   │   ├── app_button.dart
│   │   ├── app_text_field.dart
│   │   ├── loading_overlay.dart
│   │   └── error_widget.dart
│   └── services/
│       ├── firebase_service.dart
│       └── notification_service.dart
└── config/
    └── firebase_options.dart
```

---

## 2. Firebase Backend Structure

### Firestore Collections

```
users/
├── {userId}/
│   ├── uid: string
│   ├── email: string
│   ├── displayName: string
│   ├── university: string
│   ├── studentId: string
│   ├── walletBalance: number
│   ├── createdAt: timestamp
│   └── fcmToken: string

canteens/
├── {canteenId}/
│   ├── name: string
│   ├── location: string
│   ├── maxCapacity: number
│   ├── currentOccupancy: number
│   ├── status: "open" | "closed" | "peak_hours"
│   └── operatingHours: map

menus/
├── {menuId}/
│   ├── canteenId: string
│   ├── name: string
│   ├── description: string
│   ├── price: number
│   ├── imageUrl: string
│   ├── category: "breakfast" | "lunch" | "dinner"
│   ├── dietaryTags: ["vegetarian", "vegan", "halal", "high-protein"]
│   ├── allergens: ["gluten", "dairy", "nuts"]
│   ├── isAvailable: boolean
│   ├── rating: number
│   ├── totalRatings: number
│   ├── availableDate: timestamp
│   └── createdAt: timestamp

orders/
├── {orderId}/
│   ├── userId: string
│   ├── canteenId: string
│   ├── menuId: string
│   ├── status: "pending" | "paid" | "ready" | "picked_up" | "cancelled"
│   ├── totalAmount: number
│   ├── paymentMethod: "baridimob" | "ccp" | "wallet"
│   ├── qrCode: string
│   ├── scheduledPickupTime: timestamp
│   ├── createdAt: timestamp
│   └── transactionId: string

transactions/
├── {transactionId}/
│   ├── userId: string
│   ├── orderId: string
│   ├── amount: number
│   ├── method: "baridimob" | "ccp" | "wallet"
│   ├── status: "pending" | "success" | "failed"
│   ├── mockRipNumber: string
│   ├── createdAt: timestamp
│   └── completedAt: timestamp

ratings/
├── {ratingId}/
│   ├── userId: string
│   ├── menuId: string
│   ├── orderId: string
│   ├── score: number (1-5)
│   ├── comment: string
│   └── createdAt: timestamp

crowd_reports/
├── {reportId}/
│   ├── userId: string
│   ├── canteenId: string
│   ├── waitTimeMinutes: number
│   ├── level: "empty" | "low" | "medium" | "high" | "packed"
│   ├── timestamp: timestamp
│   └── expiresAt: timestamp
```

### Realtime Database (for live crowd levels)

```json
{
  "crowdLevels": {
    "canteen_1": {
      "currentCount": 45,
      "maxCapacity": 100,
      "lastUpdated": "timestamp",
      "status": "medium",
      "recentReports": [
        {
          "level": "medium",
          "userId": "user123",
          "timestamp": "timestamp"
        }
      ]
    }
  }
}
```

---

## 3. Authentication Flow

### Firebase Auth + Email

1. **Registration**:
   - Email + password + display name + student ID + university
   - Firebase creates auth user
   - Cloud Function creates Firestore user document
   - Send email verification
   - Store FCM token for push notifications

2. **Login**:
   - Email + password authentication
   - Check email verification status
   - Update FCM token
   - Navigate to home screen

3. **Password Reset**:
   - Firebase built-in password reset flow

4. **Logout**:
   - Clear FCM token
   - Sign out from Firebase

---

## 4. Real-Time Crowd Levels

### Implementation

1. **Firebase Realtime Database** for live updates:
   - `/crowdLevels/{canteenId}/currentCount` - Real-time counter
   - `/crowdLevels/{canteenId}/status` - Computed status

2. **Crowd Status Logic**:
   ```
   0-20%: "Empty" (Green)
   21-50%: "Low" (Yellow-Green)
   51-75%: "Medium" (Yellow)
   76-90%: "High" (Orange)
   91-100%: "Packed" (Red)
   ```

3. **User Reports**:
   - "Report Crowd" button with quick status selection
   - Reports expire after 30 minutes
   - Multiple reports weighted by recency

4. **Visual Display**:
   - Animated progress bar with gradient
   - Color-coded status indicator
   - Live updating every 5 seconds via streams

---

## 5. Digital Menu System

### Menu Display Features

1. **Menu Cards**:
   - Food image
   - Name and description
   - Price in DZD
   - Dietary tags (colored chips)
   - Allergen warnings (icons)
   - Current rating (stars)
   - "Order Now" button

2. **Filtering**:
   - By category (breakfast/lunch/dinner)
   - By dietary preference
   - By price range
   - By rating

3. **Rating System**:
   - 1-5 star rating with review
   - Average displayed on menu card
   - User's past ratings shown

---

## 6. Pre-Order System

### Order Flow

1. **Browse Menu** → Select meal
2. **Choose Pickup Time** → Select available slot
3. **Payment** → Baridimob/CCP Mock or Wallet
4. **QR Generation** → Unique QR code created
5. **Pickup** → Scan QR at express line

### QR Code Structure
```
ORDER_ID: {orderId}
USER_ID: {userId}
MEAL: {menuName}
TIME: {pickupTime}
CODE: {unique6DigitCode}
```

---

## 7. Payment Mock System

### Baridimob/CCP Mock

1. **Checkout Screen**:
   - Order summary
   - Payment method selection
   - "Baridimob Transfer" or "CCP Check" options

2. **Mock Payment Flow**:
   - Display fake RIP/CC number
   - Simulate OTP input (accepts any 6-digit code)
   - Loading animation (2-3 seconds)
   - Success animation with confetti
   - Generate transaction ID

3. **Wallet System**:
   - Students can "top up" wallet (mock)
   - Deduct from wallet on order
   - Transaction history

---

## 8. Push Notifications

### Firebase Cloud Messaging (FCM)

1. **Topics**:
   - `canteen_{canteenId}` - Crowd level alerts
   - `user_{userId}` - Personal notifications
   - `menu_updates` - New menu announcements

2. **Notification Types**:
   - Crowd level alerts (when canteen is empty)
   - Menu updates (daily menu available)
   - Order status (ready for pickup)
   - Payment confirmations

---

## 9. Implementation Phases

### Phase 1: Foundation (Week 1)
- [ ] Flutter project setup with folder structure
- [ ] Firebase configuration and initialization
- [ ] Theme and design system
- [ ] Authentication (login/register)

### Phase 2: Core Features (Week 2-3)
- [ ] Home screen with navigation
- [ ] Real-time crowd level display
- [ ] Menu browsing and filtering
- [ ] Pre-order system

### Phase 3: Payment & QR (Week 3-4)
- [ ] Payment mock system
- [ ] QR code generation
- [ ] Order history
- [ ] Wallet system

### Phase 4: Polish (Week 4-5)
- [ ] Push notifications
- [ ] Rating system
- [ ] Admin panel (basic)
- [ ] Error handling and loading states

### Phase 5: Testing & Deployment (Week 5-6)
- [ ] Unit tests
- [ ] Widget tests
- [ ] Integration tests
- [ ] App store preparation

---

## 10. Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  # State Management
  flutter_riverpod: ^2.4.9
  riverpod_annotation: ^2.3.3
  
  # Firebase
  firebase_core: ^2.24.2
  firebase_auth: ^4.16.0
  cloud_firestore: ^4.14.0
  firebase_database: ^10.4.0
  firebase_messaging: ^14.7.10
  firebase_storage: ^11.6.0
  
  # UI
  google_fonts: ^6.1.0
  flutter_animate: ^4.3.0
  shimmer: ^3.0.0
  cached_network_image: ^3.3.1
  flutter_svg: ^2.0.9
  
  # Utilities
  qr_flutter: ^4.1.0
  image_picker: ^1.0.7
  intl: ^0.19.0
  uuid: ^4.2.2
  flutter_local_notifications: ^17.0.0
  
  # Payment UI
  confetti: ^0.7.0
  lottie: ^2.7.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.1
  build_runner: ^2.4.7
  riverpod_generator: ^2.3.9
  json_serializable: ^6.7.1
  mockito: ^5.4.4
```

---

## 11. Key Features Summary

| Feature | Implementation | Priority |
|---------|---------------|----------|
| Real-time Crowd Levels | Firebase RTDB + Crowdsourced Reports | P0 |
| Digital Menu | Firestore + Admin Panel | P0 |
| Pre-Order System | Firestore + QR Generation | P0 |
| Payment Mock | Simulated Baridimob/CCP | P0 |
| Push Notifications | FCM Topics | P1 |
| Rating System | Firestore + Aggregation | P1 |
| Wallet System | Firestore Transactions | P1 |
| Express Line QR | Flutter QR + Scanner | P0 |

---

## 12. Color Palette (Material Design 3)

```dart
// Primary - University Green
static const primaryLight = Color(0xFF4CAF50);
static const primaryDark = Color(0xFF2E7D32);

// Crowd Status Colors
static const crowdEmpty = Color(0xFF4CAF50);    // Green
static const crowdLow = Color(0xFF8BC34A);      // Light Green
static const crowdMedium = Color(0xFFFFC107);   // Yellow
static const crowdHigh = Color(0xFFFF9800);      // Orange
static const crowdPacked = Color(0xFFF44336);    // Red

// Payment Colors
static const paymentSuccess = Color(0xFF4CAF50);
static const paymentPending = Color(0xFFFFC107);
static const paymentFailed = Color(0xFFF44336);
```
