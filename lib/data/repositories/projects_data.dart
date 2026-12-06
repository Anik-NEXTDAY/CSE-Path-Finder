import '../models/project_idea.dart';

class ProjectsData {
  static const List<ProjectIdea> projects = [
    ProjectIdea(
      id: 'proj_hospital_triage',
      title: 'Interoperable Hospital Patient Triage & EHR System',
      track: 'HealthTech & Software Engineering',
      level: 'Intermediate',
      overview: 'Develop a web-based clinical triage portal where triage nurses enter incoming patient vitals, calculate emergency severity scores, and export standardized HL7 FHIR patient observation records.',
      learningObjectives: [
        'Understand healthcare data interoperability and standard JSON FHIR formats',
        'Build a real-time reactive clinical dashboard with alert thresholds',
        'Implement role-based access control (Triage Nurse vs Attending Physician)',
      ],
      requiredSkills: ['RESTful API Design', 'Relational Database (PostgreSQL)', 'Frontend UI/State Management', 'HL7 FHIR Schema Basics'],
      recommendedTechnologies: ['Flutter (Web/Mobile) or React', 'FastAPI or Spring Boot', 'PostgreSQL', 'Docker'],
      expectedOutcome: 'A clean, responsive medical interface that calculates automatic pediatric/adult triage flags (Red/Yellow/Green) and stores encrypted clinical records.',
      implementationMilestones: [
        'Milestone 1: Database schema for Patients, Encounters, and Vital Signs observations',
        'Milestone 2: Backend REST endpoints with validation for blood pressure, SpO2, and pulse',
        'Milestone 3: Automated triage calculation engine flagging patients in critical danger',
        'Milestone 4: Export feature producing standardized FHIR Patient & Observation JSON',
      ],
      possibleExtensions: [
        'Integrate WebSockets to push live ambulance telemetry to the emergency ward display',
        'Add SMS notifications to on-call doctors when a Level-1 critical patient arrives',
      ],
      portfolioPresentationGuidance: 'Highlight your understanding of domain regulations (HIPAA/GDPR principles), show screenshots of both nurse and physician views, and link the GitHub repository with a clear system architecture diagram.',
      industryContext: 'Directly relevant to Hospital Information Systems, Clinical Informatics, and Digital Health startups.',
    ),
    ProjectIdea(
      id: 'proj_fintech_ledger',
      title: 'Double-Entry Accounting & Digital Wallet Core',
      track: 'FinTech & Backend Engineering',
      level: 'Advanced',
      overview: 'Build an ultra-reliable financial transaction engine supporting double-entry bookkeeping, atomic transfers between digital accounts, and strict anti-race-condition protections.',
      learningObjectives: [
        'Master transactional atomicity and isolation levels in relational SQL',
        'Implement idempotency keys to prevent duplicate payments on unstable mobile networks',
        'Build immutable audit logs where balances can only be derived from historical entries',
      ],
      requiredSkills: ['High-Concurrency Backend Programming (Go, Java, or C#)', 'Strict SQL Transactions & Locks', 'Event Logging & Message Queues'],
      recommendedTechnologies: ['Go (Golang)', 'PostgreSQL', 'Redis (Distributed locks)', 'Docker'],
      expectedOutcome: 'A transaction engine capable of processing 1,000+ simultaneous wallet transfers per second without a single balance discrepancy or race condition.',
      implementationMilestones: [
        'Milestone 1: Relational double-entry schema (Accounts, Entries, Transactions)',
        'Milestone 2: Concurrency testing with 100 concurrent threads transferring money',
        'Milestone 3: Idempotency middleware caching request keys in Redis',
        'Milestone 4: Automated end-of-day ledger reconciliation script',
      ],
      possibleExtensions: [
        'Integrate simulated SMS webhook notification queue using RabbitMQ',
        'Build a fraud-detection rule engine flagging transactions with velocity anomalies',
      ],
      portfolioPresentationGuidance: 'Include load test benchmarks (e.g. k6 results), explain how you prevented deadlocks and race conditions, and show your clean database schema.',
      industryContext: 'Directly applicable to Mobile Financial Services (bKash/Nagad), Commercial Banks, and Payment Gateways.',
    ),
    ProjectIdea(
      id: 'proj_cyber_honeypot',
      title: 'SSH Honeypot & Geo-Threat Intelligence Dashboard',
      track: 'Cybersecurity',
      level: 'Intermediate',
      overview: 'Deploy a simulated vulnerable SSH decoy server that lures automated internet bots, logs passwords and usernames attempted by attackers, and displays attacker locations on an interactive world map.',
      learningObjectives: [
        'Understand automated brute-force attacks and network socket listeners',
        'Parse unstructured authentication attempts into structured forensic data',
        'Enrich IP addresses with GeoIP metadata and threat intelligence databases',
      ],
      requiredSkills: ['Python Scripting', 'Network Sockets & SSH Protocol', 'Data Visualization', 'Linux Security'],
      recommendedTechnologies: ['Python (Paramiko / Cowrie)', 'GeoLite2 City DB', 'Flask / FastAPI', 'Leaflet.js / OpenStreetMap'],
      expectedOutcome: 'A running decoy service that safely traps automated attackers and plots real-time attack vectors on a world map.',
      implementationMilestones: [
        'Milestone 1: Mock SSH server in Python that accepts any connection and logs credentials',
        'Milestone 2: IP enrichment script looking up country, ISP, and autonomous system (ASN)',
        'Milestone 3: Web dashboard with real-time attack counter and geographic map pins',
        'Milestone 4: Export weekly threat report summarizing top 10 targeted usernames and passwords',
      ],
      possibleExtensions: [
        'Send automated alert webhooks to Discord/Telegram when an attacker from a specific country connects',
        'Automate firewall block rules on the production host using logged attacker IPs',
      ],
      portfolioPresentationGuidance: 'Write a comprehensive threat intelligence report analyzing the data gathered over 7 days, demonstrating your investigative analytical mindset.',
      industryContext: 'Essential skill set for Security Operations Centers (SOC), Threat Intelligence, and Network Defense.',
    ),
    ProjectIdea(
      id: 'proj_agritech_vision',
      title: 'Mobile Crop Leaf Disease Diagnostics with On-Device AI',
      track: 'AgriTech & Machine Learning',
      level: 'Intermediate',
      overview: 'Train a lightweight Convolutional Neural Network (MobileNetV3) on crop leaf diseases (e.g. Rice Blast, Bacterial Blight) and deploy it inside a cross-platform Flutter app running offline on low-cost smartphones.',
      learningObjectives: [
        'Train and fine-tune computer vision classification models with PyTorch',
        'Quantize models to TensorFlow Lite / ONNX for efficient mobile inference',
        'Build offline-first mobile user interfaces for rural users with localized Bangla instructions',
      ],
      requiredSkills: ['PyTorch / TensorFlow', 'Model Quantization (TFLite/INT8)', 'Flutter / Dart Mobile Development', 'Image Preprocessing'],
      recommendedTechnologies: ['PyTorch', 'TensorFlow Lite', 'Flutter', 'Google Colab / Kaggle'],
      expectedOutcome: 'A functioning smartphone app where a farmer photographs a diseased plant leaf and instantly receives diagnostic advice in under 200ms without internet.',
      implementationMilestones: [
        'Milestone 1: Dataset collection and image data augmentation (rotation, blur, lighting)',
        'Milestone 2: Model training reaching 95%+ validation accuracy across 5 disease classes',
        'Milestone 3: Model quantization to INT8 reducing model file size below 5MB',
        'Milestone 4: Flutter mobile app integration with camera capture and localized remedy guide',
      ],
      possibleExtensions: [
        'Add GPS location tagging to map disease outbreaks across agricultural districts',
        'Add audio readout of remedies in conversational Bengali for low-literacy farmers',
      ],
      portfolioPresentationGuidance: 'Record a 60-second video demo showing instant on-device camera inference in airplane mode to prove true offline capability.',
      industryContext: 'Directly aligns with Agricultural Technology, Precision Farming, and Edge Computing.',
    ),
  ];
}
