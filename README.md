# Empire Sports Mobile App

A Flutter mobile application for Empire Sports - a sports e-commerce platform with Firebase backend integration.

## Features

✨ **Implemented Pages:**

- 🔐 **Login & Sign Up** - Email/password and Google authentication
- 🏠 **Homepage** - Featured products grid with hero section
- 📱 **Product Details** - Image gallery, size selector, quantity controls
- 🛒 **Cart** - Add/remove items, quantity management, checkout

## UI/UX Highlights

🎨 **Design System:**

- Matches Next.js theme with primary green (#C6FF00) and dark backgrounds
- Uses Poppins for body text and Syne for headings
- Consistent color palette with gray scales

✨ **Animations:**

- **FadeIn/FadeInDown/FadeInUp** - Entry animations for all pages
- **Slide animations** - Cart item removal with smooth transitions
- **Image gallery** - Swipeable product images with dot indicators
- **Button interactions** - Hover effects and loading states
- **Quantity controls** - Animated increment/decrement buttons

## Tech Stack

- **Flutter** - Cross-platform mobile framework
- **Firebase Auth** - User authentication
- **Cloud Firestore** - NoSQL database for products and cart
- **Google Sign-In** - OAuth integration
- **Cached Network Image** - Optimized image loading
- **Animate Do** - Pre-built animation widgets

## Getting Started

1. Clone the repository:
   ```sh
   git clone https://github.com/yourusername/empire-sports-mobile-app.git
   ```
2. Install dependencies:
   ```sh
   flutter pub get
   ```
3. Add your Firebase configuration files:
   - Place your `google-services.json` in `android/app/`
   - Generate and add `firebase_options.dart` in `lib/`
4. Run the app:
   ```sh
   flutter run
   ```
