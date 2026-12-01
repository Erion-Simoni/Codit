# Codit Project Architecture & Roadmap

This document provides a technical overview of the Codit application architecture to ensure smooth transitions between AI assistants and IDEs.

## Tech Stack
- **Framework**: Flutter (Dart)
- **State Management**: Provider
- **Persistence**: Currently mock/local, moving towards Firebase
- **Content**: Dynamic JSON-based courses and projects

## Core Modules

### 1. Course System
- **Models**: `Course`, `Module`, `Lesson`, `Quiz`
- **Service**: `CourseService` (loads JSON from `assets/courses/`)
- **UI**: `UltimateLearningPathsScreen` (Listing), `CourseViewerScreen` (Content)

### 2. Projects Hub
- **Models**: `Project`, `ProjectStep`
- **Service**: `ProjectService` (loads JSON from `assets/projects/`)
- **Provider**: `ProjectProvider` (manages completion state)
- **UI**: `ProjectsScreen` (Listing), `ProjectDetailScreen` (Step-by-step)

### 3. Progress Tracking
- **Provider**: `ProgressProvider`
- **Logic**: Tracks XP, streaks, completed lessons, and project steps.

## Monetization Model (Planned)
- **Freemium**:
    - Free: Basic courses and 2 introductory projects.
    - Pro ($59.99/year): Full course access, 24+ professional projects, certificates, and premium UI.

## File Structure Highlights
- `lib/models/`: Data schemas.
- `lib/services/`: Data loading and API logic.
- `lib/providers/`: Global state management.
- `lib/screens/`: UI Views.
- `assets/courses/`: Course content JSONs.
- `assets/projects/`: Project content JSONs.

## Next Development Priorities
1. **Firebase Integration**: Migrate from mock local data to Firestore for cross-device syncing.
2. **Premium Gate Implementation**: Logic to restrict access to Pro projects based on user subscription status.
3. **Advanced Filtering**: Search and category filtering for the expanded Project Hub (26+ items).
