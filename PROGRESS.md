# PROGRESS — Dude's App Design Implementation

Gate: 0 violations · Analyze: 0 errors

## A — Auth & Onboarding

| ID | Screen | Status | Notes |
|----|--------|--------|-------|
| A-01 | Splash | ✅ ACCEPTED | Dark bg #0a0a0a, white logo 170px, caption uppercase |
| A-02 | Onboarding | ✅ ACCEPTED | 3 slides, PageView, dots nav |
| A-03 | Login | ✅ ACCEPTED | standalone logo 52px, no plate |
| A-04 | Register | ✅ ACCEPTED | logo 18px in appbar actions |
| A-05 | Email Verify | ✅ ACCEPTED | 76px circle icon, countdown |
| A-06 | Forgot Password | ✅ ACCEPTED | form + success state, logo in success appbar |

## B — Home

| ID | Screen | Status | Notes |
|----|--------|--------|-------|
| B-01 | Home | ✅ ACCEPTED | tabbar, quick booking, location banner |

## C — Locations

| ID | Screen | Status | Notes |
|----|--------|--------|-------|
| C-01 | Location Picker | ✅ ACCEPTED | title "САЛОН", logo 18px, desc text, 124px image cards, selected badge |

## D — Booking

| ID | Screen | Status | Notes |
|----|--------|--------|-------|
| D-01 | Service Selection | ✅ ACCEPTED | "УСЛУГА" title, logo 18px, chips filter, service cards |
| D-02 | Staff Selection | ✅ ACCEPTED | "МАСТЕР" title, staff cards, any-barber dashed card |
| D-03 | Date/Time | ✅ ACCEPTED | "ВРЕМЯ" title, 7-day scroll, slots by period |
| D-04 | Confirm | ✅ ACCEPTED | "ПРОВЕРЬТЕ ЗАПИСЬ" title, kv card, bonus card, comment |
| D-05 | Booking Success | ✅ ACCEPTED | logo leading, check icon 76px, kv card, notifications hint |
| D-06 | My Bookings | ✅ ACCEPTED | logo leading, seg control, upcoming/history, empty state |
| D-07 | Booking Detail | ✅ ACCEPTED | "ЗАПИСЬ" title, accent time card, kv, location, cancel dialog |

## E — Shop

| ID | Screen | Status | Notes |
|----|--------|--------|-------|
| E-01 | Shop Home | ✅ ACCEPTED | logo 22px leading, categories grid, products grid |
| E-02 | Product List | ✅ ACCEPTED | back+category title, search, chips, 2-col grid |
| E-03 | Product Detail | ✅ ACCEPTED | back+cart actions, 260px image, stepper, kv card |
| E-04 | Cart | ✅ ACCEPTED | back+"КОРЗИНА", items, stepper, summary, checkout |
| E-05 | Checkout | ✅ ACCEPTED | back+title, address, comment, pay button |
| E-06 | Order Success | ✅ ACCEPTED | logo 22px, X close, check 76px, "ЗАКАЗ ПРИНЯТ" |
| E-07 | Order History | ✅ ACCEPTED | back+"МОИ ЗАКАЗЫ", order cards with status badges |
| E-08 | Order Detail | ✅ ACCEPTED | back+"ДЕТАЛИ ЗАКАЗА", items, status, location |

## F — Bonuses

| ID | Screen | Status | Notes |
|----|--------|--------|-------|
| F-01 | Bonuses | ✅ ACCEPTED | no leading, info btn, inverse card, ghost btn, flat tx rows, empty state |
| F-02 | Loyalty Tiers | ✅ ACCEPTED | "УРОВНИ" title, desc text, flat tier rows, info card, progress card, dock |

## G — Profile

| ID | Screen | Status | Notes |
|----|--------|--------|-------|
| G-01 | Profile | ✅ ACCEPTED | logo leading, inverse bonus card, nav kv card, admin card, logout |
| G-02 | Edit Profile | ✅ ACCEPTED | avatar initials, 4 fields, locked email, dock save |
| G-03 | Change Password | ✅ ACCEPTED | 3 password fields with eye toggle, info card, dock save |
| G-04 | Settings | ✅ ACCEPTED | language radio, theme seg control, notif toggles, legal links, logo+version footer |
| G-05 | Notifications | ✅ ACCEPTED | ThemeToggle import, card format, accent border unread, tile--sm icon, empty state |

## H — Admin

| ID | Screen | Status | Notes |
|----|--------|--------|-------|
| H-01 | Admin Dashboard | ✅ ACCEPTED | stats grid, alert card, nav list, admin badge |
| H-02 | Clients List | ✅ ACCEPTED | search, flat .li rows, dock send button |
| H-03 | Client Detail | ✅ ACCEPTED | tabs, card--inverse, bonus tx rows, dock |
| H-04 | Bonus Adjustment | ✅ ACCEPTED | seg control, amountXl input, chips, preview card |
| H-05 | Visit Confirmation | ✅ REAL DATA | search+client card, booking cards, stepper, dock. Данные: bookings WHERE user_id+datetime>=today (adminClientBookingsProvider); бонусы: RPC confirm_visit (migration 016). Миграция 016 нужно применить в продакшне. |
| H-06 | Visits History | ✅ ACCEPTED | chips, count row, flat .li visit rows, no-show badge |
| H-07 | Admin Orders | ✅ ACCEPTED | chips, badge--accent count, order cards with status, pending has action row |
| H-08 | Admin Order Detail | ✅ ACCEPTED | client card, items+total, kv card, status chain, push note, dock |
| H-09 | Admin Products | ✅ ACCEPTED | search, chips, 52px product cards, switch, info card, dock |
| H-10 | Product Form | ✅ ACCEPTED | X close, photos row, lang seg, fields, availability switch, dock |
| H-11 | Product Categories | ✅ ACCEPTED | desc text, drag handle rows, count pill, empty=opacity 0.6+delete, info card |
| H-12 | Campaigns List | ✅ ACCEPTED | status badges, stats row, dock |
| H-13 | Create Campaign | ✅ ACCEPTED | 2 steps: text+lang tabs, audience filters, schedule toggle |
| H-13б | Campaign Stats | ✅ ACCEPTED | stats grid, audience kv, texts per lang, repeat dock |
| H-14 | Reminder Settings | ✅ ACCEPTED | offset rows with send preview, info card, dock |
| H-15 | Reminder Form | ✅ ACCEPTED | offset stepper cols, lang tab, title+body+tokens, preview, active toggle |
| H-16 | Admin Locations | ✅ ACCEPTED | location cards, Altegio ID warning, active badge |
| H-17 | Location Form | ✅ ACCEPTED | fields card, Altegio ID+hint, working hours, photo, active toggle, delete dialog |
| H-18 | Loyalty Tiers Admin | ✅ ACCEPTED | info card, numbered tier rows, percent+count, disabled=opacity |
| H-18а | Loyalty Tier Form | ✅ ACCEPTED | 3-lang name fields, threshold field, percent stepper, active toggle |
| H-19 | App Settings | ✅ ACCEPTED | bonus/booking/quiet/docs sections, status row, save dock |

---
Last updated: 2026-10-05 (H-01..H-19 ВСЕ ЭКРАНЫ ГОТОВЫ; нумерация ТЗ)
