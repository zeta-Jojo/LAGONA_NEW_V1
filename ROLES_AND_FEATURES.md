# **🔧 COMPLETE PLATFORM FEATURES BY ROLE**

This document provides a comprehensive breakdown of all features and capabilities for each role in the LAGONA multi-platform delivery system.

## **🛡️ ADMIN FEATURES**

### **📋 Entity Management**
| Entity | Actions | Details |
|--------|---------|---------|
| **Business Hubs** | Create • Edit • Delete | Municipality/City level managers |
| **Loading Stations** | Create • Edit • Delete | Area managers under Business Hubs |
| **Shareholders** | Create • Edit • Delete | Platform investors/stakeholders |
| **Merchants** | Approve • Reject • View | Business partners registration |
| **Riders** | Approve • Reject • View | Delivery personnel registration |

### **⚙️ System Parameters**
| Parameter | Initial Rate | Type |
|-----------|-------------|------|
| **Business Hub Commission** | 50% | Dynamic |
| **Rider Commission** | 18% | Dynamic |
| **Loading Station Commission** | 20% | Dynamic |
| **Delivery Base Rate** | 65 | Dynamic |
| **Per Kilometer Rate** | 10 | Dynamic |
| **Shareholder Shares** | Admin Declared | Dynamic |

### **✅ User Controls**
- **Registration Approval** - Merchant • Rider applications
- **Sanctions** - Suspend • Terminate accounts
- **Access Management** - Platform-wide control

---

## **💰 SHAREHOLDER FEATURES** *(Mobile App)*

### **📱 Mobile Financial Dashboard**
- **Monthly Cashflow View** - Revenue tracking and analysis on mobile
- **Touch-Friendly Charts/Graphs** - Visual performance metrics optimized for mobile
- **Mobile Remittance System** - Dividend collection with mobile banking integration
- **Push Notifications** - Real-time profit sharing updates
- **Offline Report Viewing** - Access financial data without internet

### **🔐 Mobile Security & Access**
- **Biometric Login** - Fingerprint/face authentication for secure access
- **Share Allocation Tracking** - View admin-set ownership percentages
- **Downloadable Financial Reports** - PDF reports for offline viewing
- **Real-time Notifications** - Instant updates on dividend payments

---

## **🏢 BUSINESS HUB FEATURES** *(Mobile App - Per Municipality/City)*

### **📱 Mobile Top-up System**
- **50% Bonus Top-up** - Dynamic rate (Load 5000 → Get 7500) via mobile
- **Instant Loading Station Funding** - Real-time fund transfers to subordinate stations
- **Mobile Payment Integration** - GCash and mobile banking support
- **Push Notifications** - Instant alerts for low balances and top-up requests

### **🏪 Mobile Merchant Management**
- **Real-time Merchant Monitoring** - View all merchants within assigned municipality
- **Mobile Merchant Verification** - On-the-go business assistance and document scanning
- **Live Revenue Tracking** - Real-time commission monitoring from merchant transactions
- **GPS-based Territory Management** - Location-based merchant oversight

### **🚉 Mobile Loading Station Control**
| Feature | Mobile Capabilities |
|---------|--------------------|
| **Create/Edit/Delete** | Manage loading stations with GPS location verification |
| **Commission Setting** | Dynamic adjustment via mobile interface (20% initial) |
| **BHCODE Management** | QR code generation and sharing for station connections |
| **Geographic Control** | GPS-based municipality/city boundary management |
| **Real-time Monitoring** | Live status updates from all loading stations |

---

## **📍 LOADING STATION FEATURES** *(Mobile App - Area Manager)*

### **📱 Mobile Top-up Management**
- **20%-30% Bonus Top-up** - Variable rate set by Business Hub via mobile
- **Instant Rider Top-up** - Real-time processing (Load 1000 → Get 1200-1300)
- **Mobile Payment Processing** - GCash integration for seamless transactions
- **Commission Tracking** - Real-time 20% commission monitoring
- **Push Notifications** - Instant alerts for rider top-up requests

### **🚴 Mobile Rider Management**
| Feature | Mobile Capabilities |
|---------|--------------------|
| **LSCODE Management** | QR code generation and sharing for rider registration |
| **Mobile Rider Onboarding** | Document scanning and instant verification |
| **Real-time Priority Assignment** | Live merchant-rider priority management |
| **GPS-based Rider Tracking** | Real-time location monitoring of assigned riders |
| **Instant Communication** | Direct messaging with riders and emergency support |

---

## **🚴 RIDER FEATURES**

### **📱 In-App Registration**
- **Loading Station Code** - Use LSCODE during signup
- **Rider Code** - Unique identifier (RCODE)
- **Station Assignment** - Connected to specific loading station

### **💰 Financial Operations**
- **Top-up Requests** - From assigned loading station only
- **Commission Earning** - 18% from completed deliveries
- **Priority Status** - Merchant-specific priority assignments

### **🚚 Delivery Services**
- **Order Assignment** - Based on merchant priority settings
- **Delivery Tracking** - Real-time location and status
- **Payment Collection** - Handle customer payments

---

## **🏪 MERCHANT FEATURES**

### **📋 Registration Requirements**
| Document | Purpose |
|----------|---------|
| **DTI/Mayor's Permit** | Business license verification |
| **Business Logo** | Brand identity |
| **GCash Number** | Payment processing |
| **GCash QR Code** | Customer payment method |

### **📱 Menu Management**
- **Categories** - Organize product types
- **Products** - Add items with pricing
- **Menu Creation** - Build complete catalog
- **Inventory Control** - Stock management

### **👥 Rider Management**
- **Priority Riders** - Set preferred delivery personnel
- **RCODE Usage** - Connect with specific riders
- **Service Area** - Geographic delivery boundaries

---

## **👤 CUSTOMER FEATURES** *(End User)*

### **🛒 Order Management**
- **Place Orders** - Browse and select from merchant menus
- **Payment** - Multiple payment options including GCash
- **Order Tracking** - Real-time delivery status
- **Receive Orders** - Delivery confirmation and rating

### **💳 Transaction Flow**
1. **Browse** - View merchant catalogs
2. **Order** - Select items and quantities  
3. **Pay** - GCash or other payment methods
4. **Track** - Monitor delivery progress
5. **Receive** - Complete transaction and rate service
6. **Final Closure** - Transaction completion

---

## **🔗 SYSTEM INTEGRATION**

### **📊 Code Hierarchy**
- **BHCODE** - Business Hub → Loading Station connection
- **LSCODE** - Loading Station → Rider connection  
- **RCODE** - Rider → Merchant priority assignment

### **💰 Revenue Flow**
1. **Customer Payment** → Platform
2. **Platform Distribution** → 50% Business Hub, 20% Loading Station, 18% Rider
3. **Shareholder Dividends** → Based on admin allocation
4. **Merchant Revenue** → Remaining percentage after commissions

---

## **📱 PLATFORM DISTRIBUTION**

### **Web Dashboard Role (Admin Only)**
- **Admin** - Complete system management and configuration via comprehensive web interface

### **Mobile Application Roles (All Others)**
- **Shareholder** - Mobile financial reporting and dividend tracking with biometric security
- **Business Hub** - Mobile regional territory and merchant management with GPS integration
- **Loading Station** - Mobile area and rider coordination with real-time communication
- **Rider** - Mobile delivery operations and commission tracking with GPS navigation
- **Merchant** - Mobile business management and order processing with camera integration
- **Customer** - Mobile shopping and order placement with real-time tracking

---

## **🔄 WORKFLOW DEPENDENCIES**

### **Registration Sequence**
1. **Admin** creates Business Hubs with BHCODE
2. **Business Hub** creates Loading Stations with LSCODE
3. **Loading Station** approves Rider registrations using LSCODE
4. **Riders** register with RCODE for merchant priority assignments
5. **Merchants** register with document verification
6. **Customers** register for ordering access

### **Commission Flow**
1. Customer places order (₱65 base + ₱10/km)
2. Platform calculates commissions:
   - Business Hub: 50%
   - Loading Station: 20%
   - Rider: 18%
   - Remaining: Merchant profit
3. Shareholder dividends distributed from platform revenue

---

## **💼 OPERATIONAL WORKFLOW CONTEXT**

### **Daily Operation Examples**

#### **ADMIN Daily Tasks:**
- **Morning:** Review overnight registrations (5 merchants, 3 riders pending)
- **Midday:** Adjust delivery rates if needed (₱65 → ₱70 during peak hours)
- **Evening:** Monitor system performance and resolve disputes

#### **BUSINESS HUB Daily Operations (Mobile App):**
- **Mobile Top-up:** Load ₱20,000 → Receive ₱30,000 (50% bonus) via mobile banking
- **Instant Distribution:** Transfer to 5 Loading Stations (₱6,000 each) with push notifications
- **Real-time Monitoring:** Track 50+ merchants in municipality territory via GPS
- **Mobile Alerts:** Receive notifications for urgent issues and approvals

#### **LOADING STATION Daily Workflow (Mobile App):**  
- **Mobile Funding:** Receive ₱6,000 from Business Hub → Get ₱7,200-7,800 (20-30% bonus)
- **Instant Rider Top-ups:** Process 20 riders (₱300-400 each) via mobile interface
- **Real-time Coordination:** Manage 100+ deliveries per day with live tracking
- **Push Notifications:** Stay updated on rider requests and emergency situations

#### **RIDER Daily Experience:**
- **Start shift:** Check balance (₱500 remaining)
- **Request top-up:** ₱300 from Loading Station
- **Complete 15 deliveries:** Earn ₱20.70 × 15 = ₱310.50
- **End balance:** ₱810.50 available

#### **MERCHANT Daily Business:**
- **Receive 25 orders** averaging ₱400 each
- **Assign priority riders** for faster deliveries  
- **Total sales:** ₱10,000 (food) + ₱2,875 (delivery fees to riders)

#### **CUSTOMER Daily Usage:**
- **Browse 10 restaurants** in 3km radius
- **Place order:** ₱450 (food) + ₱95 (delivery: 3km)
- **Track delivery:** 28-minute ETA with real-time updates

### **Real-time Commission Example** (₱115 delivery fee)
```
Customer Payment: ₱115
├── Business Hub: ₱57.50 (50%) ✅ Instant credit
├── Loading Station: ₱23.00 (20%) ✅ Instant credit  
├── Rider: ₱20.70 (18%) ✅ Instant credit
└── Platform: ₱13.80 (12%) → Shareholder dividends
```

### **Success Metrics by Role**
| Role | Key Metric | Target | Impact |
|------|------------|---------|---------|
| **Admin** | System uptime | 99.9% | Platform stability |
| **Shareholder** | Monthly ROI | 15%+ | Investment returns |
| **Business Hub** | Territory coverage | 80%+ merchants | Market dominance |
| **Loading Station** | Rider utilization | 70%+ active | Delivery efficiency |
| **Rider** | Deliveries/day | 15+ orders | Income stability |
| **Merchant** | Order volume | 25+ daily | Business growth |
| **Customer** | Satisfaction rate | 4.5+ stars | Platform loyalty |

This comprehensive multi-tier delivery ecosystem ensures clear hierarchy, revenue sharing, and operational efficiency with real-time financial distribution across all stakeholder roles.