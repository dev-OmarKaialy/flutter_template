---
name: flutter-clean-architecture-bloc-workflow
description: Implements a new Flutter feature end-to-end following this project's Clean Architecture pattern (Data/Domain/Presentation layers, BLoC/Cubit state management, injectable DI, quicktype-generated models, Either<Failure,T> error handling). Use whenever adding a new feature backed by an API endpoint, or refactoring an existing feature to match this structure.
---
# Flutter Feature Workflow (Clean Architecture + BLoC)

## Contents
- [1. RULES](#1-rules)
- [2. WORKFLOW](#2-workflow)
- [3. VALIDATION](#3-validation)
- [Task Progress Checklist](#task-progress-checklist)
- [Data Flow Rule](#data-flow-rule)

---

# 1. RULES

These rules apply before and during every step of the workflow. They exist to stop the agent from inventing plausible-but-wrong code.

## 1.1 Inspect existing code first

Before creating or modifying any file:
1. Look for a similar existing feature under `lib/features/` and open its full layer stack (datasource → repository → usecase → bloc → page).
2. Check the relevant endpoint's existing usage in `api_variables.dart`, if it already exists partially.
3. Check an existing Bloc/Cubit for the exact `RequestStatus` handling style currently in use.
4. Check `injection.config.dart` (or the DI setup file) to confirm how similar classes are currently registered.
5. Follow the patterns actually found in the codebase over what's written in this file if the two ever disagree — this document describes the intended pattern, but the live code is the source of truth. Flag the discrepancy instead of silently picking one.

## 1.2 Never invent API contracts

Never invent, guess, or assume:
- endpoint paths or HTTP methods
- request body fields or query parameters
- response field names, types, or nesting
- which fields are nullable vs required

If the exact request/response shape is not known, **ask for a real sample JSON response (or request payload)** before writing the Model, Datasource, or Repository. Do not proceed with a "reasonable guess" version of the model — this produces silent runtime mismatches with the real API.

## 1.3 Architecture dependency rule (as actually applied in this project)

Standard Clean Architecture typically separates Domain **Entities** from Data **Models**, with the Data Repository mapping Model → Entity so Domain stays fully independent of Data's shape.

**This project intentionally simplifies that**: there is no separate Entity layer. The `<Feature>Model` (from Step 2) is used directly as the return type across Domain contracts, UseCases, and Bloc state — i.e. `Future<Either<Failure, <Feature>Model>>` in the Domain repository contract.

This means Domain technically references a type defined in the Data layer. That is a deliberate, accepted tradeoff in this codebase to avoid duplicate Model/Entity boilerplate — not an accident to "fix" by adding an Entity layer. Do not introduce a separate Entity class unless explicitly asked to.

What Domain still must never do: import Dio, Flutter widgets, or any HTTP/UI package. The `Either<Failure, T>` / `UseCase` / `Repository` contracts stay pure Dart.

---

# 2. WORKFLOW

## Naming Conventions

| Layer | Artifact | Pattern | Example |
|---|---|---|---|
| Data | Model | `<Feature>Model` | `AsmaaAllahModel` |
| Data | Remote Datasource (abstract) | `Remote<Feature>Datasource` | `RemoteAsmaaDatasource` |
| Data | Remote Datasource (impl) | `Remote<Feature>DatasourceImpl` | `RemoteAsmaaDatasourceImpl` |
| Data | Repository (impl) | `<Feature>RepositoryImpl` | `AsmaaAllahRepositoryImpl` |
| Domain | Repository (contract) | `<Feature>Repository` | `AsmaaAllahRepository` |
| Domain | UseCase | `<Verb><Feature>Usecase` — verb matches the actual operation (`Get`, `Post`, `Create`, `Update`, `Delete`, `Submit`, `Upload`, ...) | `GetAsmaaAllahUsecase`, `SubmitFormUsecase`, `DeleteItemUsecase` |
| Presentation | Event | `<Verb><Feature>Event` (mirrors the UseCase verb) | `GetAsmaaAllahEvent`, `SubmitFormEvent` |
| Presentation | State | `<Feature>State` | `AsmaaAllahState` |
| Presentation | Bloc | `<Feature>Bloc` | `AsmaaAllahBloc` |
| Presentation | Page | `<Feature>Screen` / `<Feature>Page` | `AsmaaAllahScreen` |

File naming: always `snake_case` matching the class name (e.g. `asmaa_allah_remote_datasource.dart`).

## Project Structure

```text
lib/
├── core/
│   ├── constants/
│   ├── extensions/
│   ├── services/                      # get_it / injectable (dependencies.dart)
│   ├── theme/
│   ├── usecase/                       # UseCase<T, Params>, NoParams
│   ├── utils/
│   │   ├── type_defs.dart             # FromJson<T>, ParamsMap, BodyMap
│   │   └── request_status.dart
│   ├── widgets/
│   └── unified_api/
│       ├── api_variables.dart         # All endpoint URIs, one function per endpoint
│       ├── dio/
│       │   ├── api_client.dart        # Shared Dio wrapper
│       │   ├── logger_interceptor.dart
│       │   └── register_module.dart
│       └── error/
│           ├── api_handeler_manager.dart  # wrapHandlingApi (datasource)
│           ├── error_handeler.dart        # wrapHandling (repository)
│           ├── error_model.dart
│           └── failure.dart
└── features/
    └── <feature_name>/
        ├── data/
        │   ├── datasources/
        │   │   └── <feature>_remote_datasource.dart
        │   ├── models/
        │   │   └── <feature>_model.dart
        │   └── repositories/
        │       └── <feature>_repository_impl.dart
        ├── domain/
        │   ├── repositories/
        │   │   └── <feature>_repository.dart
        │   └── usecases/
        │       └── <verb>_<feature>_usecase.dart
        └── presentation/
            ├── bloc/
            │   ├── <feature>_bloc.dart
            │   ├── <feature>_event.dart
            │   └── <feature>_state.dart
            └── pages/
                └── <feature>_screen.dart

test/                                  # project-root tests (not under lib/)
└── features/
    └── <feature_name>/
        ├── data/
        │   └── repositories/
        │       └── <feature>_repository_impl_test.dart
        ├── domain/
        │   └── usecases/
        │       └── <verb>_<feature>_usecase_test.dart
        └── presentation/
            └── bloc/
                └── <feature>_bloc_test.dart
```

## Core Typedefs

Defined in `lib/core/utils/type_defs.dart`:

```dart
typedef FromJson<T> = T Function(String json);
typedef ParamsMap = Map<String, String?>?;
typedef BodyMap = Map<String, dynamic>;
```

- `ParamsMap` — used for query parameters on GET-style endpoint URIs.
- `BodyMap` — used for request bodies on POST/PUT/PATCH endpoints.
- `FromJson<T>` — a function signature passed to `wrapHandlingApi` to parse the **raw response string** into a model (matches the top-level `<model>FromJson(String)` function quicktype generates).

## 2.1 Step 1 — Register the Endpoint

Per RULE 1.2: confirm the endpoint path, method, and a real sample response before writing this.

Add a new function to `lib/core/unified_api/api_variables.dart`. One function per endpoint, returns a `Uri`. GET, POST, and PUT endpoints all follow the same shape:

```dart
Uri get<Feature>Uri({ParamsMap? params}) =>
    _mainUri(path: '<endpoint-path>/', queryParameters: params);
```

Example from the codebase:
```dart
Uri getAsmaaAllahUri({ParamsMap? params}) =>
    _mainUri(path: 'asmaa-allah/', queryParameters: params);
```

Notes:
- One base URL for the whole project — `_mainUri` handles the host/prefix, you only supply the path.
- Never hardcode the endpoint path anywhere else — always reference this function from the datasource.
- For POST/PUT endpoints that need a body, the datasource passes a `BodyMap` separately to `ApiClient` — the URI function itself stays the same shape (`params` for query string only).

## 2.2 Step 2 — Generate the Model (quicktype, not Freezed)

1. Get a real sample JSON response from the API (Postman/Bruno or browser). **Do not fabricate this JSON** (RULE 1.2).
2. Paste it into [quicktype.io](https://app.quicktype.io/), target language **Dart**, default output (`dart:convert`-based, `fromJson`/`toJson`).
3. Copy the generated code into `data/models/<feature>_model.dart`.
4. Do **not** rename fields — keep them exactly as returned by the API.
5. Nested objects become their own classes in the same file (e.g. `Data`, `User` nested under `RegisterModel`) — do not split into separate files.
6. Fields with unpredictable/nullable type from the API stay `dynamic` as generated — do not force a type unless you've manually verified the API contract.
7. No `build_runner` step is needed for models — this is a build_runner-free layer, unlike DI (Step 9).

### Generated shape (reference)

```dart
import 'dart:convert';

<Feature>Model <feature>ModelFromJson(String str) => <Feature>Model.fromJson(json.decode(str));
String <feature>ModelToJson(<Feature>Model data) => json.encode(data.toJson());

class <Feature>Model {
    final String someField;
    <Feature>Model({ required this.someField });

    <Feature>Model copyWith({ String? someField }) =>
        <Feature>Model(someField: someField ?? this.someField);

    factory <Feature>Model.fromJson(Map<String, dynamic> json) => <Feature>Model(
        someField: json["someField"],
    );

    Map<String, dynamic> toJson() => {
        "someField": someField,
    };
}
```

## 2.3 Step 3 — Remote Datasource

`data/datasources/remote_<feature>_datasource.dart`

```dart
abstract class Remote<Feature>Datasource {
  Future<<Feature>Model> get<Feature>();
}

@Injectable(as: Remote<Feature>Datasource)
class Remote<Feature>DatasourceImpl implements Remote<Feature>Datasource {
  Remote<Feature>DatasourceImpl(this.dio, this.apiVariables);

  final ApiClient dio;
  final ApiVariables apiVariables;

  @override
  Future<<Feature>Model> get<Feature>() async {
    return await wrapHandlingApi(
      tryCall: () async => await dio.get(apiVariables.get<Feature>Uri()),
      jsonConvert: <feature>ModelFromJson,
    );
  }
}
```

For POST with a body, add a `BodyMap` parameter and pass it to `dio.post(uri, data: body)`.

## 2.4 Step 4 — Domain Repository (contract)

`domain/repositories/<feature>_repository.dart` — pure Dart, no Dio import. Returns the Model directly per RULE 1.3.

```dart
abstract class <Feature>Repository {
  Future<Either<Failure, <Feature>Model>> get<Feature>();
}
```

## 2.5 Step 5 — Repository Implementation

`data/repositories/<feature>_repository_impl.dart`

```dart
@Injectable(as: <Feature>Repository)
class <Feature>RepositoryImpl implements <Feature>Repository {
  <Feature>RepositoryImpl(this.datasource);

  final Remote<Feature>Datasource datasource;

  @override
  Future<Either<Failure, <Feature>Model>> get<Feature>() async {
    return await wrapHandling(
      tryCall: () async => await datasource.get<Feature>(),
    );
  }
}
```

Repository never touches Dio directly — only the Datasource.

## 2.6 Step 6 — UseCase

`domain/usecases/get_<feature>_usecase.dart`

```dart
@injectable
class Get<Feature>Usecase implements UseCase<<Feature>Model, NoParams> {
  Get<Feature>Usecase(this.repo);

  final <Feature>Repository repo;

  @override
  Future<Either<Failure, <Feature>Model>> call(NoParams params) async {
    return await repo.get<Feature>();
  }
}
```

If the call needs arguments, replace `NoParams` with a dedicated `Params` class (a simple Dart class holding the required fields), and change the verb prefix to match the operation (`Submit`, `Delete`, `Upload`, etc.).

## 2.7 Step 7 — BLoC

`presentation/bloc/<feature>_event.dart`
```dart
sealed class <Feature>Event {}

class Get<Feature>Event extends <Feature>Event {}
```

`presentation/bloc/<feature>_state.dart`
```dart
class <Feature>State {
  final RequestStatus status;
  final <Feature>Model? data;
  final String? errorMessage;

  const <Feature>State({
    this.status = RequestStatus.init,
    this.data,
    this.errorMessage,
  });

  <Feature>State copyWith({
    RequestStatus? status,
    <Feature>Model? data,
    String? errorMessage,
  }) => <Feature>State(
    status: status ?? this.status,
    data: data ?? this.data,
    errorMessage: errorMessage ?? this.errorMessage,
  );
}
```

`presentation/bloc/<feature>_bloc.dart`
```dart
@lazySingleton
class <Feature>Bloc extends Bloc<<Feature>Event, <Feature>State> {
  <Feature>Bloc(this.usecase) : super(const <Feature>State()) {
    on<Get<Feature>Event>(_onGet);
  }

  final Get<Feature>Usecase usecase;

  Future<void> _onGet(Get<Feature>Event event, Emitter<<Feature>State> emit) async {
    emit(state.copyWith(status: RequestStatus.loading));
    final result = await usecase(NoParams());
    result.fold(
      (failure) => emit(state.copyWith(status: RequestStatus.failed, errorMessage: failure.message)),
      (data) => emit(state.copyWith(status: RequestStatus.success, data: data)),
    );
  }
}
```

State handling in the UI covers four cases:
- **loading** — `RequestStatus.loading` (and `init`)
- **error** — `RequestStatus.failed`
- **empty** — `RequestStatus.success` but the returned data is an empty list/null
- **data** — `RequestStatus.success` with non-empty data

## 2.8 Step 8 — Page

`presentation/pages/<feature>_screen.dart`

```dart
class <Feature>Screen extends StatefulWidget {
  const <Feature>Screen({super.key});

  @override
  State<<Feature>Screen> createState() => _<Feature>ScreenState();
}

class _<Feature>ScreenState extends State<<Feature>Screen> {
  @override
  void initState() {
    super.initState();
    getIt<<Feature>Bloc>().add(Get<Feature>Event());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<<Feature>Bloc, <Feature>State>(
        bloc: getIt<<Feature>Bloc>(),
        builder: (context, state) {
          switch (state.status) {
            case RequestStatus.init:
            case RequestStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case RequestStatus.failed:
              return Center(child: Text(state.errorMessage ?? 'error'.tr()));
            case RequestStatus.success:
              if (state.data == null /* or list is empty */) {
                return Center(child: Text('no_data'.tr()));
              }
              return const SizedBox(); // build UI from state.data
          }
        },
      ),
    );
  }
}
```

## 2.9 Step 9 — Testing

Add tests mirroring the feature's layers under `test/features/<feature_name>/`:

- **Repository test** — mock the Datasource, verify `Either.Right` on success and `Either.Left(Failure)` on thrown exceptions.
- **UseCase test** — mock the Repository, verify the UseCase simply delegates and returns what the repository returns.
- **Bloc test** — use `bloc_test`, mock the UseCase, verify the state sequence `[loading, success]` and `[loading, failed]` for the success/failure paths.

```dart
// Example shape (Bloc test)
blocTest<<Feature>Bloc, <Feature>State>(
  'emits [loading, success] when usecase succeeds',
  build: () {
    when(() => mockUsecase(any())).thenAnswer((_) async => Right(t<Feature>Model));
    return <Feature>Bloc(mockUsecase);
  },
  act: (bloc) => bloc.add(Get<Feature>Event()),
  expect: () => [
    predicate<<Feature>State>((s) => s.status == RequestStatus.loading),
    predicate<<Feature>State>((s) => s.status == RequestStatus.success && s.data == t<Feature>Model),
  ],
);
```

Use `mocktail` for mocks and `bloc_test` for the Bloc test, consistent with the rest of the project.

## 2.10 Step 10 — Regenerate DI

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

`configureDependencies()` in `main.dart` picks up the new `@Injectable`/`@injectable`/`@lazySingleton` registrations automatically — no manual `getIt.registerX(...)` needed.

## 2.11 Step 11 — Wire Navigation

Add the screen either as the `home` in `app.dart`, or add a navigation entry point (drawer/button) from an existing screen — matching the pattern of `TasbihScreen` linking to `AsmaaAllahScreen`.

---

# 3. VALIDATION

Before considering the feature complete, verify all of the following:

- [ ] `flutter analyze` — no errors or new warnings introduced.
- [ ] `dart format .` — code is formatted.
- [ ] `flutter pub run build_runner build --delete-conflicting-outputs` — runs clean, no conflicting outputs left unresolved.
- [ ] DI verification — the new Datasource/Repository/UseCase/Bloc actually appear registered (check `injection.config.dart` or run the app and confirm `getIt<...>()` resolves without a "not registered" error).
- [ ] API request verification — trigger the feature against the real backend (or Postman/Bruno) and confirm the request shape (path, method, params/body) matches what was implemented.
- [ ] Success state verified — UI renders correctly with real non-empty data.
- [ ] Error state verified — UI renders correctly when the API call fails (e.g. force a network error or 4xx/5xx).
- [ ] Empty state verified — UI renders the "no data" case correctly when the API returns an empty list/null.
- [ ] Tests pass — `flutter test` for the new Repository/UseCase/Bloc tests.

If any item fails, fix it before marking the feature done — do not defer validation to "later."

---

## Task Progress Checklist

Copy this checklist at the start of implementing any new feature, and check off each item as it's completed:

- [ ] **RULES:** Inspected existing similar feature(s) and confirmed the real API contract (sample JSON) before writing any code.
- [ ] **Step 1:** Register the endpoint in `api_variables.dart`.
- [ ] **Step 2:** Get a real API response sample and generate the model via quicktype.
- [ ] **Step 3:** Implement the Remote Datasource (abstract + impl, `@Injectable`).
- [ ] **Step 4:** Define the Domain Repository contract (abstract, no Dio).
- [ ] **Step 5:** Implement the Repository (`@Injectable`, `Either<Failure, T>`).
- [ ] **Step 6:** Implement the UseCase (`@injectable`, `UseCase<T, Params/NoParams>`).
- [ ] **Step 7:** Implement Event / State / Bloc (`@lazySingleton`, `RequestStatus`).
- [ ] **Step 8:** Implement the Page (`getIt` in `initState`, `BlocBuilder`, 4 UI states).
- [ ] **Step 9:** Write Repository/UseCase/Bloc tests.
- [ ] **Step 10:** Run `build_runner` to regenerate DI registrations.
- [ ] **Step 11:** Wire navigation (home or entry point from another screen).
- [ ] **VALIDATION:** Ran through the full Validation checklist in §3.

*Feedback loop:* if `build_runner` fails or a registration is missing, fix the annotation/import and re-run Step 10 before moving on.

## Data Flow Rule

```
Screen  →  Event  →  Bloc  →  UseCase  →  Repository  →  DataSource  →  API
                ←  State  ←  Either   ←  Model/Failure ←  JSON
```
