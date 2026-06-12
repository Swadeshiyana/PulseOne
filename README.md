# 🚑 PulseOne (Flutter MVP — Frontend Only)

PulseOne is a sleek, **frontend-only** Flutter prototype for an emergency ambulance and healthcare transport booking system.

Built specifically for demonstrations, portfolio showcases, and presentations, this MVP showcases the complete end-to-end user workflow using **mocked/hardcoded data**. It requires zero backend setup, database connections, or API configurations to run.

---

## ✨ Features & Mocked Workflow

The application simulates a complete production environment with the following UI/UX flows:

* **Authentication Flow:** Splash Screen → Onboarding → Login/OTP (Mocked) → Main Dashboard
* **Core Navigation:** Intuitive bottom navigation with 4 main tabs: **Home | Book | Cab | Profile**
* **🚨 Emergency SOS:** One-tap SOS button (triggers a mocked immediate action snackbar)
* **🚑 Ambulance Booking Engine:** * Select between specialized vehicles: **BLS, ALS, or Neonatal**
  * Mocked pickup and drop-off location fields
* **📍 Live Tracking Simulation:** Dynamic status stepper UI simulating the journey (Booked → Dispatched → En Route → Arrived)
* **🚕 Cab Booking Fallback:** Complete booking workflow for non-critical healthcare transport
* **📊 Fleet Dashboard:** Visual availability badges, including a demo toggle to simulate real-world "no ambulances available" scenarios
* **👤 Patient Profile:** Mocked medical history, booking summaries, and estimated costs

---

## 🚀 Getting Started (Android Studio)

Because this is a frontend-only MVP, getting it running locally takes less than a minute.

1. Clone or download this repository and open the folder in **Android Studio** (or VS Code).
2. Fetch the Flutter dependencies:
   ```bash
   flutter pub get