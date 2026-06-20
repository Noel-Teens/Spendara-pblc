# Spendara Design System

Version: 1.0  
Theme: Trust Green  
Modes Supported: Light Mode + Dark Mode  
Target Users: Adults aged 30–50 (primary), Students (secondary)

---

# 1. Design Principles

Spendara UI should follow these principles:

### Clarity
Financial information must be easy to read and quickly understandable.

### Accessibility
Maintain strong color contrast and readable typography.

### Consistency
Spacing, colors, typography, and components must remain consistent across screens.

### Calm Financial Aesthetic
Avoid overly vibrant colors. Use calm tones suitable for financial apps.

### Information Hierarchy
Important financial numbers should visually stand out.

---

# 2. Brand Colors (Trust Green)

Primary Brand Color

Primary Green
#2E7D32

Secondary Green
#4CAF50

Accent Green
#81C784

Semantic Colors

Success
#16A34A

Error
#DC2626

Warning
#F59E0B

Info
#2563EB

---

# 3. Light Theme Color Palette

Background Colors

Primary Background
#F5F7F6

Secondary Background
#FFFFFF

Card Background
#FFFFFF

Divider
#E5E7EB

---

Text Colors

Primary Text
#1F2937

Secondary Text
#4B5563

Muted Text
#6B7280

Inverse Text
#FFFFFF

---

Primary Actions

Primary Button Background
#2E7D32

Primary Button Hover
#256B29

Primary Button Text
#FFFFFF

---

Secondary Actions

Secondary Button Background
#E8F5E9

Secondary Button Text
#2E7D32

---

Input Fields

Input Background
#FFFFFF

Input Border
#D1D5DB

Input Focus Border
#4CAF50

Placeholder Text
#9CA3AF

---

# 4. Dark Theme Color Palette

Background Colors

Primary Background
#0F172A

Secondary Background
#1E293B

Card Background
#1F2937

Divider
#374151

---

Text Colors

Primary Text
#F9FAFB

Secondary Text
#D1D5DB

Muted Text
#9CA3AF

Inverse Text
#111827

---

Primary Actions

Primary Button Background
#4CAF50

Primary Button Hover
#43A047

Primary Button Text
#FFFFFF

---

Secondary Actions

Secondary Button Background
#263238

Secondary Button Text
#81C784

---

Input Fields

Input Background
#1F2937

Input Border
#4B5563

Input Focus Border
#81C784

Placeholder Text
#9CA3AF

---

# 5. Chart Colors (Expense Categories)

These colors must be consistent across analytics dashboards.

Groceries
#2E7D32

Food
#F97316

Transport
#3B82F6

Shopping
#A855F7

Utilities
#F59E0B

Medical
#EF4444

Entertainment
#06B6D4

Other
#9CA3AF

These colors work well on both light and dark backgrounds.

---

# 6. Typography

Recommended Font

Primary Font
Inter

Alternative Font
Roboto

---

Font Scale

Heading Large
28px

Heading Medium
24px

Heading Small
20px

Body Text
16px

Small Text
14px

Caption
12px

---

# 7. Spacing System

Use an 8px grid system.

Spacing Scale

4px
8px
16px
24px
32px
40px
48px
64px

---

# 8. Buttons

Primary Button

Height
48px

Padding
16px

Border Radius
12px

Examples

Add Expense  
Save  
Confirm  

---

Secondary Button

Used for non-primary actions.

Examples

Cancel  
Back  
Edit  

---

Danger Button

Color
#DC2626

Example

Delete Expense

---

# 9. Card Component

Cards should be used for:

- expense items
- dashboard widgets
- AI insights
- category summaries

Card Style

Border Radius
16px

Padding
16px

Shadow
0px 4px 12px rgba(0,0,0,0.08)

---

# 10. Icons

Recommended Icon Libraries

Material Icons  
Lucide Icons  

Icons should be:

- simple
- line based
- easily recognizable

Main App Icons

Dashboard  
Expenses  
Scan  
Insights  
Profile  

---

# 11. Navigation

Use Bottom Navigation.

Maximum Tabs

5

Navigation Items

Dashboard  
Expenses  
Scan  
Insights  
Profile  

Active Color
#2E7D32

Inactive Color
#9CA3AF

---

# 12. Accessibility

Minimum Contrast Ratio

4.5:1

---

Touch Target Size

Minimum Height
48px

---

Font Scaling

Support device accessibility font scaling.

---

# 13. Dark Mode Behavior

Dark mode must:

- reduce eye strain
- maintain readability
- keep charts visible

Charts should adapt:

Background → dark  
Labels → light  

---

# 14. Flutter Theme Example

Example configuration


ThemeData lightTheme = ThemeData(
primaryColor: Color(0xFF2E7D32),
scaffoldBackgroundColor: Color(0xFFF5F7F6),
cardColor: Colors.white,
);

ThemeData darkTheme = ThemeData(
primaryColor: Color(0xFF4CAF50),
scaffoldBackgroundColor: Color(0xFF0F172A),
cardColor: Color(0xFF1F2937),
);


---

# 15. Consistency Rules

Always follow these UI rules:

- Use the same border radius across components
- Follow the spacing grid
- Use defined color palette only
- Do not introduce random colors
- Maintain consistent typography hierarchy

---

# Resulting UI Experience

Spendara UI should feel:

Professional  
Trustworthy  
Calm  
Easy to read  
Modern but simple  

Optimized for adults aged 30–50 while remaining friendly for younger users.

---