# Perfect Fit

Perfect Fit is a Flutter-based application designed to help tailors manage customer measurements efficiently. It serves as a digital record of customer details, measurements, and clothing preferences, providing a smooth workflow for tailoring services.

---

## Features

### Customer Management

- Add new customers with:
  - Name
  - Gender
  - Phone number
  - Location
  - Date and time of visit
- Edit or delete customer information.
- Search customers by name or phone number.

### Dress & Measurement Tracking

- Track clothing types, including dresses, tops, and other garments.
- Store customer measurements for each clothing item.
- Add custom measurements if a specific measurement is missing.

### Navigation

- Easy-to-use interface to navigate between customers and their measurements.
- Bottom sheets for adding/editing customer details.
- Scrollable lists with lazy loading for large customer databases.

---

## Future Improvements

- **Customer Photos:** Add the ability to upload and view a picture of the customer.
- **Fabric Photos:** Store images of fabrics for each measurement or order.
- **Additional Notes:** Allow tailors to include custom notes per customer or per dress type.
- **Measurement Templates:** Create reusable templates for standard dress types.
- **Analytics Dashboard:** Summarize trends like most requested garments, frequently visited customers, etc.
- **Cloud Integration:** Improve Firebase integration with offline support for seamless data entry.

---

## Technologies Used

- **Flutter** – Cross-platform app development.
- **Firebase Firestore** – Real-time database to store customers, measurements, and garment information.
- **Flutter Launcher Icons** – Manage app icons for Android and iOS.
- **Cupertino Icons & Material Icons** – Standard icons used across the app.

---

## Project Structure

- **lib/** – Contains main app logic and UI.
  - `home.dart` – Customer list and main interface.
  - `customer_measurements.dart` – Measurement tracking per customer.
  - `category_screen.dart` – Manage dress categories and measurements.
  - `snackbar.dart` – Custom snackbars for success/error messages.
- **assets/** – Images used in the app, including logos and potential fabric/customer images.
- **pubspec.yaml** – Dependencies and asset management.

---

## Screenshots

> _Screenshots can be added here once available, e.g., customer list, measurement entry, bottom sheet UI._

---

## How to Run

1. Clone the repository:

```bash

```
