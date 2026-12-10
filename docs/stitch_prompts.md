# VendrGo – Google Stitch prompts

How to use:
1. Open Stitch (stitch.withgoogle.com), choose **Mobile**, start one project for all screens.
2. For each screen, paste the **Style** block first, then that screen's prompt, in one message.
3. Generate 2–3 versions per screen and keep the one you like. Screenshot each version (that is the design-phase proof).
4. Send the chosen screenshots back here; they get built in Flutter on top of the existing app.

Every prompt uses only features the app really has. If Stitch adds ratings, prices, a cart, delivery or offers, ask it to remove them: the app has none of these.

---

## Style (paste before every screen prompt)

```text
Mobile app "VendrGo", a street-food stall finder for India. Android phone, 390 x 844.
Style: warm, friendly, modern food app (in the spirit of Zomato/Swiggy), clean and lively, not cluttered.
Font: Plus Jakarta Sans. Headings bold (700-800), body regular.
Colours: primary orange #FF6B35, dark orange text #CC4009, page background warm off-white #FFFBF8, cards white #FFFFFF with soft shadow, light peach tint #FFEEE7, mint tint #E7F8F0, success green #178B52, error red #D92D20, text #1F1F1F, secondary text #747474.
Shapes: cards 16px corners, buttons 14px corners, chips fully rounded. Rounded outline icons.
The app has NO ratings, NO prices, NO cart, NO delivery, NO offers. Do not add them.
```

---

## 1. Landing screen (Role A)

```text
Screen: first screen before login.
Top: VendrGo logo (orange). Big headline "Find what's open near you." Short subtitle: street-food stalls around you, live.
Middle: 3 feature rows, each with a small peach icon tile and one line: "See stalls open right now", "Find them on a map near you", "Save your favourite stalls".
Bottom, fixed: full-width orange "Login" button, below it an outlined "Create an account" button.
```

## 2. Customer Explore (Role B)

```text
Screen: customer home, tab "Explore".
Header: location pin, "Near you", caption "Stalls within 1 km", small round refresh-location button on the right.
Search field: "Search stalls, food..."
Horizontal chips: "Open now", "Cuisine", "Within 1 km", "Map view".
Label "8 stalls nearby", then a vertical list of stall cards. Each card: wide food photo on top with a small "OPEN" (green) or "CLOSED" (grey) badge on the photo, heart icon top-right; below: stall name bold, category and distance ("Street Food • 120 m"), address in grey, opening hours.
Example stalls: Momo Junction (Street Food, 120 m, open), Chaat Corner (Chaat, 260 m, open), Vada Pav Express (Snacks, 340 m, open), Dosa Delight (South Indian, 430 m, closed).
Bottom navigation bar: Explore (selected, peach pill), Favorites, Profile.
```

## 3. Stall details (Role B)

```text
Screen: one stall's details, opened from the Explore list.
Top: large hero food photo (about 260 px tall) with round white back button and round white heart button floating on it.
Below: "Momo Junction" big and bold with a green "Open" badge; meta line "Street Food • 0.1 km away".
White card with two rows, each with an icon: Address "Near Main Gate, University Road"; Opening hours "11:00 AM - 9:00 PM".
Section "About": "Steamed and fried momos with spicy red chutney."
Section "Menu": a photo of a printed menu card.
Fixed bottom bar: full-width orange button "Get directions" with a navigation icon.
```

## 4. Vendor stall setup (Role C)

```text
Screen: a new vendor sets up their stall before admin approval. App bar: back arrow, "Finish stall setup".
Headline "Set up your stall." Subtitle: "Add the information customers will see. Your stall stays closed until an admin approves it."
Section "Stall details": text fields with leading icons: Stall name ("Paratha Point"), Description, Main food category ("Street Food") with helper text "Use an existing category or enter a new food type", Address, Opening hours ("8:00 AM - 3:00 PM", opens a time picker).
Section "Photos": two image upload cards side by side or stacked: "Stall image" and "Menu image", each with a dashed border, camera icon and "Choose photo".
Card "Stall location": small map preview or pin illustration, text "Location not set yet", outlined button "Use current location".
Bottom: full-width orange button "Submit for approval".
```

## 5. Vendor dashboard (Role C)

```text
Screen: vendor home after the stall is approved. App bar: "Vendor dashboard", profile icon, logout icon.
Welcome row: round peach avatar with a store icon, caption "Welcome back", name "Amit Patel".
Stall card: food photo on top, "Kachori Corner" bold with a green "Approved" badge, one-line description.
Big toggle card, full width, the main action: orange background, white store icon in a circle, white text "OPEN STALL" and below "Customers see you as CLOSED. Tap to open." (When open it turns green with "CLOSE STALL".)
Two action cards with peach icon tiles and chevrons: "Update location – Fetch your current GPS location", "Edit stall – Change stall information and photos".
Card "Approval progress": vertical timeline with 3 steps and green check icons: "Stall submitted", "Admin review", "Approved and visible to customers".
```

## 6. Admin dashboard (Role D)

```text
Screen: admin home, tab "Dashboard". Header: "Admin dashboard", today's date, logout icon.
Amber banner: "2 stalls are waiting for approval" with a "Review" button.
Section "Overview": 6 small KPI cards in a 2-column grid, each with a pastel icon tile, big number and label: Customers 13, Vendors 14, Approved stalls 9, Open right now 6, Pending approval 2, Suspended accounts 3.
Section "Insights": a donut chart "Stalls by status" (approved, pending, rejected, suspended) and a column chart "New stalls, last 7 days".
Section "Needs attention": 2 list rows with a small stall photo, stall name, vendor name, and a "Pending" badge.
Bottom navigation bar: Dashboard (selected), Approvals (with a red count badge "2"), Users, Stalls.
```
