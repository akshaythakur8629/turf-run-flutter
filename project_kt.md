# TurfRun – Project Context for Antigravity

## Project Overview

TurfRun is a competitive running mobile application where users track real-world running routes and claim territories. When a user runs the same route multiple times, they can claim that route as their territory. Other runners can challenge and take over the territory by running the same route more times or faster.

The application must prioritize:

* free/open-source tools
* offline-first architecture
* minimal infrastructure cost
* clean modular code

---

# Tech Stack

## Mobile

Flutter

Packages

* geolocator (GPS tracking)
* flutter_map (OpenStreetMap map rendering)
* sqflite (local database)
* provider or riverpod (state management)
* connectivity_plus (network detection)
* http (API communication)

Maps must use:
OpenStreetMap tiles (free)

---

## Backend

Java Spring Boot

Features

* REST APIs
* JWT authentication
* OTP login
* route processing
* territory ownership logic

---

## Database

PostgreSQL with PostGIS extension

Reason

* geospatial queries
* route similarity detection
* distance calculations

---

## Hosting

Self-hosted on a local server using Docker.

Components

* NGINX reverse proxy
* Spring Boot API
* PostgreSQL database

---

# Application Architecture

Mobile app must follow an **offline-first design**.

Principles:

* store run data locally first
* sync when internet is available
* never lose recorded runs

Local database stores:

* recorded routes
* GPS points
* run metadata
* pending sync records

When internet reconnects:

* push unsynced runs to backend
* clear local sync queue

---

# Permissions Required

Ask the user for permissions during onboarding.

Location Permission
Used for GPS tracking.

Background Location
Required for tracking runs while phone screen is off.

Activity Recognition
Optional for better run detection.

SMS Permission
Used to auto-read OTP for login.

Internet Permission
Used for API communication and map loading.

Permissions must follow this flow:

1. show explanation screen
2. ask permission
3. allow manual retry if denied

---

# Screen Flow

## 1 Splash Screen

Displays app logo and loads configuration.

Actions

* check authentication token
* check permission status

Navigate to:

* onboarding (first time users)
* map screen (authenticated users)

---

## 2 Onboarding Screens

Screen 1
Title: Run Your Routes

Screen 2
Title: Claim Territories

Screen 3
Title: Compete With Runners

Final step asks for permissions.

Permissions requested

* location
* activity tracking
* notifications

---

## 3 Login Screen

Authentication via phone number OTP.

Flow

1. enter phone number
2. backend sends OTP
3. user enters OTP
4. verify with API
5. store JWT token locally

Use device storage to store auth token.

---

## 4 Map Home Screen

Main screen of the application.

Features

* OpenStreetMap map view
* show user location
* show territories
* show previous routes

UI components

* Start Run button
* territory filter
* leaderboard shortcut

Territory Colors

User Territory = green
Other Territory = red
Unclaimed = grey

---

## 5 Run Tracking Screen

Triggered when user presses Start Run.

Features

* live GPS tracking
* draw polyline on map
* track time
* track distance
* calculate pace

Buttons

* pause run
* resume run
* finish run

GPS data collected every 2 seconds.

Data stored locally.

---

## 6 Run Summary Screen

After finishing run show:

* map of route
* total distance
* total duration
* average pace

User can save the run.

Run saved locally first.

---

## 7 Territory Claim Logic

If a user runs the same route twice consecutively
they claim that route.

Route comparison rules:

start location within 50 meters
end location within 50 meters
distance difference less than 5%

If conditions match
increment run count for route.

---

## 8 Territory Screen

Displays territories owned by the user.

Information shown

* route name
* distance
* number of runs
* rank

---

## 9 Leaderboard Screen

Shows rankings.

Categories

* most territories
* fastest runners
* most runs

---

## Offline Mode

If internet is unavailable:

* allow full run tracking
* save run locally
* mark run as unsynced

Local database table

runs_local

* id
* polyline
* distance
* duration
* sync_status

sync_status values

* pending
* synced

---

## Sync Mechanism

Background service checks connectivity.

If internet available
send pending runs to API.

Endpoint

POST /api/runs/sync

After successful sync
mark records as synced.

---

# Backend APIs

Authentication
POST /auth/send-otp
POST /auth/verify-otp

Runs
POST /runs
GET /runs/user

Territories
GET /territories
GET /territories/leaderboard

Leaderboard
GET /leaderboard

---

# Performance Requirements

GPS sampling interval
2 seconds

Map updates
every 5 seconds

Route encoding
polyline encoding to reduce payload size.

---

# Security

All APIs require JWT authentication.

Tokens stored in secure device storage.

---

# Development Guidelines

Follow principles

* SOLID
* DRY
* KISS

Code must be modular.

Use proper logging.

Handle exceptions properly.

Avoid unnecessary comments.

---

# Future Features

Push notifications
territory battles

social sharing

running challenges

global events
