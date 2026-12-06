import '../models/quiz_question.dart';
import '../models/career_recommendation.dart';

class QuizData {
  static const List<QuizQuestion> questions = [
    QuizQuestion(
      id: 'q1_problem_style',
      title: 'When confronted with a difficult puzzle or project, what task excites you most?',
      category: 'Problem-Solving Preference',
      helperContext: 'Think about what you naturally gravitate toward when working without supervision.',
      options: [
        QuizOption(
          text: 'Building a working tool or interactive app that other people can immediately see, touch, and use.',
          description: 'You enjoy turning ideas into concrete, interactive software products.',
          traitWeights: {'software': 4, 'management': 2},
        ),
        QuizOption(
          text: 'Investigating complex data, discovering hidden statistical patterns, or training predictive algorithms.',
          description: 'You enjoy mathematics, statistical discovery, and algorithmic deduction.',
          traitWeights: {'aiData': 4, 'research': 3},
        ),
        QuizOption(
          text: 'Understanding how systems can be broken into, finding security loopholes, and figuring out how to defend them.',
          description: 'You have an adversarial curiosity and enjoy investigative security puzzles.',
          traitWeights: {'cybersecurity': 4, 'infraDevops': 2},
        ),
        QuizOption(
          text: 'Automating complex workflows, wiring together networks, servers, and ensuring everything runs with 100% uptime.',
          description: 'You enjoy infrastructure, high-availability piping, and automated deployments.',
          traitWeights: {'infraDevops': 4, 'software': 2},
        ),
        QuizOption(
          text: 'Applying technology directly into biological DNA, hospital patient systems, or environmental sensor networks.',
          description: 'You want your code to bridge computing with real physical or life sciences.',
          traitWeights: {'interdisciplinary': 4, 'research': 2},
        ),
      ],
    ),
    QuizQuestion(
      id: 'q2_math_affinity',
      title: 'How do you genuinely feel about mathematics and theoretical abstraction?',
      category: 'Mathematical Affinity',
      helperContext: 'Different tech careers have vastly different mathematical thresholds.',
      options: [
        QuizOption(
          text: 'I love linear algebra, calculus, and probability, and enjoy writing code that models mathematical concepts.',
          description: 'High math affinity; ideal for AI, quantitative finance, and computer graphics.',
          traitWeights: {'aiData': 4, 'research': 4},
        ),
        QuizOption(
          text: 'I am comfortable with discrete math, logic, and algorithms, but prefer practical implementation over pure theory.',
          description: 'Solid logical foundation; ideal for software engineering and systems development.',
          traitWeights: {'software': 4, 'infraDevops': 2},
        ),
        QuizOption(
          text: 'I prefer concrete systems: networking protocols, operating systems internals, and command-line forensics.',
          description: 'Hands-on systems affinity; ideal for cybersecurity and cloud engineering.',
          traitWeights: {'cybersecurity': 4, 'infraDevops': 3},
        ),
        QuizOption(
          text: 'I prefer understanding user psychology, organizational workflows, business rules, and product strategy.',
          description: 'Product and management affinity; ideal for product management and systems analysis.',
          traitWeights: {'management': 4, 'interdisciplinary': 2},
        ),
      ],
    ),
    QuizQuestion(
      id: 'q3_industry_calling',
      title: 'If you were offered an IT leadership role tomorrow, which sector would feel most rewarding to you?',
      category: 'Industry Motivation',
      helperContext: 'Your motivation often dictates long-term career satisfaction and domain expertise.',
      options: [
        QuizOption(
          text: 'Healthcare or Pharmaceutical: Working on life-saving patient records, medical imaging, or genomic drug discovery.',
          description: 'Mission-driven impact in medical informatics or bioinformatics.',
          traitWeights: {'interdisciplinary': 4, 'aiData': 2, 'research': 2},
        ),
        QuizOption(
          text: 'FinTech or Banking: Securing millions of transactions, building payment switches, and preventing fraudulent attacks.',
          description: 'High-stakes transactional reliability and financial security.',
          traitWeights: {'software': 3, 'cybersecurity': 3, 'infraDevops': 2},
        ),
        QuizOption(
          text: 'Modern Tech SaaS / Global Startups: Building fast-paced consumer apps used by millions worldwide.',
          description: 'Product-driven innovation, rapid iteration, and modern developer experience.',
          traitWeights: {'software': 4, 'management': 2},
        ),
        QuizOption(
          text: 'Government, National Defense & Public Service: Protecting national critical infrastructure and e-governance.',
          description: 'Sovereign security, public benefit, and large-scale governance.',
          traitWeights: {'cybersecurity': 3, 'infraDevops': 3, 'management': 2},
        ),
      ],
    ),
    QuizQuestion(
      id: 'q4_daily_workflow',
      title: 'What kind of daily work cadence sounds most appealing to you?',
      category: 'Work Environment Preference',
      helperContext: 'Some roles are quiet deep-focus tasks, while others require continuous collaboration.',
      options: [
        QuizOption(
          text: 'Deep, uninterrupted focus for hours: designing modular code, refactoring logic, and testing edge cases.',
          description: 'Deep individual craft in software development and firmware engineering.',
          traitWeights: {'software': 4, 'aiData': 2},
        ),
        QuizOption(
          text: 'Vigilant investigative work: monitoring feeds, analyzing anomalies, and reacting swiftly when an alarm triggers.',
          description: 'Dynamic operational vigilance in cybersecurity SOCs and SRE infrastructure.',
          traitWeights: {'cybersecurity': 4, 'infraDevops': 3},
        ),
        QuizOption(
          text: 'Research and experimentation: reading papers, formulating hypotheses, running benchmarks, and publishing results.',
          description: 'Scientific and exploratory discovery in academia or industrial R&D.',
          traitWeights: {'research': 4, 'aiData': 3, 'interdisciplinary': 2},
        ),
        QuizOption(
          text: 'Cross-functional bridging: talking to users, doctors, or business leaders to translate problems into technical requirements.',
          description: 'Collaborative strategy in product management, health informatics, and IT consulting.',
          traitWeights: {'management': 4, 'interdisciplinary': 3},
        ),
      ],
    ),
    QuizQuestion(
      id: 'q5_hardware_vs_cloud',
      title: 'How close do you want to be to physical machines and tangible reality?',
      category: 'Physical vs Abstract Preference',
      helperContext: 'Computing spans from microchips and sensors up to distributed global clouds.',
      options: [
        QuizOption(
          text: 'I want to write code that interacts with tangible electronics: microcontrollers, drones, sensors, and chips.',
          description: 'Embedded systems, IoT, robotics, and hardware engineering.',
          traitWeights: {'interdisciplinary': 4, 'infraDevops': 2},
        ),
        QuizOption(
          text: 'I prefer working in the cloud: virtualized server clusters, Kubernetes, and global software networks.',
          description: 'Cloud architecture, DevOps, and scalable distributed backends.',
          traitWeights: {'infraDevops': 4, 'software': 2},
        ),
        QuizOption(
          text: 'I prefer working purely at the application layer: web browsers, smartphones, and slick graphical interfaces.',
          description: 'Frontend, mobile, and user interface software engineering.',
          traitWeights: {'software': 4, 'management': 2},
        ),
        QuizOption(
          text: 'I prefer working with data flows: statistical matrices, embeddings, and machine learning models.',
          description: 'Data science, data engineering, and generative AI.',
          traitWeights: {'aiData': 4, 'research': 2},
        ),
      ],
    ),
  ];

  static List<CareerRecommendation> calculateRecommendations(Map<String, int> scores) {
    // Determine scores for traits
    final softwareScore = scores['software'] ?? 0;
    final aiDataScore = scores['aiData'] ?? 0;
    final cyberScore = scores['cybersecurity'] ?? 0;
    final infraScore = scores['infraDevops'] ?? 0;
    final mgmtScore = scores['management'] ?? 0;
    final researchScore = scores['research'] ?? 0;
    final interScore = scores['interdisciplinary'] ?? 0;

    final List<CareerRecommendation> allPossibilities = [
      CareerRecommendation(
        roleTitle: 'Cybersecurity Analyst / SOC Engineer',
        category: 'Cybersecurity',
        matchPercentage: (cyberScore * 7 + infraScore * 3).clamp(40, 98),
        matchReason: 'You demonstrated strong investigative curiosity, a keen interest in defending critical digital infrastructure, and a natural mindset for anomaly detection and defensive systems.',
        relatedFields: ['Ethical Hacking', 'Digital Forensics', 'Cloud Security', 'DevSecOps'],
        skillsToExplore: ['Wireshark packet analysis', 'Linux server hardening', 'SIEM log analysis (Wazuh/Splunk)', 'OWASP Top 10 vulnerabilities'],
        suggestedPracticalChallenges: [
          'Safe Log Intrusion & Hash Challenge (in CSE Pathfinder)',
          'TryHackMe Pre-Security & SOC Level 1 tracks',
        ],
        academicSubjectsToStrengthen: ['Computer Networks', 'Operating Systems', 'Information Security', 'Cryptography'],
        potentialIndustries: ['Banking & Financial Services', 'Telecommunications', 'Government Defense & CIRT', 'Healthcare Networks'],
        localOpportunitiesSummary: 'Mandatory 24/7 SOC operations across all 60+ commercial banks in Bangladesh, telecom operators (GP, Robi), and government CIRT teams.',
        internationalOpportunitiesSummary: 'Global shortage of 3.5+ million cyber professionals. Strong sponsored immigration routes in Europe, Canada, Australia, and the Middle East.',
      ),
      CareerRecommendation(
        roleTitle: 'Machine Learning / AI Engineer',
        category: 'AI & Data',
        matchPercentage: (aiDataScore * 7 + researchScore * 3).clamp(40, 98),
        matchReason: 'Your answers reflect an enthusiasm for mathematical problem-solving, predictive intelligence, and leveraging large datasets to automate complex real-world decisions.',
        relatedFields: ['Data Science', 'Computer Vision', 'Deep Learning', 'Natural Language Processing'],
        skillsToExplore: ['Python (NumPy, Pandas)', 'PyTorch deep learning', 'Model serving with Docker & FastAPI', 'MLOps pipelines'],
        suggestedPracticalChallenges: [
          'Interactive Classification & Decision Tree Simulator (in CSE Pathfinder)',
          'MNIST digit recognition and Kaggle Tabular Playground',
        ],
        academicSubjectsToStrengthen: ['Linear Algebra', 'Probability & Statistics', 'Machine Learning', 'Artificial Intelligence', 'Algorithms'],
        potentialIndustries: ['FinTech & Algorithmic Trading', 'Healthcare Diagnostics', 'Textile & Garment Quality Vision', 'Autonomous Systems'],
        localOpportunitiesSummary: 'Growing demand in local tech giants (Pathao, bKash, Chaldal), specialized AI R&D labs, and software export firms building computer vision & Bangla NLP.',
        internationalOpportunitiesSummary: 'Premier field for funded MS/PhD assistantships (RA/TA) in USA, Germany, and Canada, as well as high-compensation international tech hiring.',
      ),
      CareerRecommendation(
        roleTitle: 'Full-Stack / Backend Software Engineer',
        category: 'Software & Development',
        matchPercentage: (softwareScore * 7 + mgmtScore * 3).clamp(40, 98),
        matchReason: 'You showed a deep passion for building practical, tangible software that end users interact with, mastering clean architecture, and solving architectural business challenges.',
        relatedFields: ['Mobile Application Development', 'Cloud Computing', 'Database Engineering', 'Software Architecture'],
        skillsToExplore: ['Data Structures & Algorithms', 'Relational Databases (PostgreSQL)', 'Backend Frameworks (Go, Spring Boot, or FastAPI)', 'Docker containerization'],
        suggestedPracticalChallenges: [
          'Interactive SQL Database Simulator (in CSE Pathfinder)',
          'Building a full-stack REST API with JWT authentication',
        ],
        academicSubjectsToStrengthen: ['Data Structures & Algorithms', 'Database Systems', 'Object-Oriented Programming', 'Software Engineering'],
        potentialIndustries: ['Software Product Startups', 'E-Commerce & Retail', 'Banking & Payment Gateways', 'Telemedicine Portals'],
        localOpportunitiesSummary: 'Largest volume of tech jobs in Bangladesh: hundreds of software firms, multinational offshore development centers, and local startups.',
        internationalOpportunitiesSummary: 'Universal global demand. Primary vehicle for skilled worker visas across Europe (Germany, Netherlands, UK), Japan, and North America.',
      ),
      CareerRecommendation(
        roleTitle: 'Cloud Platform & DevOps Engineer',
        category: 'IT Infrastructure & Enterprise',
        matchPercentage: (infraScore * 7 + softwareScore * 3).clamp(40, 98),
        matchReason: 'Your profile highlighted an affinity for automation, resilient cloud infrastructure, automated pipelines, and keeping mission-critical services operating reliably.',
        relatedFields: ['Site Reliability Engineering (SRE)', 'Kubernetes Administration', 'Infrastructure-as-Code', 'Cybersecurity'],
        skillsToExplore: ['Linux terminal & Bash scripting', 'Docker & Kubernetes orchestration', 'Terraform cloud provisioning', 'CI/CD with GitHub Actions'],
        suggestedPracticalChallenges: [
          'Network Subnetting & Packet Routing Challenge (in CSE Pathfinder)',
          'Deploying a containerized web service to a cloud VM using Terraform',
        ],
        academicSubjectsToStrengthen: ['Operating Systems', 'Computer Networks', 'Distributed Systems', 'System Analysis & Design'],
        potentialIndustries: ['Cloud-Native SaaS', 'Telecommunications', 'Large Enterprise Banking', 'Global E-Commerce'],
        localOpportunitiesSummary: 'Strong corporate demand as banks and software export houses modernize legacy server rooms into hybrid cloud environments.',
        internationalOpportunitiesSummary: 'One of the most sponsored roles worldwide. Tech companies across Germany, Australia, and the US actively hire experienced DevOps engineers.',
      ),
      CareerRecommendation(
        roleTitle: 'Bioinformatics & Health Informatics Specialist',
        category: 'Interdisciplinary & Emerging',
        matchPercentage: (interScore * 7 + researchScore * 3).clamp(40, 98),
        matchReason: 'You showed a remarkable curiosity for applying computer science directly to biology, hospital lifelines, and real-world physical and scientific challenges.',
        relatedFields: ['Computational Biology', 'Health Informatics', 'Genomics Data Science', 'Biomedical Engineering'],
        skillsToExplore: ['Python (Biopython) & R', 'HL7 FHIR medical standards', 'Genomic sequence alignment (BLAST)', 'Nextflow workflow pipelines'],
        suggestedPracticalChallenges: [
          'Hospital EHR Patient Triage Simulation (in CSE Pathfinder)',
          'Analyzing pathogen genomic mutation fasta datasets',
        ],
        academicSubjectsToStrengthen: ['Bioinformatics', 'Database Management', 'Probability & Statistics', 'Algorithms', 'Molecular Biology Basics'],
        potentialIndustries: ['Pharmaceutical Giants', 'Genomics Research Centers (icddr,b, CHRF)', 'Hospitals & Medical Networks', 'Agricultural Research'],
        localOpportunitiesSummary: 'High-impact specialized positions at icddr,b, Child Health Research Foundation, Incepta/Square pharma R&D, and government health directorates.',
        internationalOpportunitiesSummary: 'Exceptional scholarship availability. European and North American universities offer heavily funded MS and PhD research programs.',
      ),
    ];

    // Sort descending by match percentage
    allPossibilities.sort((a, b) => b.matchPercentage.compareTo(a.matchPercentage));
    return allPossibilities.take(5).toList();
  }
}
