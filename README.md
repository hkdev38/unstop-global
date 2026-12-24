# Unstop Global 🌍

### AI-Native Cross-Border Hackathon Team Formation & Collaboration Platform

<p align="center">
  <a href="https://unstop-global.serverpod.space">Live Demo</a> ·
  <a href="https://unstop-global.api.serverpod.space">Backend API</a> ·
  <a href="https://github.com/hkdev38/unstop-global">GitHub Repository</a>
</p>

**Unstop Global** is a full-stack platform designed to simplify international hackathon collaboration through algorithmic team matching, developer skill clustering, regulatory information retrieval, multilingual translation, and currency conversion.

Built using **Flutter, Dart and Serverpod**, the platform combines algorithmic decision-support systems with a unified cloud-deployed backend.

---

## 1. The Problem

International hackathon participation introduces several challenges:

- **Timezone incompatibility:** Developers across countries struggle to find overlapping collaboration hours.
- **Skill imbalance:** Teams often lack complementary technical roles.
- **Regulatory uncertainty:** International participants need information about taxes, visas and intellectual property.
- **Language barriers:** Cross-border communication can become difficult.
- **Currency uncertainty:** International prize pools require currency conversion.

Unstop Global brings these challenges into one integrated platform.

## 2. Core Features

| Feature | Implementation |
|---|---|
| Team Matchmaking | Weighted compatibility scoring |
| Developer Clustering | K-Means algorithm |
| Regulatory Assistant | Lexical cosine-similarity retrieval |
| Pitch Translation | MyMemory API |
| Currency Conversion | Frankfurter API |
| Backend | Serverpod RPC |
| Frontend | Flutter Web |

### Application Modules

**01. Supervised Match**

Ranks potential teammates using role complementarity, timezone overlap, win-rate values and skill balance.

**02. K-Means Clusters**

Groups developers into three technical cohorts using AI, Web and Design skill vectors.

**03. RAG Tax/Visa**

Retrieves relevant information from curated regulatory documents and provides source references.

**04. Live Pitch & FX**

Translates English pitches into supported languages and converts international prize amounts into INR.

---

## 3. Live Application

**Explore the deployed application:**

https://unstop-global.serverpod.space

## Application Screenshots

### Supervised Match
![Supervised Match](assets/screenshots/supervised-match.png)

### K-Means Clusters
![K-Means Clusters](assets/screenshots/kmeans-clusters.png)

### RAG Tax/Visa
![RAG Tax Visa](assets/screenshots/rag-tax-visa.png)

### Live Pitch & FX
![Live Pitch FX](assets/screenshots/live-pitch-fx.png)

## 4. System Architecture

Unstop Global follows a three-package architecture:

- **Flutter:** User interface and application interaction.
- **Serverpod Client:** Generated, type-safe RPC communication.
- **Serverpod Server:** Backend business logic, algorithms and external API integration.

### Architecture Diagram

```mermaid
flowchart TD
    U[User]
    F[Flutter Web Application]
    C[Serverpod Client]
    S[Serverpod Backend]
    
    U --> F
    F --> C
    C --> S

    S --> A[Team Synergy]
    S --> B[K-Means Clustering]
    S --> D[Compliance Retrieval]
    S --> E[External API Integration]

    E --> M[MyMemory API]
    E --> X[Frankfurter API]
```

### Technology Stack

| Technology | Purpose |
|---|---|
| Dart | Application and backend language |
| Flutter Web | Frontend |
| Serverpod | Backend framework |
| Serverpod Client | Type-safe communication |
| package:http | External HTTP requests |
| MyMemory | Translation |
| Frankfurter | Exchange rates |
| Serverpod Cloud | Deployment |

---

## 5. Mathematical Foundations

The project implements numerical and retrieval-based techniques directly in Dart.

### 5.1 Timezone Compatibility

The prototype estimates overlapping collaboration hours using:

\[
O=\max(0,12-|TZ_u-TZ_d|)
\]

Where:

- \(TZ_u\): User timezone offset.
- \(TZ_d\): Developer timezone offset.

This is a simplified compatibility heuristic, not a precise working-schedule calculation.

### 5.2 Team Synergy Scoring

The compatibility score combines four weighted factors:

\[
S=0.40R+0.30T+0.20W+0.10B
\]

Where:

- \(R\): Role complementarity.
- \(T\): Normalized timezone overlap.
- \(W\): Historical win-rate value.
- \(B\): Average skill balance.

The final displayed score is:

\[
Score=clamp(round(100S),55,98)
\]

This is a heuristic weighted scoring system, not a trained supervised learning model.

### 5.3 K-Means Clustering

Developer profiles are represented as:

\[
X_i=[AI_i,Web_i,Design_i]
\]

Euclidean distance determines cluster assignments:

\[
d(X,C)=\sqrt{\sum_{j=1}^{3}(X_j-C_j)^2}
\]

The current implementation uses three clusters and 12 iterations.

### 5.4 Lexical Retrieval

The compliance assistant uses term-frequency vectors and cosine similarity:

\[
Cosine(q,d)=\frac{q\cdot d}{\|q\|\|d\|}
\]

The highest-scoring policy document is returned with its source reference.

**Note:** This implementation uses lexical retrieval rather than neural embedding-based retrieval.

---

## 6. Backend & RPC Design

Backend implementation:

`unstop_global_server/lib/src/endpoints/global_endpoint.dart`

| Endpoint | Responsibility |
|---|---|
| `joinGlobalPool` | Developer onboarding |
| `predictTeamSynergy` | Compatibility scoring |
| `runKMeansClustering` | Developer clustering |
| `queryComplianceRAG` | Policy retrieval |
| `liveTranslateAndConvert` | Translation and currency conversion |

The backend executes application logic through Serverpod endpoints.

External HTTP integrations use asynchronous requests with five-second timeouts and exception handling.

---

## 7. Data & Persistence

The current prototype maintains:

- Six initial developer profiles.
- An in-memory developer collection.
- Three curated regulatory policy documents.

Developer profiles are maintained using an in-memory static list.

**Current trade-off:** This simplifies the prototype architecture but does not provide durable persistence across backend restarts or redeployments.

Custom persistent developer database tables are not currently implemented.

---

## 8. Deployment

The application is deployed using Serverpod Cloud.

| Component | URL |
|---|---|
| Web Application | https://unstop-global.serverpod.space |
| Backend API | https://unstop-global.api.serverpod.space |

### Deployment Workflow

```mermaid
flowchart TD
    A[Source Code]
    B[Serverpod Generate]
    C[Flutter Web Build]
    D[Serverpod Cloud Deploy]
    E[Live Application]

    A --> B --> C --> D --> E
```

---

## 9. Local Development

### Prerequisites

- Flutter SDK
- Dart SDK
- Serverpod CLI
- Git
- Docker Desktop, if using local database services

### Clone Repository

```bash
git clone https://github.com/hkdev38/unstop-global.git

cd unstop-global
```

### Install Backend Dependencies

```bash
cd unstop_global_server

dart pub get

serverpod generate
```

### Start Backend

Configure local Serverpod services and configuration files, then run:

```bash
dart bin/main.dart --apply-migrations
```

### Start Flutter Application

Open another terminal:

```bash
cd unstop_global_flutter

flutter pub get

flutter run -d chrome
```

For local development, configure the Flutter client to use the local backend endpoint.

---

## 10. Security & Reliability

Current implementation considerations:

- HTTPS for deployed communication.
- Sensitive configuration exclusions through Git ignore rules.
- External HTTP timeout handling.
- Exception handling for external API calls.

### Current Security Limitations

- Authentication is not enforced on public prototype endpoints.
- Rate limiting is not implemented.
- Production-grade authorization requires further development.

The project is a hackathon prototype and is not yet production-hardened.

---

## 11. Evaluation & Limitations

Current functional validation covers:

- Developer onboarding.
- Dynamic compatibility recalculation.
- K-Means cluster generation.
- Regulatory document retrieval.
- External translation integration.
- Currency conversion.

No formal load-testing or latency benchmark suite has been conducted.

### Known Limitations

| Area | Limitation |
|---|---|
| Storage | In-memory profiles |
| Retrieval | Small lexical document corpus |
| Matchmaking | Manually defined scoring weights |
| Security | No enforced authentication |
| Performance | No formal load benchmarks |

---

## 12. Future Research Directions

Potential directions for further engineering:

1. **Persistent Infrastructure:** PostgreSQL integration through Serverpod.
2. **Data-Driven Matchmaking:** Train ranking models using historical collaboration outcomes.
3. **Hybrid RAG:** Combine BM25 and dense vector retrieval.
4. **Explainable Recommendations:** Investigate the contribution of individual compatibility features.
5. **Identity Verification:** Explore GitHub OAuth and evidence-based skill verification.
6. **System Reliability:** Add authentication, rate limiting and automated integration tests.

These are proposed improvements, not implemented capabilities.

---

## 13. Repository Structure

```text
unstop-global/
│
├── .github/
├── .vscode/
│
├── unstop_global_client/
│
├── unstop_global_flutter/
│   └── lib/
│       └── main.dart
│
├── unstop_global_server/
│   ├── lib/
│   │   └── src/
│   │       └── endpoints/
│   │           └── global_endpoint.dart
│   ├── config/
│   ├── web/
│   └── bin/
│
├── AGENTS.md
├── pubspec.yaml
└── pubspec.lock
```

---

## 14. Author

**Harshit Khandelwal**

Contributions:

- System architecture and design.
- Flutter Web development.
- Dart and Serverpod backend.
- Algorithmic matchmaking and clustering.
- Retrieval implementation.
- External API integrations.
- Cloud deployment.

## 15. Acknowledgements

- EchoVerse 2026 and Echo Engineers.
- Serverpod Community.
- Flutter and Dart Communities.
- MyMemory Translation API.
- Frankfurter Exchange Rate API.

## 16. License

No LICENSE file is currently included. All rights remain with the author unless an explicit license is added.

---

<p align="center">

**Unstop Global**

*Engineering smarter cross-border collaboration.*

</p>
