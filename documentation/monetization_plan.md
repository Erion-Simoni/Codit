# Codit Monetization & Subscription Plan

Detailed blueprint for the premium rollout and subscription model.

## Subscription Tiers

### 1. Free Tier
- **Access**: 
    - Introductory "Starter" courses.
    - 2 Free Projects: 
        1. *Build a Password Generator* (Python)
        2. *Personal Portfolio Page* (Web Dev)
- **Features**: Basic progress tracking (Local only).

### 2. Pro Tier ($59.99/year)
- **Access**:
    - **All 18+ Advanced Courses**: Full library (Cybersecurity, Programming, IT).
    - **All 24+ Professional Projects**: Full access to premium step-by-step builds.
    - **Certificates**: Personalized completion certificates for all courses.
- **Features**:
    - Cloud Sync (Firebase).
    - Premium UI Badges.
    - Priority content updates.

## Revenue Targets
- Target Price: $59.99/year (Annual only for simplicity in MVP).
- Value Proposition: Professional-grade project portfolio builds.

## Implementation Checklist
- [x] Author 26+ Professional Projects.
- [ ] Implement Firebase Auth.
- [ ] Connect Stripe/RevenueCat for payments.
- [ ] Update `ProjectsScreen` to check `user.isPremium` flag.
- [ ] Add Premium UI overlays (Lock icons, Upgrade banners).
