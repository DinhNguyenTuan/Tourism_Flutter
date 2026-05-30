# Flutter Enterprise Architecture

A production-ready Flutter template implementing **Clean Architecture** with **Feature-first** organization and **BLoC** pattern.

## Architecture Overview

```
lib/
  core/           # Shared utilities, network, routing, DI
  shared/         # Theme, widgets, common components
  features/       # Feature modules (domain/data/presentation)
    [feature]/
      domain/     # Entities, Repository interfaces, UseCases
      data/       # Models, DataSources, Repository implementations
      presentation/# BLoC, Pages, Widgets
```

## Setup

```bash
flutter pub get
```

## Generate Code

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Key Technologies

| Package | Purpose |
|---|---|
| flutter_bloc | State management |
| get_it + injectable | Dependency injection |
| dio + interceptors | HTTP client with auth refresh |
| flutter_secure_storage | Secure token storage |
| go_router | Declarative routing with guards |
| dartz | Functional error handling (Either) |
| freezed | Immutable data classes |