# LAGONA Express

LAGONA Express is a comprehensive multi-platform delivery system with hierarchical user roles and commission-based revenue sharing. The platform serves different stakeholders through web dashboards (management) and mobile apps (operations).

## Project Overview

LAGONA Express connects customers, merchants, riders, and management in a seamless delivery ecosystem:

- **Customers** can browse restaurants, place orders, and track deliveries
- **Merchants** can manage their menu, process orders, and track sales
- **Riders** can accept deliveries, track earnings, and manage their schedule
- **Management** roles (Admin, Business Hub, Loading Station) handle operations, territory management, and commission distribution

## Platform Structure

- **Mobile Apps:** Separate apps for Customers, Riders, and Merchants
- **Web Dashboards:** Admin, Shareholder, Business Hub, and Loading Station interfaces

## Key Features

- Role-based authentication and registration
- Hierarchical management structure (Admin → Business Hub → Loading Station → Riders)
- Commission-based revenue sharing (Business Hub: 50%, Loading Station: 20%, Rider: 18%)
- Code-based hierarchical connections (BHCODE → LSCODE → RCODE)
- Top-up bonus system for Business Hubs and Loading Stations
- Geographic territory management
- Real-time order tracking and notifications

## Getting Started

### Prerequisites

- Flutter SDK ^3.8.1
- Dart SDK ^3.0.0
- Android Studio / VS Code with Flutter extensions

### Installation

1. Clone the repository
   ```bash
   git clone https://github.com/your-username/lagona_app.git
   cd lagona_app
   ```

2. Install dependencies
   ```bash
   flutter pub get
   ```

3. Run the app
   ```bash
   flutter run
   ```

## Development Commands

```bash
# Run app (debug mode)
flutter run

# Run on specific platform
flutter run -d chrome          # Web
flutter run -d android         # Android
flutter run -d ios             # iOS

# Build for production
flutter build apk              # Android APK
flutter build web              # Web
```

## Documentation

For detailed information about the project, refer to these documentation files:

- [CLAUDE.md](CLAUDE.md) - Development guidance for Claude AI
- [DEVELOPMENT_PROGRESS.md](DEVELOPMENT_PROGRESS.md) - Current status and next steps
- [ROLES_AND_FEATURES.md](ROLES_AND_FEATURES.md) - Feature breakdown by role
- [SYSTEM_WORKFLOW.md](SYSTEM_WORKFLOW.md) - Operational workflow
- [PLATFORM_DISTRIBUTION.md](PLATFORM_DISTRIBUTION.md) - Platform architecture

## Project Structure

```
lib/
├── main.dart                  # App entry point with role routing
├── core/                      # Shared utilities, constants
├── models/                    # Data models for all roles
├── services/                  # External integrations
├── shared/                    # Common components
└── features/                  # Role-specific features
    ├── admin/                 # Web: Entity CRUD, system config
    ├── business_hub/          # Web: Territory management
    ├── loading_station/       # Web: Rider coordination
    ├── shareholder/           # Web: Financial reports
    ├── rider/                 # Mobile: Delivery operations
    ├── merchant/              # Mobile: Menu & order management
    └── customer/              # Mobile: Browse & order
```

## Current Status

The project currently has frontend mockups with a modern, clean design that matches popular food delivery apps. See [DEVELOPMENT_PROGRESS.md](DEVELOPMENT_PROGRESS.md) for detailed information about the current status and next steps.

## License

This project is proprietary and confidential.