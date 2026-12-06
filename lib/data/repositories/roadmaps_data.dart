import '../models/roadmap_item.dart';

class RoadmapsData {
  static PersonalizedRoadmap getRoadmapForTrack({
    required String track, // e.g. 'Software Engineer', 'Cybersecurity Analyst', 'Machine Learning Engineer', 'Cloud / DevOps Engineer', 'Bioinformatics Specialist'
    required String academicLevel,
    required int startingSemester,
    required int weeklyHours,
  }) {
    // Generate 8 semesters
    final List<SemesterBlock> semesters = [
      SemesterBlock(
        semesterNumber: 1,
        semesterName: 'Semester 1: Foundations of Computing',
        coreTheme: 'Structured Programming & Mathematical Logic',
        universityCurriculum: const [
          RoadmapMilestone(
            id: 's1_c1',
            title: 'Structured Programming Language (C/C++)',
            type: 'curriculum',
            description: 'Master variables, data types, control flow, functions, arrays, pointers, and memory allocation in C.',
            keyTopics: ['Memory addresses & pointers', 'Dynamic memory (malloc/free)', 'Pass-by-value vs pass-by-reference', 'Recursion'],
            estimatedHours: '60 hrs',
          ),
          RoadmapMilestone(
            id: 's1_c2',
            title: 'Differential & Integral Calculus',
            type: 'curriculum',
            description: 'Functions, limits, derivatives, rates of change, and fundamental theorem of calculus.',
            keyTopics: ['Derivatives & chain rule', 'Definite integrals', 'Series expansion'],
            estimatedHours: '45 hrs',
          ),
          RoadmapMilestone(
            id: 's1_c3',
            title: 'Discrete Mathematics',
            type: 'curriculum',
            description: 'Propositional logic, set theory, relations, mathematical induction, and combinatorics.',
            keyTopics: ['Truth tables', 'Predicate logic', 'Proof by induction', 'Set operations'],
            estimatedHours: '45 hrs',
          ),
        ],
        industryPracticalSkills: const [
          RoadmapMilestone(
            id: 's1_i1',
            title: 'Git Version Control & Terminal Mastery',
            type: 'industry',
            description: 'Learn command-line Linux navigation, SSH keys, Git branching, commits, and GitHub repository hosting.',
            keyTopics: ['git clone/branch/merge', 'GitHub pull requests', 'Linux bash navigation', 'Markdown documentation'],
            estimatedHours: '20 hrs',
          ),
          RoadmapMilestone(
            id: 's1_i2',
            title: 'Algorithmic Problem-Solving (Online Judges)',
            type: 'industry',
            description: 'Solve 30-50 beginner algorithmic problems on platforms like Beecrowd, Codeforces Div 3, or LeetCode.',
            keyTopics: ['Time complexity awareness', 'Edge case handling', 'Standard I/O optimization'],
            estimatedHours: '35 hrs',
          ),
        ],
        targetProjects: const [
          'CLI Student Record System written in C using structs, file I/O, and dynamic arrays',
          'Personal Developer Portfolio page hosted on GitHub Pages using Markdown / HTML',
        ],
        careerMilestones: const [
          'Set up active GitHub profile and commit code regularly',
          'Explore different CS disciplines to begin identifying interests',
        ],
      ),
      SemesterBlock(
        semesterNumber: 2,
        semesterName: 'Semester 2: Object-Oriented Design & Discrete Math',
        coreTheme: 'Object-Oriented Programming & Digital Logic',
        universityCurriculum: const [
          RoadmapMilestone(
            id: 's2_c1',
            title: 'Object-Oriented Programming (Java / C++)',
            type: 'curriculum',
            description: 'Encapsulation, inheritance, polymorphism, abstract classes, interfaces, and exception handling.',
            keyTopics: ['Classes and objects', 'Method overriding', 'Collections framework', 'File I/O'],
            estimatedHours: '60 hrs',
          ),
          RoadmapMilestone(
            id: 's2_c2',
            title: 'Digital Logic Design',
            type: 'curriculum',
            description: 'Boolean algebra, logic gates, combinational circuits (adders, multiplexers), and sequential circuits (flip-flops, registers).',
            keyTopics: ['Karnaugh maps', 'Decoders & multiplexers', 'Synchronous flip-flops', 'State machines'],
            estimatedHours: '50 hrs',
          ),
          RoadmapMilestone(
            id: 's2_c3',
            title: 'Linear Algebra',
            type: 'curriculum',
            description: 'Matrices, systems of linear equations, determinants, vector spaces, and eigenvalues.',
            keyTopics: ['Gaussian elimination', 'Vector dot/cross products', 'Matrix transformations'],
            estimatedHours: '45 hrs',
          ),
        ],
        industryPracticalSkills: [
          RoadmapMilestone(
            id: 's2_i1',
            title: track.contains('Cyber')
                ? 'Introductory Linux Administration & Networking Basics'
                : track.contains('AI') || track.contains('Bio')
                    ? 'Python for Scientific Computing (NumPy & Pandas)'
                    : 'Modern GUI or Web Foundations (Flutter / HTML5 & CSS)',
            type: 'industry',
            description: 'Acquire early hands-on domain tools directly aligning with your career track.',
            keyTopics: ['Clean architecture basics', 'Package managers (pip, npm, pub)', 'Debugging in IDEs'],
            estimatedHours: '35 hrs',
          ),
        ],
        targetProjects: const [
          'GUI Desktop Application (e.g. Bank Account Management System in Java Swing/JavaFX or C++)',
          'Digital Logic Circuit simulation of an ALU on Logisim',
        ],
        careerMilestones: const [
          'Participate in university intra-programming contests or tech club workshops',
          'Begin building a project showcase on GitHub with clean READMEs',
        ],
      ),
      SemesterBlock(
        semesterNumber: 3,
        semesterName: 'Semester 3: Core Data Structures & Algorithms',
        coreTheme: 'Efficiency, Computational Complexity & Database Design',
        universityCurriculum: const [
          RoadmapMilestone(
            id: 's3_c1',
            title: 'Data Structures and Algorithms I',
            type: 'curriculum',
            description: 'Linear data structures (Linked Lists, Stacks, Queues) and non-linear structures (Trees, Heaps, Hash Tables).',
            keyTopics: ['Big-O asymptotic analysis', 'Binary Search Trees (BST)', 'Hash collisions', 'Recursion trees'],
            estimatedHours: '70 hrs',
          ),
          RoadmapMilestone(
            id: 's3_c2',
            title: 'Database Management Systems (DBMS)',
            type: 'curriculum',
            description: 'Relational model, ER modeling, SQL querying, relational algebra, and BCNF/3NF normalization.',
            keyTopics: ['Complex SQL Joins', 'Subqueries & aggregation', 'Index structures', 'ACID transactions'],
            estimatedHours: '60 hrs',
          ),
          RoadmapMilestone(
            id: 's3_c3',
            title: 'Probability and Statistics for Engineers',
            type: 'curriculum',
            description: 'Random variables, probability distributions, expectation, hypothesis testing, and Bayes theorem.',
            keyTopics: ['Normal & Binomial distributions', 'Conditional probability', 'Central limit theorem'],
            estimatedHours: '45 hrs',
          ),
        ],
        industryPracticalSkills: const [
          RoadmapMilestone(
            id: 's3_i1',
            title: 'Relational Database Practice & Schema Design',
            type: 'industry',
            description: 'Spin up local PostgreSQL in Docker, design normalized schemas, and practice query profiling.',
            keyTopics: ['PostgreSQL / MySQL', 'Database indexing (B-Tree)', 'Foreign keys & constraints', 'Docker basics'],
            estimatedHours: '30 hrs',
          ),
          RoadmapMilestone(
            id: 's3_i2',
            title: 'LeetCode Problem-Solving Rhythm',
            type: 'industry',
            description: 'Solve 60+ problems focusing on two pointers, sliding window, and binary trees.',
            keyTopics: ['Two pointers technique', 'Stack applications', 'Tree traversals (BFS/DFS)'],
            estimatedHours: '40 hrs',
          ),
        ],
        targetProjects: const [
          'Comprehensive Database-Driven Web / Desktop Application with SQL queries and relational integrity',
          'Custom implementation of Balanced BST or Hash Table with collision resolution benchmarking',
        ],
        careerMilestones: const [
          'Finalize primary track focus (Software, AI, Cyber, Cloud, or Bio/Health)',
          'Create professional LinkedIn profile and follow target industry organizations',
        ],
      ),
      SemesterBlock(
        semesterNumber: 4,
        semesterName: 'Semester 4: Advanced Algorithms & Architecture',
        coreTheme: 'Graph Theory, Dynamic Programming & Computer Organization',
        universityCurriculum: const [
          RoadmapMilestone(
            id: 's4_c1',
            title: 'Algorithms II (Advanced Algorithms)',
            type: 'curriculum',
            description: 'Graph algorithms (Dijkstra, Bellman-Ford, Kruskal), Dynamic Programming, Greedy approaches, and NP-completeness.',
            keyTopics: ['Shortest paths in graphs', 'Dynamic programming memoization', 'Topological sort', 'Maximum flow'],
            estimatedHours: '70 hrs',
          ),
          RoadmapMilestone(
            id: 's4_c2',
            title: 'Computer Architecture & Organization',
            type: 'curriculum',
            description: 'CPU pipelining, instruction set architectures (MIPS/RISC-V), memory hierarchy (cache L1/L2), and I/O interfacing.',
            keyTopics: ['Pipelining hazards', 'Cache miss penalties', 'Assembly language programming', 'Branch prediction'],
            estimatedHours: '55 hrs',
          ),
        ],
        industryPracticalSkills: [
          RoadmapMilestone(
            id: 's4_i1',
            title: track.contains('Cyber')
                ? 'Network Security Fundamentals & Wireshark Packet Analysis'
                : track.contains('AI')
                    ? 'Applied Machine Learning with Scikit-Learn & PyTorch'
                    : track.contains('Cloud')
                        ? 'Docker Containerization & Linux Server Automation'
                        : 'RESTful API Engineering with FastAPI, Spring Boot, or Go',
            type: 'industry',
            description: 'Intermediate specialization project directly connected to real-world employment needs.',
            keyTopics: ['API documentation (Swagger/OpenAPI)', 'Unit testing', 'Environment variable security'],
            estimatedHours: '50 hrs',
          ),
        ],
        targetProjects: const [
          'Graph Algorithm Visualizer or Pathfinder Application',
          'Production-ready REST API microservice with containerized database and automated tests',
        ],
        careerMilestones: const [
          'Check eligibility for government training initiatives (EDGE Project, BCC training)',
          'Identify target summer internship opportunities in Bangladesh or international remote roles',
        ],
      ),
      SemesterBlock(
        semesterNumber: 5,
        semesterName: 'Semester 5: Operating Systems & Computer Networks',
        coreTheme: 'System Internals, Protocols & Concurrency',
        universityCurriculum: const [
          RoadmapMilestone(
            id: 's5_c1',
            title: 'Operating Systems Internals',
            type: 'curriculum',
            description: 'Process management, threads, concurrency, mutual exclusion (semaphores, mutexes), memory virtual paging, and file systems.',
            keyTopics: ['Race conditions & deadlock', 'Paging & TLB', 'CPU scheduling algorithms', 'POSIX system calls'],
            estimatedHours: '70 hrs',
          ),
          RoadmapMilestone(
            id: 's5_c2',
            title: 'Computer Networks',
            type: 'curriculum',
            description: 'OSI 7-layer model, TCP/IP protocol suite, subnetting, congestion control, DNS, routing protocols, and socket programming.',
            keyTopics: ['TCP 3-way handshake', 'CIDR IP subnetting', 'BGP & OSPF basics', 'TLS/SSL cryptography handshake'],
            estimatedHours: '70 hrs',
          ),
        ],
        industryPracticalSkills: [
          RoadmapMilestone(
            id: 's5_i1',
            title: track.contains('Cyber')
                ? 'TryHackMe Pre-Security & SOC Analyst Path Completion'
                : track.contains('AI')
                    ? 'Deep Learning with Convolutional & Recurrent Neural Networks'
                    : 'System Design Fundamentals & Caching with Redis',
            type: 'industry',
            description: 'Transition from general programming to specialized domain capability.',
            keyTopics: ['System observability', 'Security hardening', 'High throughput handling'],
            estimatedHours: '50 hrs',
          ),
        ],
        targetProjects: const [
          'Multi-threaded Client-Server Chat Application in C/Python using raw TCP Sockets',
          'Simulated CPU Process Scheduler or Virtual Memory Paging Simulator',
        ],
        careerMilestones: const [
          'Evaluate English proficiency readiness (IELTS/TOEFL) if considering higher studies abroad',
          'Draft initial tech resume following international Harvard/Stanford 1-page format',
        ],
      ),
      SemesterBlock(
        semesterNumber: 6,
        semesterName: 'Semester 6: Software Engineering & Industry Internship Prep',
        coreTheme: 'Design Patterns, System Architecture & Professional Prep',
        universityCurriculum: [
          const RoadmapMilestone(
            id: 's6_c1',
            title: 'Software Engineering & Design Patterns',
            type: 'curriculum',
            description: 'Agile/Scrum methodologies, SOLID design principles, design patterns (Gang of Four), and UML modeling.',
            keyTopics: ['Factory, Singleton, Observer, Strategy', 'Code refactoring techniques', 'CI/CD concepts'],
            estimatedHours: '55 hrs',
          ),
          RoadmapMilestone(
            id: 's6_c2',
            title: 'Elective I: ${track.contains("AI") ? "Artificial Intelligence" : track.contains("Cyber") ? "Information Security" : "Cloud Computing"}',
            type: 'curriculum',
            description: 'University specialization elective deepening conceptual mastery.',
            keyTopics: const ['Formal methods', 'Domain theoretical frameworks'],
            estimatedHours: '55 hrs',
          ),
        ],
        industryPracticalSkills: const [
          RoadmapMilestone(
            id: 's6_i1',
            title: 'Technical Interview Preparation & Mock Interviews',
            type: 'industry',
            description: 'Behavioral STAR method practice, system design fundamentals, and live coding practice.',
            keyTopics: ['STAR storytelling method', 'System design basics', 'Resume ATS optimization'],
            estimatedHours: '40 hrs',
          ),
          RoadmapMilestone(
            id: 's6_i2',
            title: 'Industry Capstone / Interdisciplinary Project',
            type: 'industry',
            description: 'Build an impactful full-stack or domain solution solving real problems in healthcare, banking, or agriculture.',
            keyTopics: ['Multi-tenant architecture', 'Cloud deployment', 'User authentication'],
            estimatedHours: '60 hrs',
          ),
        ],
        targetProjects: const [
          'Real-time Interdisciplinary Application (e.g. Hospital Clinic EHR Portal, FinTech Wallet, or Smart Agri Sensor)',
          'Automated CI/CD Deployment Pipeline running unit/integration tests on cloud hosting',
        ],
        careerMilestones: const [
          'Apply for formal corporate tech internships (Brain Station, Therap, Enosis, bKash, etc.)',
          'If applying for DAAD / Erasmus Mundus / US Fall admission, register for IELTS/GRE exam dates',
        ],
      ),
      SemesterBlock(
        semesterNumber: 7,
        semesterName: 'Semester 7: Undergraduate Thesis & Corporate Internship',
        coreTheme: 'Research Methodology, Thesis Initiation & Real-World Experience',
        universityCurriculum: const [
          RoadmapMilestone(
            id: 's7_c1',
            title: 'Undergraduate Senior Design / Research Thesis I',
            type: 'research',
            description: 'Literature review, problem definition, methodology design, and preliminary experiments under faculty supervision.',
            keyTopics: ['Academic paper citation in LaTeX', 'Related works review', 'Methodology formulation'],
            estimatedHours: '80 hrs',
          ),
          RoadmapMilestone(
            id: 's7_c2',
            title: 'Elective II: Specialized Technical Elective',
            type: 'curriculum',
            description: 'Advanced university elective (e.g. Distributed Systems, Machine Learning, Cryptography).',
            keyTopics: ['Specialized algorithms and paradigms'],
            estimatedHours: '50 hrs',
          ),
        ],
        industryPracticalSkills: const [
          RoadmapMilestone(
            id: 's7_i1',
            title: 'Professional Internship / Freelance Client Contracts',
            type: 'industry',
            description: 'Work inside an engineering team, participating in production codebases, standups, and peer code reviews.',
            keyTopics: ['Production debugging', 'Sprint delivery', 'Interpersonal team dynamics'],
            estimatedHours: '120 hrs',
          ),
        ],
        targetProjects: const [
          'Undergraduate Research Paper Draft with reproducible experimental code on GitHub',
        ],
        careerMilestones: const [
          'Submit applications for major global scholarships (Erasmus Mundus, DAAD, Swedish Institute) if graduating next year',
          'Secure recommendation letters from 2 academic professors and 1 industry supervisor',
        ],
      ),
      SemesterBlock(
        semesterNumber: 8,
        semesterName: 'Semester 8: Graduation, Defense & Global Launchpad',
        coreTheme: 'Senior Defense, Full-Time Employment & Higher Studies Launch',
        universityCurriculum: const [
          RoadmapMilestone(
            id: 's8_c1',
            title: 'Senior Thesis Defense & Final Dissertation',
            type: 'research',
            description: 'Complete experimental evaluation, benchmark against state-of-the-art, write thesis, and present formal oral defense.',
            keyTopics: ['Oral technical defense', 'Benchmarking metrics', 'Camera-ready paper submission'],
            estimatedHours: '90 hrs',
          ),
        ],
        industryPracticalSkills: const [
          RoadmapMilestone(
            id: 's8_i1',
            title: 'Full-Time Job Conversion & Global Job Applications',
            type: 'industry',
            description: 'Convert internship into a permanent offer, or execute targeted applications to international and local software firms.',
            keyTopics: ['Offer salary negotiation', 'Visa sponsorship assessment', 'Contract evaluation'],
            estimatedHours: '40 hrs',
          ),
        ],
        targetProjects: const [
          'Final Production Capstone with comprehensive documentation, live demo, and open-source license',
        ],
        careerMilestones: const [
          'Transition into full-time Software Engineer, Cyber Analyst, or AI Engineer role',
          'Receive university admission / scholarship acceptance letters and prepare visa documentation',
        ],
      ),
    ];

    return PersonalizedRoadmap(
      targetCareer: track,
      currentAcademicLevel: academicLevel,
      startingSemester: startingSemester,
      weeklyHours: weeklyHours,
      semesters: semesters,
    );
  }
}
