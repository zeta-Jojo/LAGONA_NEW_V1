LAGONA Merchant App - Complete Implementation Plan
    
    System Hierarchy Overview
    
    Role Hierarchy Analysis
    
    Admin (Web Dashboard)
    ├── Business Hub (50% commission) - Municipality/City Management
    │   ├── Loading Station (20% commission) - Barangay/Area Management        
    │   │   └── Rider (18% commission) - Delivery Personnel
    │   └── **MERCHANT (Independent Branch)** - Restaurant Partners
    └── Customer - End Users

    Merchant Registration Flow

    1. Territory Selection: Choose municipality with active Business Hub       
    2. Business Hub Connection: Automatic link to BHCODE territory
    3. Document Upload: DTI, Mayor's Permit, DOH Sanitary, BIR Certificate     
    4. Menu Setup: Complete menu with photos, pricing, categories
    5. GCash Integration: Business account for payments
    6. Approval Process: Admin + Business Hub verification

    Merchant App Architecture

    Screen Hierarchy & Features

    MERCHANT APP STRUCTURE
    ├── Authentication Module
    │   ├── Splash Screen (Check auth status)
    │   ├── Onboarding (First-time users)
    │   ├── Login Screen
    │   ├── Register Screen (Multi-step)
    │   └── Forgot Password
    │
    ├── Registration Flow (New Merchants)
    │   ├── Step 1: Territory Selection
    │   │   └── Google Maps with Business Hub territories
    │   ├── Step 2: Business Information
    │   │   ├── Restaurant name, type, description
    │   │   └── Operating hours, delivery radius
    │   ├── Step 3: Document Upload
    │   │   ├── DTI/SEC Certificate
    │   │   ├── Mayor's Business Permit
    │   │   ├── DOH Sanitary Permit
    │   │   └── BIR Registration
    │   ├── Step 4: Location Setup
    │   │   ├── GPS coordinates capture
    │   │   └── Service area definition
    │   └── Step 5: Payment Integration
    │       └── GCash business account setup
    │
    ├── Main Dashboard (Bottom Navigation)
    │   ├── Home Tab
    │   │   ├── Today's Summary Card
    │   │   ├── Active Orders Counter
    │   │   ├── Quick Actions Grid
    │   │   └── Revenue Overview
    │   │
    │   ├── Orders Tab
    │   │   ├── New Orders (Accept/Reject)
    │   │   ├── Preparing Orders
    │   │   ├── Ready for Pickup
    │   │   ├── Completed Orders
    │   │   └── Order History
    │   │
    │   ├── Menu Tab
    │   │   ├── Categories Management
    │   │   ├── Items List/Grid View
    │   │   ├── Add/Edit Item
    │   │   ├── Availability Toggle
    │   │   └── Special Offers
    │   │
    │   ├── Analytics Tab
    │   │   ├── Sales Charts
    │   │   ├── Popular Items
    │   │   ├── Customer Insights
    │   │   ├── Peak Hours Analysis
    │   │   └── Commission Reports
    │   │
    │   └── Profile Tab
    │       ├── Business Information
    │       ├── Operating Hours
    │       ├── Documents Management
    │       ├── Bank/GCash Settings
    │       └── Support & Help
    │
    ├── Order Management Features
    │   ├── Real-time Order Notifications
    │   ├── Order Status Updates
    │   ├── Preparation Time Setting
    │   ├── Rider Assignment View
    │   └── Customer Communication
    │
    ├── Menu Management Features
    │   ├── Category CRUD Operations
    │   ├── Item Management
    │   │   ├── Photos Upload
    │   │   ├── Pricing & Variations
    │   │   ├── Ingredients/Allergens
    │   │   └── Stock Management
    │   ├── Bulk Operations
    │   └── Menu Scheduling
    │
    └── Financial Features
        ├── Daily Revenue Tracking
        ├── Commission Calculations
        ├── Settlement Reports
        └── Withdrawal Management

    Database Schema Requirements

    Existing Tables (To Use)

    - users - Merchant user accounts
    - merchants - Business profiles
    - orders - Order management
    - business_hubs - Territory connections

    New Tables Needed

    -- Menu Categories
    merchant_categories:
      - id, merchant_id, name, description
      - display_order, is_active, icon_url

    -- Menu Items
    merchant_items:
      - id, merchant_id, category_id, name
      - description, price, photos[],
      - ingredients[], allergens[]
      - preparation_time, is_available
      - variations[], nutritional_info

    -- Item Variations
    item_variations:
      - id, item_id, name, price_adjustment
      - options[], is_required

    -- Operating Hours
    merchant_operating_hours:
      - id, merchant_id, day_of_week
      - open_time, close_time, is_closed

    -- Merchant Documents
    merchant_documents:
      - id, merchant_id, document_type
      - file_url, upload_date, expiry_date
      - verification_status

    -- Order Items
    order_items:
      - id, order_id, item_id
      - quantity, unit_price, variations
      - special_instructions

    -- Merchant Analytics
    merchant_analytics:
      - id, merchant_id, date
      - total_orders, total_revenue
      - average_preparation_time
      - customer_ratings

    Implementation Steps

    Phase 1: Core Infrastructure (Days 1-3)

    1. Copy Business Hub Structure
      - Clone entire core/ directory (theme, utils, providers)
      - Copy shared/widgets/ for UI components
      - Adapt services/ for merchant-specific APIs
      - Update app name and branding
    2. Authentication Flow
      - Adapt login/register screens for merchants
      - Remove BHCODE generation logic
      - Add MCODE generation system
      - Implement merchant role validation
    3. Territory Selection
      - Modify territory picker to show only Business Hub areas
      - Implement service radius definition
      - Add restaurant location validation

    Phase 2: Registration System (Days 4-6)

    1. Multi-step Registration
      - Business information form
      - Document upload system
      - Location services integration
      - Payment setup wizard
    2. Document Management
      - Camera/gallery integration
      - File upload to Supabase Storage
      - Document type validation
      - Expiry tracking system

    Phase 3: Core Features (Days 7-10)

    1. Dashboard Implementation
      - Revenue tracking widgets
      - Order status cards
      - Quick action buttons
      - Real-time statistics
    2. Order Management
      - WebSocket for real-time orders
      - Status update workflow
      - Preparation time management
      - Rider tracking integration
    3. Menu Management
      - Category CRUD
      - Item management with photos
      - Variation system
      - Availability toggles

    Phase 4: Advanced Features (Days 11-14)

    1. Analytics Dashboard
      - Sales charts (daily/weekly/monthly)
      - Popular items ranking
      - Customer behavior insights
      - Commission tracking
    2. Financial Management
      - Daily settlement reports
      - Commission calculations
      - GCash integration
      - Withdrawal requests

    Phase 5: Testing & Polish (Days 15-17)

    1. Integration Testing
      - Order flow testing
      - Payment processing
      - Commission distribution
      - Real-time updates
    2. UI/UX Polish
      - Loading states
      - Error handling
      - Offline mode
      - Performance optimization

    Key Differentiators from Business Hub

    Merchant-Specific Features

    - Menu Management System - Complete CRUD for categories/items
    - Order Processing Workflow - Accept/reject/prepare states
    - Kitchen Display System - Optimized for restaurant operations
    - Inventory Tracking - Stock management per item
    - Customer Reviews - Rating and feedback system
    - Promotional Tools - Discounts and special offers

    UI/UX Adaptations

    - Restaurant-focused dashboard layout
    - Order-centric navigation
    - Kitchen-friendly interface
    - Quick action buttons for common tasks
    - Real-time order notifications

    Business Logic Changes

    - No hierarchical registration (no LSCODE/RCODE)
    - Direct Business Hub connection via territory
    - Merchant-specific commission (5% platform fee)
    - Restaurant operating hours management
    - Delivery radius configuration

    Technical Implementation Details

    State Management

    // Merchant-specific providers
    merchantProfileProvider
    orderManagementProvider
    menuManagementProvider
    analyticsProvider
    financialProvider

    Service Layer

    // Merchant services
    MerchantAuthService
    OrderService
    MenuService
    DocumentService
    AnalyticsService
    PaymentService

    Real-time Features

    - Order notifications via Supabase Realtime
    - Status updates broadcast
    - Rider location tracking
    - Customer chat integration

    Development Timeline

    - Week 1: Core infrastructure & authentication
    - Week 2: Registration & menu management
    - Week 3: Order processing & analytics
    - Total: 3 weeks for MVP

    Next Steps

