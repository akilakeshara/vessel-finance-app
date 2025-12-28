# ⚓️ Vessel Finance

![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)
![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/sqlite-%2307405e.svg?style=for-the-badge&logo=sqlite&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-green?style=for-the-badge)

**Vessel Finance** is a specialized mobile application developed for fishing boat owners to streamline financial management. It replaces manual bookkeeping with a digital solution that automatically calculates net profit, boat shares, and individual crew salaries based on trip data.

---

## 📱 App Screenshots

| **Dashboard** | **New Trip Entry** |
|:---:|:---:|
| <img src="screenshots/home.png" width="250"> | <img src="screenshots/entry.png" width="250"> |

| **Trip History** | **Profit Analysis** |
|:---:|:---:|
| <img src="screenshots/history.png" width="250"> | <img src="screenshots/analysis.png" width="250"> |

---

## ✨ Key Features

### 1. Trip Management
- Log comprehensive details for every fishing trip.
- Input **Total Income** and itemized **Expenses** (Fuel, Food, Ice, etc.).
- Auto-calculation of total costs.

### 2. Automated Financial Logic
The app eliminates calculation errors by using a predefined business logic:
- **Net Profit** = (Total Income - Total Expenses)
- **Owner's Share** = 50% of Net Profit
- **Crew's Share** = 50% of Net Profit
- **Salary per Person** = Crew's Share ÷ 5 (Standard crew size)

### 3. Professional Reporting
- **PDF Generation**: Instantly generate and download professional invoices/reports for any past trip.
- Reports include trip ID, dates, expense breakdown, and final profit distribution.

### 4. Visual Analytics
- **Interactive Charts**: A gradient bar chart visualizes the profit trend over the last 5 trips.
- **Touch Tooltips**: Tap on any bar to see the exact profit amount in LKR.

### 5. Data Persistence
- Built with **SQLite (sqflite)**, ensuring all data is saved locally on the device.
- No internet connection required to access history.

---

## 🛠️ Tech Stack

* **Framework:** Flutter (Dart)
* **Database:** SQFLite (Local Storage)
* **State Management:** `setState` (Clean & efficient for this scale)
* **Charting:** `fl_chart`
* **PDF Generation:** `pdf` & `printing`
* **Formatting:** `intl` (Currency formatting)

---

## 👨‍💻 Author

* **Developer:** Akila Keshara
* **GitHub:** [AkilaKeshara](https://github.com/akilakeshara)
* **Status:** Software Engineering Undergraduate

---

## 📂 Project Structure

```text
lib/
├── main.dart             # Main UI Logic (Home, Entry, History, Analysis)
├── database_helper.dart  # SQLite Database Logic
└── screenshots/          # Images for README