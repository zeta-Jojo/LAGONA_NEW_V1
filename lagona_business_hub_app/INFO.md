# LAGONA COMPLETE SYSTEM DOCUMENTATION

## **SYSTEM OVERVIEW**

LAGONA is a comprehensive multi-platform delivery ecosystem with hierarchical user management and commission-based revenue sharing. The system consists of **7 distinct roles** across multiple Flutter applications and web dashboards.

### **Complete Role Architecture**
```
Admin (Web Dashboard Only)
├── Shareholder (Mobile) - Investment & dividend management
├── Business Hub (Mobile) - Municipality/City management
    ├── Loading Station (Mobile) - Area/Barangay logistics management
    │   └── Rider (Mobile) - Delivery personnel
    └── Merchant (Mobile) - Restaurant partners [INDEPENDENT BRANCH]
└── Customer (Mobile) - End users & delivery recipients
```

## **ROLE REGISTRATION FLOWS**

### **1. HIERARCHICAL SEQUENCE (Admin → Business Hub → Loading Station → Rider)**

#### **Business Hub Registration**
**Prerequisites:** Admin approval and system setup
**Territory Level:** Municipality/City with defined boundaries

1. **Territory Selection Process:**
   - Opens Google Maps view showing Philippine administrative boundaries
   - Selects municipality/city (e.g., "Cebu City, Cebu Province")
   - System validates territory availability
   - Defines coverage area with radius boundaries
   - Auto-generates BHCODE: "BH-CEBU-001"

2. **Business Registration:**
   - Upload business documents (DTI, Mayor's Permit, Business License)
   - Business profile setup with logo and contact information
   - GCash integration setup (number + QR code)
   - Commission rate configuration (50% standard rate)
   - Territory boundary confirmation

3. **Verification & Activation:**
   - Admin document verification and approval
   - Territory boundary validation
   - BHCODE activation and database registration
   - Access credentials generation

#### **Loading Station Registration**
**Prerequisites:** Active Business Hub in target territory
**Territory Level:** Barangay/Area within Business Hub boundaries

1. **Business Hub Connection:**
   - Enter Business Hub's BHCODE (e.g., "BH-CEBU-001")
   - System validates BHCODE and retrieves Business Hub territory
   - Map automatically zooms to Business Hub coverage area

2. **Territory Selection (Restricted):**
   - Can ONLY select from barangays within the Business Hub territory
   - Example: If Business Hub covers Cebu City (80 barangays available)
   - Select specific barangay (e.g., "Lahug")
   - System validates barangay is within Business Hub boundaries
   - Define loading station service area within barangay

3. **Registration Completion:**
   - Auto-fills: Municipality: "Cebu City", Barangay: "Lahug"
   - Upload loading station documents and permits
   - GCash integration setup
   - Commission rate: 20% of delivery fees
   - Auto-generates LSCODE: "LS-BH-CEBU-001-LAHUG-001"

#### **Rider Registration**
**Prerequisites:** Active Loading Station with available capacity
**Territory Level:** Inherits from Loading Station (cannot be changed)

1. **Loading Station Assignment:**
   - Enter Loading Station's LSCODE
   - System validates LSCODE and retrieves territory assignment
   - Territory is automatically assigned (rider cannot change location)

2. **Rider Verification:**
   - Upload rider documents (valid ID, driver's license)
   - Vehicle registration and insurance documents
   - Background check and verification process
   - Commission rate: 18% of delivery fees

3. **Activation:**
   - Auto-generates RCODE based on LSCODE hierarchy
   - Example: "R-LS-BH-CEBU-001-LAHUG-001-R001"
   - Territory operation limited to assigned barangay only

### **2. MERCHANT REGISTRATION FLOW (Independent Branch)**
**Prerequisites:** Active Business Hub in target municipality
**Territory Level:** Municipality/City (same as Business Hub, independent of Loading Stations)

#### **Territory Selection & Business Hub Connection**
1. **Available Territory Selection:**
   - System displays municipalities with active Business Hubs
   - Select municipality where Business Hub operates (e.g., "Cebu City")
   - System validates Business Hub presence and capacity
   - Define restaurant service area radius (typically 3-10km)

2. **Location Verification:**
   - Restaurant must be physically located within selected municipality
   - GPS coordinates captured and validated against Business Hub territory
   - Service area cannot exceed Business Hub boundaries
   - Multiple restaurant locations can be registered under same account

#### **Business Registration & Documentation**
1. **Restaurant Profile Setup:**
   - Restaurant name, cuisine type, and description
   - Upload high-quality restaurant photos and logo
   - Business hours and operating schedule
   - Delivery time estimates and minimum order amounts

2. **Legal Documentation:**
   - DTI Registration or SEC Certificate
   - Mayor's Business Permit for food establishment
   - DOH Sanitary Permit (Food Handler's License)
   - BIR Certificate of Registration
   - FDA License to Operate (if applicable)

3. **Menu & Inventory Management:**
   - Complete menu creation with photos
   - Pricing structure and category organization
   - Ingredient lists and allergen information
   - Inventory management system setup
   - Special dietary options (vegan, gluten-free, etc.)

#### **Payment & Commission Setup**
1. **GCash Integration:**
   - Verified GCash business account registration
   - QR code generation for payments
   - Auto-settlement configuration for daily payouts
   - Tax reporting and documentation setup

2. **Commission Structure:**
   - **Standard Commission:** Business Hub receives 50% of delivery fees
   - **Payment Processing:** Merchant receives 95% of food cost (5% platform fee)
   - **Delivery Fee Structure:** ₱65 base + ₱10/km (paid to delivery network)

#### **Verification & Activation**
1. **Multi-Level Approval:**
   - **Admin Verification:** Document authenticity and completeness
   - **Business Hub Approval:** Territory compliance and market fit assessment
   - **Health Department Integration:** Permit validation (future feature)

2. **MCODE Generation & Activation:**
   - Auto-generates MCODE: "M-CEBU-001" (tied to BHCODE territory)
   - Restaurant profile goes live on customer app
   - Order processing system activation
   - Rider assignment algorithm integration

### **3. CUSTOMER REGISTRATION FLOW (Minimal Requirements)**
**Territory Level:** Address-based with GPS coordinates (no territory restrictions)

#### **Basic Account Setup**
1. **Personal Information:**
   - Full name and phone number verification (OTP)
   - Email address (optional but recommended)
   - Profile photo (optional)
   - Emergency contact information

2. **Delivery Address Management:**
   - **Primary Address:** Home address with GPS coordinates
   - **Secondary Addresses:** Work, friends, family (up to 5 addresses)
   - **Address Labels:** Custom names for easy selection
   - **Delivery Instructions:** Gate codes, landmarks, special notes

#### **Payment Integration**
1. **GCash Setup:**
   - Link personal GCash account for seamless payments
   - QR code scanning capability for merchant payments
   - Payment history and receipt management
   - Auto-tip configuration for riders

2. **Order Preferences:**
   - Dietary restrictions and allergies
   - Favorite cuisines and restaurants
   - Default delivery time preferences
   - Order history and reorder functionality

### **4. SHAREHOLDER REGISTRATION FLOW (Admin-Created)**
**Territory Level:** System-wide access (no geographic restrictions)

#### **Admin-Initiated Setup**
1. **Shareholder Profile Creation:**
   - **Admin creates:** Shareholder profiles with ownership percentages
   - **Investment Details:** Capital contribution and equity share
   - **Legal Documentation:** Shareholder agreement and certificates
   - **Dividend Configuration:** Automatic or manual distribution settings

2. **Credentials & Access:**
   - **Mobile App Credentials:** Secure login generation and delivery
   - **Biometric Setup:** Fingerprint/face authentication for financial security
   - **Multi-Factor Authentication:** SMS + biometric for sensitive operations
   - **Access Levels:** Financial reports, dividend history, system analytics

#### **Financial Dashboard Access**
1. **Revenue Monitoring:**
   - Real-time revenue streams from all Business Hubs
   - Commission breakdown by territory and time period
   - Merchant partnership growth and performance metrics
   - Customer acquisition and retention analytics

2. **Dividend Management:**
   - Automatic dividend calculations based on ownership percentages
   - Quarterly/monthly distribution schedules
   - Tax documentation and reporting
   - Investment performance tracking

## **IMPLEMENTATION PRIORITY MATRIX**

### **Phase 1: Core Business Infrastructure (Weeks 1-2)**
**Can Be Developed in Parallel:**

1. ✅ **Business Hub App** (Currently 75% complete)
   - Complete territory management system
   - Merchant approval workflow
   - Commission tracking dashboard

2. 🎯 **Merchant App** (Can implement immediately - INDEPENDENT)
   - Territory selection within Business Hub areas
   - Menu and inventory management
   - Order processing and fulfillment
   - GCash payment integration

3. **Customer App** (Independent implementation)
   - Registration and address management
   - Restaurant browsing and ordering
   - Payment processing and order tracking
   - Rating and review system

### **Phase 2: Hierarchical Infrastructure (Weeks 3-4)**
**Depends on Business Hub Completion:**

4. **Loading Station App** (Requires completed Business Hub)
   - BHCODE validation and territory inheritance
   - Barangay-level area management
   - Rider management and assignment
   - Logistics optimization

5. **Rider App** (Requires Loading Station completion)
   - LSCODE validation and territory assignment
   - Order pickup and delivery workflow
   - GPS tracking and route optimization
   - Commission tracking

### **Phase 3: Administrative & Financial (Weeks 5-6)**
**Independent Implementation:**

6. **Shareholder App** (Can be developed anytime)
   - Financial dashboard and reporting
   - Dividend tracking and distribution
   - System analytics and performance metrics
   - Investment portfolio management

7. **Admin Web Dashboard** (System management)
   - User verification and approval workflows
   - System configuration and monitoring
   - Financial reporting and analytics
   - Territory and commission management

## **TERRITORY SELECTION REQUIREMENTS BY ROLE**

### **Administrative Boundaries Hierarchy**
```
Region (e.g., Central Visayas - Region VII)
└── Province (e.g., Cebu)
    └── Municipality/City (e.g., Cebu City)
        └── Barangay (e.g., Lahug)
            └── Zone/District (e.g., Zone 1)
```

### **Role-Specific Territory Requirements**

| Role | Territory Level | Selection Method | Restrictions | Code Generation |
|------|----------------|------------------|-------------|-----------------|
| **Admin** | System-wide | N/A - Full Access | None | N/A |
| **Shareholder** | System-wide | N/A - Full Access | None | N/A |
| **Business Hub** | Municipality/City | Google Maps boundaries | Available territories only | BHCODE |
| **Merchant** | Municipality/City | Within BH territory + radius | Must be in active BH area | MCODE |
| **Loading Station** | Barangay | Within BH boundaries | Barangays in assigned BH only | LSCODE |
| **Rider** | Inherited | From Loading Station | Cannot change territory | RCODE |
| **Customer** | Address-based | GPS coordinates | None - delivers anywhere | None |

## **COMMISSION FLOW & CROSS-ROLE INTERACTIONS**

### **Delivery Fee Structure**
- **Base Fee:** ₱65.00
- **Distance Fee:** ₱10.00 per kilometer
- **Total Delivery Fee Example:** ₱65 + (3km × ₱10) = ₱95.00

### **Commission Distribution (Per Delivery)**
| Role | Percentage | Amount (₱95 delivery) | Payment Method |
|------|-----------|----------------------|----------------|
| **Business Hub** | 50% | ₱47.50 | Real-time GCash |
| **Loading Station** | 20% | ₱19.00 | Real-time GCash |
| **Rider** | 18% | ₱17.10 | Real-time GCash |
| **Platform/Admin** | 12% | ₱11.40 | System retention |

### **Merchant Revenue Model**
- **Food Cost:** 95% to Merchant (5% platform fee)
- **Delivery Fee:** Distributed through hierarchy (Merchant pays ₱0)
- **Example Order:** ₱500 food + ₱95 delivery = Merchant receives ₱475

### **Top-Up Bonus System**
**Business Hub Top-Up Bonuses:**
- Personal wallet top-up: +50% bonus
- Example: ₱1,000 top-up = ₱1,500 total balance

**Loading Station Top-Up Bonuses:**
- Personal wallet top-up: +20-30% bonus
- Example: ₱1,000 top-up = ₱1,200-1,300 total balance

### **Cross-Role Interaction Patterns**

#### **Order Processing Flow**
1. **Customer** places order with **Merchant**
2. **Merchant** confirms order and preparation time
3. System assigns **Rider** through **Loading Station** algorithm
4. **Rider** picks up from **Merchant** and delivers to **Customer**
5. Automatic commission distribution to **Business Hub → Loading Station → Rider**

#### **Territory Management Flow**
1. **Admin** approves **Business Hub** territory applications
2. **Business Hub** manages **Merchant** approvals within territory
3. **Business Hub** oversees **Loading Station** area assignments
4. **Loading Station** manages **Rider** assignments and logistics
5. **Customers** order from **Merchants** regardless of hierarchy

#### **Financial Flow**
1. **Customer** payment collected through platform
2. **Merchant** receives 95% of food cost immediately
3. Delivery fee distributed: 50% → 20% → 18% → 12% (Platform)
4. **Shareholders** receive dividends from platform revenue
5. **Top-up bonuses** distributed from platform revenue pool

## **DATABASE SCHEMA IMPLICATIONS**

### **Territory Management Tables**
```sql
-- Business Hub Territory Management
business_hubs:
  - id, bhcode, municipality, province, region
  - territory_boundaries (polygon), max_merchants
  - active_merchants_count, commission_rate
  - created_at, approved_at, status

-- Merchant Registration (Independent)
merchants:
  - id, mcode, business_hub_id (foreign key)
  - restaurant_name, municipality, gps_coordinates
  - service_radius_km, cuisine_type, operating_hours
  - commission_rate, status, approved_at

-- Loading Station Hierarchy
loading_stations:
  - id, lscode, business_hub_id (foreign key)
  - barangay, zone, service_area_boundaries
  - max_riders, active_riders_count
  - commission_rate, created_at, status

-- Rider Assignment
riders:
  - id, rcode, loading_station_id (foreign key)
  - territory_inherited, vehicle_type, max_deliveries_per_day
  - commission_rate, status, verified_at
```

### **Cross-Role Relationship Tables**
```sql
-- Order Processing
orders:
  - id, customer_id, merchant_id, rider_id
  - loading_station_id, business_hub_id
  - delivery_fee, food_cost, total_amount
  - commission_business_hub, commission_loading_station, commission_rider

-- Commission Tracking
commission_transactions:
  - id, order_id, role_type, user_id
  - commission_amount, transaction_timestamp
  - gcash_transaction_id, status
```

## **TECHNICAL IMPLEMENTATION NOTES**

### **Google Maps API Requirements**
- **Places API:** Municipality and barangay boundary data
- **Geocoding API:** Address validation and GPS coordinate conversion
- **Maps JavaScript API:** Interactive territory selection
- **Administrative Areas:** Full Philippine geographic hierarchy

### **Payment Integration**
- **GCash Business API:** Multi-merchant payment processing
- **Real-time Settlements:** Automatic commission distribution
- **QR Code Generation:** Dynamic payment QR codes
- **Transaction Logging:** Complete audit trail for all payments

### **Mobile App Architecture**
- **Flutter Multi-Platform:** iOS and Android support
- **Riverpod State Management:** Consistent across all apps
- **Firebase Integration:** Push notifications and analytics
- **Biometric Authentication:** Fingerprint and face recognition

### **Security Considerations**
- **Role-Based Access Control:** Hierarchical permissions system
- **Document Verification:** OCR and manual validation workflows
- **Financial Security:** Multi-factor authentication for transactions
- **Data Protection:** GDPR-compliant user data handling

---

## **DEVELOPMENT ROADMAP SUMMARY**

**IMMEDIATE PRIORITY (Can Start Now):**
1. Complete Business Hub app territory selection and merchant approval workflows
2. **Develop Merchant app independently** - no dependency on Loading Station completion
3. Build Customer app for end-to-end order testing

**SECONDARY PRIORITY (After Business Hub completion):**
4. Loading Station app with barangay-level management
5. Rider app with territory inheritance and delivery workflows

**FINAL PHASE (Independent timing):**
6. Shareholder financial dashboard
7. Admin web dashboard enhancement

**Key Insight:** The Merchant app architecture allows for immediate development without waiting for Loading Station implementation, significantly accelerating the overall development timeline and enabling faster market entry.