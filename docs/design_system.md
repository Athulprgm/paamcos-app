# PRISTINE AGRO — UI DESIGN SYSTEM & MASTER SCREEN SPECIFICATION
**Product:** Pristine Agro Field-Sales Agent Mobile Portal  
**Platform:** Flutter / Android & iOS (Target: 390×844pt base logical grid, 3-column / asymmetric bento)  
**Role:** Art Direction, UI Architecture & Brand Systems  
**Core Creative Concept:** Private Banking crossed with Botanical Journal — "Growth Rings" Motif  

---

## 1. ONE-PAGE STYLE SHEET

### 1.1 Brand Philosophy & Art Direction
Pristine Agro exists at the intersection of generational agrarian stewardship and disciplined private wealth management. Field-sales agents in agriculture are not casual gig workers; they are trusted agricultural advisors, village leaders, and financial architects. 

The aesthetic is:
* **Calm & Confident:** Generous whitespace, zero decorative gradients, no neon drop-shadows, zero glassmorphism.
* **Botanical Precision:** Tactile paper tones, deep forest ink, crop-row geometry, and scientific recording lines.
* **Earned Reward:** The electric lime `#C8F44D` is treated with strict monetary discipline—used exclusively as the primary reward color (active states, primary CTA, earnings highlight).

---

### 1.2 Master Color Matrix (Tonal Architecture)

All visual depth is achieved via tonal contrast and 1px hairline borders (`rgba(16, 32, 26, 0.08)` on paper; `rgba(243, 240, 230, 0.12)` on ink), never via drop-shadows.

```
┌────────────────────────────────────────────────────────────────────────┐
│                        PAPER SCALE (Light Scaffold)                    │
│                                                                        │
│   #F3F0E6              #FAF8F2              #E8E3D5          #DAD4C2   │
│   Paper Canvas         Cream Surface        Sand Subtle      Stone Line│
│   (Scaffold Bg)        (Bento Card Light)   (Input / Hover)  (Dividers)│
└────────────────────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────────────────────┐
│                        FOREST INK SCALE (Hero & Nav)                   │
│                                                                        │
│   #10201A              #1A332A              #264B3E          #395E50   │
│   Forest Ink           Deep Canopy          Moss Card        Canopy Mute│
│   (Hero Dark / Nav)    (Card Stroke Dark)   (Interactive)    (Subtext) │
└────────────────────────────────────────────────────────────────────────┘

┌──────────────────────────────────┐  ┌──────────────────────────────────┐
│      THE ONE ELECTRIC LIME       │  │        WARM AMBER STATUS         │
│                                  │  │                                  │
│   #C8F44D (Electric Lime)        │  │   #D97706 (Warm Amber)           │
│   Strict Reward Accent           │  │   Reserved Exclusively for       │
│   Single CTA / Earnings / Nav    │  │   "Pending" Verification         │
│   Contrast on #10201A: 14.2:1    │  │   Contrast on #F3F0E6: 4.8:1     │
└──────────────────────────────────┘  └──────────────────────────────────┘
```

#### Color Token Mapping
| Token | Hex | Role | Contrast Ratio |
| :--- | :--- | :--- | :--- |
| `color.paper.bg` | `#F3F0E6` | App background canvas | Baseline (Light) |
| `color.paper.surface` | `#FAF8F2` | Standard card surface, input backgrounds | 1.1:1 vs paper |
| `color.paper.stone` | `#E8E3D5` | Card borders, secondary chips, subtle tiles | 1.3:1 vs paper |
| `color.paper.border` | `rgba(16,32,26,0.08)` | 1px hairline border on light surfaces | WCAG AA compliant |
| `color.ink.primary` | `#10201A` | Dark hero container, floating nav, primary text | 15.1:1 on paper |
| `color.ink.canopy` | `#1A332A` | Elevated dark card, secondary dark buttons | 12.8:1 on paper |
| `color.ink.muted` | `#55604F` | Secondary labels, timestamps, metadata text | 5.2:1 on paper (AA) |
| `color.ink.border` | `rgba(243,240,230,0.12)`| 1px hairline border on dark surfaces | High-definition hairline |
| `color.reward.lime` | `#C8F44D` | Single primary CTA, earnings card, active nav | 14.2:1 vs #10201A |
| `color.status.pending`| `#D97706` | Pending verification, in-review badges | 4.8:1 on paper |
| `color.status.error` | `#B91C1C` | Critical system alerts, validation failure | 5.4:1 on paper |

---

### 1.3 Typography Scale (Space Grotesk & Inter)

* **Display & Monies:** `Space Grotesk` (Weight 700), strict tabular numbers (`font-feature-settings: "tnum"`).
* **Body & System:** `Inter` (Weights 400 Regular, 500 Medium, 600 SemiBold).
* **Currency Rule:** The `₹` sign is always rendered smaller (65% scale of the number) and superscripted/raised by `4px`.
* **Label Rule:** All section labels and eyebrows use uppercase micro-caps with generous letter-spacing (`+0.12em`).

| Style Name | Font & Weight | Size / Line Height | Tracking | Application |
| :--- | :--- | :--- | :--- | :--- |
| `Display.Hero` | Space Grotesk 700 | 56px / 60px | -0.03em | Primary earnings hero, major achievement numbers |
| `Display.Large` | Space Grotesk 700 | 40px / 44px | -0.02em | Screen header numerals, commission receipt totals |
| `Headline.1` | Space Grotesk 700 | 28px / 34px | -0.01em | Screen titles, career rank promotion titles |
| `Headline.2` | Space Grotesk 700 | 20px / 26px | 0.00em | Bento card headings, modal sheet titles |
| `Numeral.Card` | Space Grotesk 700 | 24px / 28px | -0.01em | Metric tiles, KPI counts, ledger balances |
| `Label.Caps` | Inter 600 | 11px / 14px | +0.12em | Eyebrows, field labels, table headers (ALL CAPS) |
| `Body.Regular` | Inter 400 | 15px / 22px | -0.005em | Editorial descriptions, lead remarks, terms |
| `Body.Medium` | Inter 500 | 14px / 20px | 0.00em | Standard list row labels, dropdowns, inputs |
| `Body.Small` | Inter 400 | 12px / 16px | +0.01em | Timestamps, helper footnotes, downline sponsor |
| `Button.Text` | Space Grotesk 700 | 15px / 20px | +0.02em | 56px button labels (Confidence & clarity) |

---

### 1.4 The Signature Motif: Growth Rings

The concentric growth ring is the solitary decorative motif throughout the application. It represents the annual xylem growth rings of a thriving timber trunk and the expansion of an agent's personal harvest and downline network.

#### Geometry & Vector Rules:
1. **Concentricity:** Circles originate from a shared center `(cx, cy)`.
2. **Harmonic Spacing:** Radii expand using an arithmetic progression with subtle deceleration:
   `r_n = r_0 + 14px * n + (n^2 * 1.5px)`
3. **Stroke Weight:** Hairline `1.2px` on light backgrounds (`stroke: rgba(16, 32, 26, 0.08)`); `1.0px` on dark backgrounds (`stroke: rgba(243, 240, 230, 0.07)`).
4. **Dash Cadence (Biological Rhythm):** Rings are not always solid; the outermost ring often carries a subtle architectural dash pattern (`stroke-dasharray: 6 12` or `180 8 4 8`) representing organic field plots.
5. **Dynamic Fill:** In the Career Ladder and Progress Trackers, the ring transforms from a ghost hairline into a solid ink arc (`stroke-dashoffset` interpolation).
6. **Loading Animation:** 3 concentric rings (radii: 16px, 32px, 48px) pulse gently in an eased wave (0.8s period, scale `0.96` to `1.04`, opacity `0.4` to `0.85`), with a central stationary ink core.

---

### 1.5 Component Architecture

* **Surfaces & Radii:**
  - `Radius.Large (28px)`: Modal bottom sheets, floating navigation bar, top screen hero cards.
  - `Radius.Medium (22px)`: Bento tiles, career stage cards, lead summary cards.
  - `Radius.Small (18px)`: Form input fields, filter pills, secondary list containers.
  - `Radius.Chip (8px)`: Status badges, category markers.
* **Hairline Borders:** Strict `1px` stroke. No box shadows. Depth is communicated strictly by placing a `#FAF8F2` cream card on a `#F3F0E6` paper background.
* **Primary Button (The 56px Rule):**
  - Height: `56px`, Full-width or sticky bottom.
  - Corner Radius: `28px` (Pill).
  - Background: Flat `#C8F44D` (Electric Lime).
  - Text: `#10201A` Space Grotesk 700, 15px.
  - Icon: 18px stroke icon on right terminal.
  - Tap Feedback: Haptic light impact + 0.98 scale depression (120ms ease-out).
* **Secondary Button:**
  - Height: `56px`, Corner Radius: `28px`.
  - Background: Transparent `#FAF8F2` with 1px border `rgba(16,32,26,0.15)`.
  - Text: `#10201A` Space Grotesk 700.
* **Status Chips (Tone & Label):**
  - Height: `26px`, Padding: `4px 10px`, Corner Radius: `8px`.
  - *Active / Converted:* Deep Forest Ink pill (`#10201A` text on `#E8E3D5` sand background with 4px ink dot).
  - *Pending:* Warm Amber pill (`#92400E` text on `#FEF3C7` soft cream with 4px amber dot).
  - *Draft / Follow-up:* Muted moss pill (`#374151` on `#F3F4F6`).

---

## 2. THE 5 CORE TAB SCREENS (Floating Pill Nav)

The 5 main tabs share a persistent, floating pill navigation dock positioned `24px` above the bottom screen boundary.
* Dock Container: `Height: 64px`, `Radius: 32px`, `Background: #10201A`, `Border: 1px hairline rgba(243,240,230,0.14)`.
* Active State: Saturated Electric Lime `#C8F44D` pill capsule that slides horizontally beneath the selected icon (`Width: 52px`, `Height: 44px`, `Radius: 22px`).
* Inactive Icons: `rgba(243, 240, 230, 0.45)` 2px stroke icons. Active Icon: Deep Forest Ink `#10201A`.

---

### SCREEN 1: DASHBOARD (Home)
**Artistic Intent:** The agent's executive summary. The dark ID hero establishes authority; the lime earnings tile provides instant emotional reward.

#### Layout & Hierarchy (Top to Bottom):
1. **System Bar & Eyebrow (32px):**
   - Left: Date journal entry: `"MON, 23 NOV 2026 • KHARIF CYCLE"`.
   - Right: Notification ring icon button with unread amber dot indicator.
2. **Hero 1: The Dark Agent ID Card (Bento Top, 190px tall):**
   - Background: Deep Forest Ink `#10201A`, Radius `28px`, hairline border.
   - Watermark: Subtle growth rings origin at bottom-right corner (`rgba(243,240,230,0.06)`).
   - Top Row: Tracked caps label `"FIELD AGENT ID"` + Active Status Chip `"VERIFIED"` (`#FAF8F2` on ink).
   - Center: Agent Code in oversized Space Grotesk: `"AG-2026-004"` (32px, tabular).
   - Bottom Row: Agent Name `"Kavitha Ranganathan"` (18px Inter 500) • `"Nashik South Branch"`.
   - Right Accent: Current Rank Ring Badge: `"FIELD OFFICER"` with radial progress ring (Level 2 of 8).
3. **Hero 2: The Saturated Lime Earnings Tile (The Brightest Element, 160px tall):**
   - Background: Solid Electric Lime `#C8F44D`, Radius `28px`, no gradients.
   - Top Row: Tracked caps label `"NOVEMBER NET COMMISSIONS"` + Micro Arrow Action `"VIEW LEDGER →"`.
   - Primary Numeral: Display Hero 54px Space Grotesk 700: `<sup>₹</sup>48,250.00`.
   - Bottom Row: Subtext with tabular figures: `"₹12,400 pending settlement on 30 Nov"` (Text: `#10201A`).
   - Watermark: Ultra-faint concentric ring pattern in pure white `rgba(255,255,255,0.22)`.
4. **Asymmetric Bento Row (Two 130px Cards):**
   - *Left Card (Pipeline Health, Cream Surface #FAF8F2, 60% width):*
     - Label: `"ACTIVE LEADS PIPELINE"`.
     - Metric: `"18 Farmers"` (32px Space Grotesk).
     - Breakdown: `"11 Converted • 7 In Progress"`.
   - *Right Card (Downline Volume, Sand Surface #E8E3D5, 40% width):*
     - Label: `"TEAM DEPOSITS"`.
     - Metric: `<sup>₹</sup>3.4L`.
     - Subtext: `"6 active agents"`.
5. **Recent Harvest Feed (List):**
   - Header: `"RECENT COMMISSION CREDITS"` + `"See all (24)"`.
   - Row 1: Direct Commission • Farmer Ramesh Shinde (Sugarcane) • `+₹3,200` • Today 09:40 AM.
   - Row 2: Downline Override • Agent Amit G. (Kisan Samriddhi) • `+₹850` • Yesterday.
6. **States:**
   - *Loading:* Concentric rings pulse in center of ID card; shimmer bar across earnings tile.
   - *Empty:* If new agent with 0 earnings, lime card shows `"FIRST COMMISSION AWAITED"` with CTA `"Register First Lead"`.
   - *Error:* Offline sync banner at top with retry button.

---

### SCREEN 2: MY LEADS
**Artistic Intent:** The field sales notebook. Clean typographic rows, clear agricultural context (crop types, land acres, scheme).

#### Layout & Hierarchy:
1. **Header (Paper background):**
   - Eyebrow: `"FARMER PORTFOLIO"`.
   - Title: `"My Leads"` (28px Space Grotesk).
   - Counter: `"24 Total Farmers Recorded"`.
2. **Editorial Filter & Search Bar:**
   - Search input: 48px height, `#FAF8F2` cream fill, 1px hairline border, placeholder: `"Search by farmer name, village, or crop..."`.
   - Filter Strip (Horizontally scrollable pills):
     - `[All (24)]` (Active: `#10201A` fill, white text).
     - `[Follow-up (7)]` (`#FAF8F2` fill, `#10201A` text).
     - `[Converted (11)]` (`#FAF8F2` fill).
     - `[Pending Docs (4)]` (`#FAF8F2` fill).
     - `[Archived (2)]`.
3. **Pipeline Summary Strip (Cream Card, 56px):**
   - 3 Column Metric: `"₹14.8L Pipeline Value" | "₹8.2L Deposited" | "62% Conversion"`.
4. **Lead Cards (Vertical List, 12px gap):**
   - Card container: `#FAF8F2` Cream surface, Radius `22px`, 1px hairline border.
   - Top: Farmer Name `"Suresh Madhavrao Patil"` (17px Space Grotesk 700) + Status Chip `[CONVERTED]`.
   - Middle Metadata (Botanical notes):
     - Location & Land: `"Vadgaon Village • 14 Acres Cotton & Soybean"`.
     - Scheme Target: `"Kisan Samriddhi Fixed Deposit • ₹2,00,000"`.
   - Bottom Row: Expected Commission `<sup>₹</sup>4,000.00` • Updated 2 hours ago.
5. **Primary Screen Action:**
   - Floating Action Button or Sticky Bottom Header: Full Lime Pill `"+ NEW FARMER LEAD"` (56px tall).
6. **States:**
   - *Empty State:* Single concentric ring vector centered on canvas (80px), headline: `"No farmers recorded for this crop filter"`, copy: `"Add a new agricultural deposit lead to start tracking your commission."`, Lime action: `"Capture New Lead"`.
   - *Loading:* 4 skeleton cards rising 8px with shimmering hairline outlines.

---

### SCREEN 3: MY TEAM (Downline Network)
**Artistic Intent:** Organizational tree mapped like an orchard root system. Shows generational growth, branch production, and team volume.

#### Layout & Hierarchy:
1. **Header:**
   - Eyebrow: `"ORGANIZATION & DOWNLINE"`.
   - Title: `"My Team"` (28px Space Grotesk).
   - Primary CTA: Header right button: `[+ Recruit Agent]` (Ink outline pill, 36px).
2. **Team Overview Bento Hero (Two Tonal Surfaces):**
   - *Top Card (Deep Forest Ink #10201A, Radius 28px):*
     - Label: `"TOTAL DOWNLINE PRODUCTION (NOV)"`.
     - Value: `<sup>₹</sup>18,40,000`.
     - Growth Ring Motif: Faint concentric circles in corner showing downline depth (2 Tiers Active).
     - Breakdown: `"8 Direct Recruits • 14 Secondary Recruits • 22 Total Network"`.
   - *Bottom Card (Cream #FAF8F2, Radius 22px):*
     - Label: `"YOUR TEAM OVERRIDE EARNED"`.
     - Value: `<sup>₹</sup>9,200.00` (Calculated at 0.5% - 1.5% rank override).
3. **Tier Hierarchy Toggle:**
   - Segmented control: `[Generation 1 - Direct (8)]` | `[Generation 2 - Indirect (14)]`.
4. **Agent Downline Cards (List):**
   - Card Container: `#FAF8F2` Cream, Radius `22px`.
   - Left: Agent Rank Ring Avatar (Initials inside concentric circular border).
   - Center Column:
     - Agent Name: `"Rajesh V. Shinde"` (16px Inter 600) + Code `"AG-2026-018"`.
     - Rank Label: `"Field Officer • Pune District"`.
     - Performance: `"7 Leads Closed • ₹4.2L Deposit Volume"`.
   - Right Column:
     - Override Commission: `+₹2,100` (Tabular Space Grotesk).
     - Chevron indicator `→`.
5. **States:**
   - *Empty State:* Concentric ring motif with a single lonely node at center, copy: `"You have not onboarded any downline agents yet."`, CTA: `"Recruit Your First Agent"`.

---

### SCREEN 4: MY COMMISSIONS
**Artistic Intent:** The financial ledger. Precision, mathematical certainty, and receipt aesthetics inspired by Swiss banking.

#### Layout & Hierarchy:
1. **Header:**
   - Eyebrow: `"FINANCIAL SETTLEMENTS"`.
   - Title: `"My Commissions"` (28px Space Grotesk).
2. **Cycle Selector (Editorial Header Strip):**
   - Pill toggle: `[← Oct 2026]` • `[November 2026 (Active)]` • `[Dec 2026 →]`.
3. **Hero Ledger Card (Sand Surface #E8E3D5, Radius 28px):**
   - Top: `"TOTAL EARNINGS FOR SELECTED CYCLE"`.
   - Huge Numeral: `<sup>₹</sup>48,250.00` (48px Space Grotesk 700).
   - Tonal Split Bar (Receipt breakdown):
     - Direct Lead Commission: `₹39,050.00 (81%)`.
     - Team Override Bonus: `₹9,200.00 (19%)`.
   - Settlement Status: `"Disbursed to State Bank of India • A/C ...4829 on 15 Nov"`.
4. **Ledger Breakdown Cards (Chronological Feed):**
   - Grouped by Date: `"TODAY, 23 NOVEMBER"`.
   - *Entry 1:*
     - Left: 2px stroke icon (Direct harvest).
     - Center: `"Deposit Commission #DEP-8921" • "Farmer: Suresh Patil (Kisan Samriddhi)"`.
     - Right: `+₹4,000.00` (Space Grotesk 700) • Status: `[SETTLED]`.
   - *Entry 2:*
     - Left: 2px stroke icon (Team node).
     - Center: `"Downline Override #OVR-3104" • "Agent: Rajesh Shinde (Gen 1)"`.
     - Right: `+₹850.00` • Status: `[PENDING]`.
5. **Sticky Bottom Action:**
   - `"DOWNLOAD TAX & LEDGER STATEMENT (PDF)"` (56px ink button with lime icon).
6. **States:**
   - *Empty Cycle:* Growth ring outline, copy: `"No commissions recorded for this calendar period."`.

---

### SCREEN 5: CAREER LADDER
**Artistic Intent:** The definitive signature moment. A vertical botanical growth ladder where every rank is represented by a growing tree trunk ring.

#### Layout & Hierarchy:
1. **Header:**
   - Eyebrow: `"PROFESSIONAL TRAJECTORY"`.
   - Title: `"Career Progression"` (28px Space Grotesk).
2. **Current Level Hero Card (Deep Forest Ink #10201A, Radius 28px):**
   - Centered Dynamic Growth Ring: Multi-layered concentric circle (100px diameter). Rings 1 and 2 are filled solid; Ring 3 is 68% filled with electric lime arc.
   - Level Name: `"Level 2: Field Officer"` (22px Space Grotesk, White).
   - Target Metric: `"₹3,40,000 / ₹5,00,000 Volume Completed"` (68% to Senior Field Officer).
   - Milestone Checklist (Hairline ticks):
     - `✓ Direct Volume: ₹2.5L / ₹2.0L (Exceeded)`.
     - `○ Downline Active Agents: 2 / 3 required (1 needed)`.
     - `✓ Minimum Tenancy: 60 / 60 days`.
3. **The Vertical Growth Ring Ladder (Vertical Timeline):**
   - Each rank node is an SVG concentric ring with an optical center:
     * **Level 1: Facilitator (Passed)** — Solid Ink Ring, green tick center.
     * **Level 2: Field Officer (Current)** — Glowing Lime Accent Ring, current agent pin.
     * **Level 3: Senior Field Officer (Next)** — Hairline Ring with 68% dashed arc.
     * **Level 4: Branch Coordinator (Locked)** — Faint 1px Hairline Ring (`rgba(16,32,26,0.15)`).
     * **Level 5: Area Manager (Locked)** — Faint 1px Hairline Ring.
     * **Level 6: Regional Director (Locked)** — Faint 1px Hairline Ring.
4. **Promotion Unlock State (Celebratory Moment):**
   - When criteria hit 100%: The screen header transforms. A saturated lime celebration card slides down:
     - Headline: `"PROMOTION UNLOCKED"`.
     - Copy: `"You have met all benchmarks for Senior Field Officer."`.
     - Primary Action: 56px Lime Button `"CLAIM PROMOTION & REVISE SLAB"`.
5. **Secondary Navigation:**
   - Tap any past level to view `"PROMOTION HISTORY & MERIT CERTIFICATES →"`.

---

## 3. LEADS FLOW (3 SCREENS)

Every sub-flow screen has a standard **44px Back Navigation Header** and a **56px Sticky Bottom Action Bar**.

---

### SCREEN 6: NEW LEAD (Registration Form)
**Artistic Intent:** High-efficiency field data collection with zero cognitive friction for rural and semi-urban conditions.

1. **Header:** Back arrow (`←`), Title: `"Register Farmer Lead"`, Step indicator: `"Step 1 of 2 • Farmer & Crop Details"`.
2. **Form Sections (Bento-style structured groups on Cream #FAF8F2):**
   - *Group 1: Farmer Identity:*
     - Full Name input (52px, 18px radius, Inter 500, placeholder: `"e.g. Ramesh Narayan Shinde"`).
     - Mobile Number input (Tabular `+91` prefix, numeric keypad).
     - Village / Gram Panchayat name.
     - Taluka / District selector modal.
   - *Group 2: Agrarian Profile (Botanical context):*
     - Land Holding in Acres (Oversized tabular number input).
     - Primary Crop Selector (Chip grid: `[Cotton]`, `[Sugarcane]`, `[Basmati Rice]`, `[Soybean]`, `[Horticulture]`, `[Wheat]`).
     - Seasonal Cycle: `[Kharif]` | `[Rabi]` | `[Zaid]`.
   - *Group 3: Deposit Scheme Proposition:*
     - Scheme dropdown: `"Kisan Samriddhi Fixed Deposit (12.5% p.a.)"`.
     - Proposed Deposit Amount: Tabular currency input with pre-set buttons: `[₹50,000]`, `[₹1,00,000]`, `[₹2,500,000]`.
     - Calculated Agent Commission Preview: Small sand card showing `"Projected Commission: ₹3,000.00"`.
3. **Sticky Bottom Action:**
   - Single Electric Lime Button: `"SAVE & PROCEED TO VERIFICATION →"` (56px).

---

### SCREEN 7: EDIT LEAD (Modification & Status Management)
**Artistic Intent:** Updating notes, rescheduling field follow-up visits, and logging farmer sentiment.

1. **Header:** Back arrow (`←`), Title: `"Edit Lead Details"`, Action right: `"Archive Lead"` (Muted ink text).
2. **Top Status Switcher:**
   - Segmented track (`#E8E3D5`):
     - `[Follow-up Required]` | `[Document Collection]` | `[Ready for Conversion]`.
3. **Editable Fields:**
   - Farmer Contact & Alternate Number.
   - Deposit Amount slider/stepper (Increment by ₹10,000).
   - Follow-up Visit Date Picker (Calendar with next harvest date markers).
   - Field Visit Notes (Multi-line text area, 120px tall, warm paper tone, 18px radius).
4. **Destructive / Archive Safety Guard:**
   - Bottom sheet confirmation if `"Mark as Lost / Uninterested"` is tapped, requiring a reason dropdown (`[Insufficient Yield]`, `[Chose Competitor]`, `[Postponed to Next Harvest]`).
5. **Sticky Bottom Action:**
   - Single Electric Lime Button: `"SAVE MODIFICATIONS"` (56px).

---

### SCREEN 8: LEAD DETAIL (Farmer Profile & Interaction Log)
**Artistic Intent:** Editorial dossier of a farmer client. Rich botanical geometry banner at top.

1. **Header:** Back arrow (`←`), Right action: Share icon + Call icon (`2px` stroke).
2. **Botanical Abstract Hero Card (Deep Forest Ink #10201A, Radius 28px):**
   - Fine-line abstract crop row contours in `#264B3E` (Moss).
   - Farmer Name: `"Suresh Madhavrao Patil"` (26px Space Grotesk).
   - Badge: `[CONVERTED • ₹2,00,000 DEPOSIT]`.
   - Key Facts Strip: `"14 Acres • Sugarcane • Vadgaon Budruk"`.
3. **Deposit & Commission Breakdown (Cream Card #FAF8F2):**
   - Scheme: `"Kisan Samriddhi 2-Year Term Deposit"`.
   - Interest Rate: `"11.8% per annum"`.
   - Deposit Receipt ID: `"DEP-MH-2026-9041"`.
   - Your Earned Commission: `<sup>₹</sup>4,000.00` (Settled on 18 Nov).
4. **Field Timeline & Audit Trail:**
   - Timeline with growth ring nodes:
     - *23 Nov, 10:15 AM:* Deposit certificate handed over by agent.
     - *18 Nov, 04:30 PM:* KYC documents approved by Branch Manager.
     - *14 Nov, 11:00 AM:* Initial farm visit & scheme presentation.
     - *12 Nov, 09:00 AM:* Lead captured at Mandi market.
5. **Sticky Bottom Action:**
   - Single Electric Lime Button: `"CALL FARMER (DIRECT LINE)"` (56px).

---

## 4. TEAM FLOW (2 SCREENS)

---

### SCREEN 9: RECRUIT AGENT (Onboarding Invitation)
**Artistic Intent:** Expanding the downline canopy. Elegant invitation generator and referral mechanics.

1. **Header:** Back arrow (`←`), Title: `"Recruit Field Agent"`.
2. **Referral Code Hero Card (Cream Surface #FAF8F2, 1px Hairline, Radius 28px):**
   - Eyebrow: `"YOUR UNIQUE SPONSOR REFERRAL CODE"`.
   - Code Display: `"PRISTINE-KAVITHA-04"` (32px Space Grotesk 700, Tabular).
   - Single tap action: `[COPY CODE]` with instant micro-toast `"Referral link copied"`.
   - QR Code Tile: Centered high-contrast vector QR code surrounded by hairline growth rings.
3. **Direct Invitation Form:**
   - Candidate Full Name.
   - Mobile Number (OTP verification will be dispatched).
   - Assigned Initial Rank: `[Trainee Agent (Level 1)]` (Immutable default).
   - Territory / Region: Dropdown pre-filled to current branch territory (`"Nashik Rural"`).
4. **Override Commission Transparency Note:**
   - Small Sand Card: `"By onboarding this candidate, you will receive 1.0% override on all eligible deposits mobilized across their first 12 months."`
5. **Sticky Bottom Action:**
   - Single Electric Lime Button: `"SEND SMS INVITATION & ONBOARDING LINK"` (56px).

---

### SCREEN 10: DOWNLINE DETAIL (Agent Production Dossier)
**Artistic Intent:** Evaluating an individual downline member's contribution, rank health, and activity.

1. **Header:** Back arrow (`←`), Title: `"Downline Profile"`.
2. **Agent Dossier Card (Deep Forest Ink #10201A, Radius 28px):**
   - Top Row: Agent Code `"AG-2026-018"` • Member since Aug 2026.
   - Agent Name: `"Rajesh V. Shinde"` (24px Space Grotesk).
   - Rank: `"Level 1: Trainee Agent • Pune District"`.
   - Growth Ring Watermark in top right.
3. **Production KPI Bento (Cream #FAF8F2, Radius 22px):**
   - 2×2 Grid:
     * *Monthly Mobilized:* `<sup>₹</sup>4,20,000` (84% of target).
     * *Active Leads:* `14 Farmers`.
     * *Conversion Rate:* `71%`.
     * *Your Override:* `<sup>₹</sup>2,100.00`.
4. **Recent Deposits Mobilized by Agent (List):**
   - Farmer Anil Deshmukh • `₹1,00,000` Deposit • Override: `+₹500` (20 Nov).
   - Farmer Vinod Rao • `₹50,000` Deposit • Override: `+₹250` (17 Nov).
5. **Sponsor Guidance Action:**
   - Secondary button: `"ASSIGN MENTORSHIP CALL"` | Sticky Lime Button: `"CALL AGENT DIRECTLY"` (56px).

---

## 5. DETAIL & HISTORY SCREENS (2 SCREENS)

---

### SCREEN 11: COMMISSION DETAIL (Receipt Dossier)
**Artistic Intent:** Signature Moment #3. A monumental financial receipt combining private-banking rigor with botanical proof.

1. **Header:** Back arrow (`←`), Title: `"Settlement Receipt"`, Right action: `"Share Receipt (PDF)"`.
2. **Monumental Amount Banner (Paper Background):**
   - Eyebrow: `"TOTAL COMMISSION EARNED"`.
   - Oversized Display: `<sup>₹</sup>34,800.00` (60px Space Grotesk 700, Tabular).
   - Status Chip: `[SETTLED • 15 NOV 2026]`.
3. **The Botanical Perforated Receipt Card (Cream #FAF8F2, Radius 24px):**
   - Hairline 1px border. Perforated serrated line dividing summary and line items (`dashed 4 6`).
   - *Line Item 1:* Base Direct Mobilization Commission (3.0% on ₹11,60,000) → `₹34,800.00`.
   - *Line Item 2:* TDS Deducted (Section 194H @ 5.0%) → `-₹1,740.00`.
   - *Line Item 3:* Net Credited to Bank → `₹33,060.00`.
4. **Settlement Details Table (Tabular Data):**
   - Reference Number: `"CMS-2026-NOV-894120"`.
   - NEFT Reference Number: `"SBIN002918491823"`.
   - Credited Account: `"State Bank of India (Ending in 4829)"`.
   - Disbursal Timestamp: `"15 Nov 2026, 14:22 IST"`.
5. **Audit Status Timeline:**
   - 4-step vertical audit track with concentric ring milestones:
     - `✓ 01 Nov:` Commission calculated at month-end closing.
     - `✓ 05 Nov:` Production audited and approved by Finance Desk.
     - `✓ 10 Nov:` TDS batch file submitted.
     - `✓ 15 Nov:` NEFT successfully settled into bank account.
6. **Sticky Action:**
   - Single Electric Lime Button: `"DOWNLOAD TAX COMPLIANCE CERTIFICATE (FORM 16A)"` (56px).

---

### SCREEN 12: PROMOTION HISTORY (Career Milestones)
**Artistic Intent:** The historical ledger of rank elevations and honorifics.

1. **Header:** Back arrow (`←`), Title: `"Promotion History"`.
2. **Lifetime Achievement Hero Card (Deep Forest Ink #10201A, Radius 28px):**
   - Watermark: 5 concentric growth rings illustrating 2 rings completed and 3 future rings.
   - Text: `"2 Rank Elevations Achieved Since Onboarding"`.
   - Current Title: `"Field Officer (Level 2)"`.
3. **Chronological Milestone Cards (Vertical List):**
   - *Milestone 1 (Level 2: Field Officer):*
     - Date: `"15 September 2026"`.
     - Evaluation Score: `"94.2% Benchmark Compliance"`.
     - Criteria Met: `"₹12.0L Cumulative Mobilization • 4 Direct Agents Recruited"`.
     - Promotion Order Number: `"PRO-2026-089"`.
     - Action: `"View Formal Order & Badge Letter →"`.
   - *Milestone 0 (Level 1: Trainee / Facilitator):*
     - Date: `"10 June 2026"`.
     - Onboarding Territory: `"Nashik South Division"`.
     - Initial Induction Test Score: `"98/100"`.
4. **Sticky Action:**
   - Secondary Button: `"VIEW ALL CAREER ELIGIBILITY BY-LAWS"`.

---

## 6. SYSTEM SCREENS (5 SCREENS)

---

### SCREEN 13: LOGIN (First Impression)
**Artistic Intent:** Signature Moment #4. Deep Forest Ink canvas `#10201A`. Calm, authoritative, zero clutter. Concentric growth rings slowly breathe in the background.

1. **Canvas:** Full-bleed `#10201A`.
2. **Background Motif:** Subtle concentric rings centered at top-right (Origin: `x: 340, y: 120`), rendered with hairline `rgba(243, 240, 230, 0.06)`, slowly pulsing in subtle harmony.
3. **Brand Seal & Mark:**
   - Monogram / Seal: 48px circle with fine-line botanical ring emblem.
   - Brand Wordmark: `"PRISTINE AGRO"` (24px Space Grotesk 700, Letterspacing `+0.08em`, White `#F3F0E6`).
   - Tagline: `"Field Agent Wealth & Commission Portal"`.
4. **Input Container (Elevated Forest Canopy #1A332A, Radius 24px, 1px Hairline rgba(243,240,230,0.12)):**
   - Label: `"AGENT IDENTIFIER OR MOBILE NUMBER"`.
   - Input: 56px, `#10201A` fill, white text, tabular figures, placeholder: `"e.g. AG-2026-004"`.
   - Label 2: `"PORTAL PASSWORD / PIN"`.
   - Input 2: 56px, masked PIN dots with toggle reveal eye icon.
   - Helper Link: `"Forgot your agent credentials? Contact Branch Administrator"`.
5. **Primary Action:**
   - Single Saturated Electric Lime Button: `"SECURE AGENT LOGIN →"` (56px, Radius 28px, Text: `#10201A` Space Grotesk 700).
6. **Footer:**
   - Tiny tracked caps: `"ENCRYPTED SESSION • MULTICRED AGRO DEPOSIT NETWORK"`.

---

### SCREEN 14: STATUS GATE (Account Verification & Compliance)
**Artistic Intent:** Handled when an agent's account is pending KYC, inactive, or awaiting compliance verification. Must feel calm, dignified, and reassuring—not like an error screen.

1. **Canvas:** Warm Paper `#F3F0E6`.
2. **Central Hero Element (240px tall):**
   - Concentric Growth Ring Vector (120px): Outer ring drawn with warm amber hairline `#D97706`; inner core gently pulsing.
   - Status Badge: `[VERIFICATION IN PROGRESS]` (Warm Amber on Cream).
3. **Editorial Reassurance:**
   - Headline: `"Your Credentials are Under Active Review"` (24px Space Grotesk 700, Forest Ink `#10201A`).
   - Body Paragraph (Inter 400, 15px, generous line-height):
     `"Your Field Officer registration was received on 22 Nov 2026. The Nashik Regional Compliance Desk is currently verifying your PAN card, bank settlement mandate, and agricultural territory accreditation."`
4. **Verification Step Audit Tracker (Cream Card #FAF8F2, Radius 22px):**
   - `✓ Step 1: Agent Registration Submitted (Completed)`
   - `✓ Step 2: Mobile & Aadhaar OTP Verified (Completed)`
   - `○ Step 3: Bank Account Penny-Drop Validation (In Progress)`
   - `○ Step 4: Branch Manager Approval (Pending)`
5. **Expected SLA:**
   - `"Typical resolution time: 24 to 48 working hours."`
6. **Single Action Button:**
   - Single 56px Ink Button (or Lime if approved): `"CONTACT BRANCH DESK VIA WHATSAPP"`.

---

### SCREEN 15: NOTIFICATIONS (The Agent's Journal)
**Artistic Intent:** Quiet, chronological notification feed. High-priority financial credits highlighted; noise eliminated.

1. **Header:** Back arrow (`←`), Title: `"Notifications"`, Right action: `"Mark all as read"`.
2. **Filter Tabs:** `[All (14)]` | `[Commissions (6)]` | `[Lead Updates (5)]` | `[System (3)]`.
3. **Notification Rows (Separated by 1px hairlines):**
   - *Row 1 (Unread Commission Credit):*
     - Left: 10px concentric ring indicator (Electric lime dot inside ring).
     - Center:
       - Title: `"Commission Credited: ₹4,000.00"` (Space Grotesk 700).
       - Body: `"Farmer Suresh Patil deposit #DEP-8921 cleared by branch."`.
       - Time: `"12 minutes ago • Automated Credit"`.
   - *Row 2 (Lead Activity):*
     - Left: Muted stone ring indicator.
     - Title: `"Field Visit Reminder: Ramesh Shinde"`.
     - Body: `"Follow-up scheduled for 02:00 PM today in Vadgaon."`.
     - Time: `"2 hours ago"`.
   - *Row 3 (Downline Milestone):*
     - Left: Muted stone ring indicator.
     - Title: `"Rajesh Shinde enrolled a new ₹1.0L deposit"`.
     - Body: `"Your override of ₹500.00 has been queued."`.
     - Time: `"Yesterday"`.
4. **Empty State:**
   - Single growth ring motif, copy: `"All journals are up to date. No new notices."`.

---

### SCREEN 16: PROFILE (Agent Dossier & Settlement Settings)
**Artistic Intent:** Personal identity, branch affiliations, and banking credentials presented with private-wealth dignity.

1. **Header:** Back arrow (`←`), Title: `"Agent Profile"`, Right action: Logout button (`#B91C1C` stroke).
2. **Agent Identity Dossier Card (Deep Forest Ink #10201A, Radius 28px):**
   - Growth ring watermark in corner.
   - Avatar / Seal: Concentric Ring Monogram `"KR"` (Kavitha Ranganathan).
   - Agent ID: `"AG-2026-004"` • Level 2 Field Officer.
   - Branch: `"Nashik South Agricultural Division (Code: NSK-02)"`.
   - Official Email: `"kavitha.r@pristineagro.in"`.
3. **Settlement Bank Mandate (Cream Card #FAF8F2, Radius 22px):**
   - Header: `"DIRECT COMMISSION BANK MANDATE"`.
   - Bank: `"State Bank of India • Nashik Main Branch"`.
   - Account Number: `"•••• •••• •••• 4829"` (Tabular figures).
   - IFSC: `"SBIN0000438"` (Verified).
   - Mandate Status: `[ACTIVE & VERIFIED]` (Deep Forest Ink Chip).
4. **Preferences & Security Toggles:**
   - Biometric Authentication (FaceID / Fingerprint) → `[Switch: ON]`.
   - WhatsApp Daily Commission Summary → `[Switch: ON]`.
   - SMS Alerts for Downline Conversions → `[Switch: ON]`.
5. **Navigation Links:**
   - `[Change Password & PIN →]`
   - `[Download Agent Identity Card (PDF) →]`
   - `[Terms of Agency & Code of Conduct →]`

---

### SCREEN 17: CHANGE PASSWORD (Security Rotation)
**Artistic Intent:** High-security credentials interface with cryptographic calm.

1. **Header:** Back arrow (`←`), Title: `"Change Password & PIN"`.
2. **Security Instruction:**
   - `"For your security, updating your password will require entering your current password. A confirmation SMS will be dispatched to your registered phone number."`
3. **Form Fields (Cream Cards #FAF8F2, Radius 18px):**
   - Current Password / PIN.
   - New Password (Minimum 8 characters).
   - Confirm New Password.
4. **Real-time Password Strength Matrix (Botanical Checklist):**
   - `✓ At least 8 characters long`
   - `✓ Contains at least one numeral (0-9)`
   - `✓ Contains at least one capital letter`
   - `○ Contains at least one special character (!@#$%^&*)`
5. **Sticky Bottom Action:**
   - Single Electric Lime Button: `"CONFIRM & UPDATE PASSWORD"` (56px).

---

## 7. SYSTEM STATES ARCHITECTURE

Every screen is strictly specified across its 4 operational states:

```
┌────────────────────────────────────────────────────────────────────────┐
│                        SYSTEM STATES SPECIFICATION                     │
├───────────────────┬────────────────────────────────────────────────────┤
│ 1. LOADING        │ Concentric rings loader (radii: 16, 32, 48px)      │
│                   │ pulses smoothly at 0.8s intervals. Hairline cards  │
│                   │ rise 8px with shimmering tone (no pure whites).    │
├───────────────────┼────────────────────────────────────────────────────┤
│ 2. EMPTY          │ Single delicate concentric ring vector (64px),     │
│                   │ exactly one line of calm editorial copy, and one   │
│                   │ clear action button.                               │
├───────────────────┼────────────────────────────────────────────────────┤
│ 3. ERROR          │ 1px hairline card in Stone (#E8E3D5), subtle red   │
│                   │ indicator dot, plain-language agricultural recovery│
│                   │ guidance (e.g. "Network synchronization delayed"), │
│                   │ and an instant "Retry" action.                     │
├───────────────────┼────────────────────────────────────────────────────┤
│ 4. SUCCESS        │ Single Electric Lime checkmark emblem within       │
│                   │ concentric rings. Haptic feedback triggered.       │
│                   │ Staggered number count-up.                         │
└───────────────────┴────────────────────────────────────────────────────┘
```

---

## 8. MOTION & HAPTIC DESIGN SPECIFICATION

| Micro-interaction | Duration | Curve / Easing | Description |
| :--- | :--- | :--- | :--- |
| **Growth Rings Draw-In** | 280ms | `cubic-bezier(0.16, 1, 0.3, 1)` | Concentric circle SVG paths draw from 0 to 100% via `stroke-dashoffset`. |
| **Numbers Count-Up** | 260ms | `cubic-bezier(0.25, 1, 0.5, 1)` | Tabular figures roll upward smoothly from zero to target value. |
| **Bento Card Stagger Lift** | 220ms | `cubic-bezier(0.2, 0, 0, 1)` | Each card enters with `translateY(8px) -> translateY(0)` and `opacity: 0 -> 1`, staggered by 35ms. |
| **Active Nav Lime Pill** | 240ms | `cubic-bezier(0.2, 0, 0, 1)` | Saturated lime capsule slides horizontally between tab coordinates with zero bounce. |
| **Haptic Impulse** | 40ms | Light Impact (`selectionClick`) | Triggers on primary lime button release and bottom-nav tab switch. |
