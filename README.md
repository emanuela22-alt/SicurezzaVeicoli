# SicurezzaVeicoli

**SicurezzaVeicoli** is a project developed as part of my Bachelor's thesis in Computer Engineering. Its goal is to build a prototype for vehicle monitoring and security through the integration of a mobile application, a backend system, and a simulated control unit based on ESP32.

## Architecture

The project consists of three main components:

- **Mobile App (`app_mobile/`)** — developed using Flutter and Dart, allowing users to interact with the system.
- **Backend (`sicurezzaveicoli/`)** — developed using Java and Spring Boot. It exposes REST APIs and manages system data.
- **Simulated Control Unit (`esp32/`)** — developed using Arduino, simulating selected vehicle functionalities and location generation.

The backend uses PostgreSQL for data persistence.

## Planned Features

- User and vehicle association.
- Bluetooth communication between the mobile app and the ESP32 device to verify authorization.
- Vehicle location simulation and updates.
- Movement logging and storage of the last known location.
- Safe zone management and detection of exits from designated areas.
- Suspicious event detection and notification management.

The implemented features are currently undergoing development and testing.

## Technologies

- Java
- Spring Boot
- REST APIs
- PostgreSQL
- Flutter
- Dart
- ESP32
- Arduino

## Repository Structure

```text
SicurezzaVeicoli/
├── app_mobile/
├── esp32/
│   └── centralina.ino
├── sicurezzaveicoli/
├── .gitignore
└── README.md

## Project Status
This is an academic prototype under development, created as part of my Bachelor's thesis in Computer Engineering.

The system uses a simulated control unit and is not intended for controlling or monitoring a real vehicle.
Security
Local credentials and configuration files must not be committed to the repository.

Configuration files containing passwords, API keys, or other sensitive information must be excluded from version control.
