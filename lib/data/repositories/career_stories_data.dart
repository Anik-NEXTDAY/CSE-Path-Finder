import '../models/career_story.dart';

class CareerStoriesData {
  static const List<CareerStory> stories = [
    CareerStory(
      id: 'apollo_11_priority_code',
      title: 'The Code That Saved the Moon Landing',
      subtitle: 'Margaret Hamilton & the Apollo 11 1202 Alarm',
      eraOrYear: '1969 • Apollo 11',
      domainTag: 'Fault-Tolerant Software',
      primaryDomainKey: 'software',
      heroHook:
          'Three minutes before humans touched the Moon, warning alarms screamed inside the spacecraft. One smart software design decision stood between history and an aborted mission.',
      excitingStory:
          'During Apollo 11’s final descent, a forgotten rendezvous radar switch flooded the Apollo Guidance Computer with thousands of extra interrupts. The computer had only ~74 KB of read-only memory — thousands of times less than a modern smartwatch. Because Margaret Hamilton’s team engineered asynchronous priority scheduling, the software recognized the overload, dropped low-priority display tasks automatically, and kept the critical landing thrusters running cleanly. Neil Armstrong and Buzz Aldrin landed safely with seconds of fuel left.',
      awarenessRealityCheck:
          'Awareness Lesson: Great software engineering is NOT about typing code quickly or memorizing frameworks. Real engineering means designing for what happens when hardware glitches, networks drop, or users press the wrong button under pressure.',
      curiosityQuestions: [
        StoryCuriosityQuestion(
          question:
              'How could a computer with less memory than a single WhatsApp photo fly astronauts to the Moon?',
          sparkInsight:
              'Every byte mattered! Engineers wrote ultra-tight real-time assembly code with zero bloat, proving that deep understanding of algorithms, memory, and operating systems beats raw hardware power.',
        ),
        StoryCuriosityQuestion(
          question:
              'Why didn’t the computer just freeze like a crashed laptop when overloaded?',
          sparkInsight:
              'Because of Priority Scheduling & Graceful Degradation — a core Operating Systems and Software Architecture concept still used in modern banking servers, airplanes, and mobile OS kernels today.',
        ),
      ],
      quizPrompt:
          'Reading the Apollo 11 story, what part actually sparked your curiosity the most?',
      quizOptions: [
        StoryQuizOption(
          id: 'apollo_opt_arch',
          text:
              'Designing fail-safe software logic that gracefully survives unexpected edge cases and user mistakes.',
          observationFeedback:
              'You think like a Software Architect! Building resilient systems excites you.',
          excitementWeights: {'software': 4, 'infraDevops': 2},
        ),
        StoryQuizOption(
          id: 'apollo_opt_hardware',
          text:
              'Squeezing maximum performance out of tiny 74 KB hardware chips, sensors, and real-time flight thrusters.',
          observationFeedback:
              'You have strong Embedded & Hardware curiosity — getting close to physical machines excites you!',
          excitementWeights: {'systemsEmbedded': 4, 'software': 1},
        ),
        StoryQuizOption(
          id: 'apollo_opt_sre',
          text:
              'How engineers diagnosed the 1202 alarm live in Mission Control and kept the mission running without rebooting.',
          observationFeedback:
              'That calm crisis-response thrill is pure Site Reliability & DevOps energy!',
          excitementWeights: {'infraDevops': 4, 'cybersecurity': 1},
        ),
        StoryQuizOption(
          id: 'apollo_opt_human',
          text:
              'How human-machine interface design prevented astronauts from panicking during a critical moment.',
          observationFeedback:
              'You care deeply about Human-Computer Interaction and mission-critical product design!',
          excitementWeights: {'interdisciplinary': 4, 'software': 2},
        ),
      ],
      relatedFieldId: 'software_engineering',
      relatedJobId: 'software_engineer',
    ),
    CareerStory(
      id: 'wannacry_kill_switch',
      title: 'The \$10.69 Domain That Halted a Global Cyber Attack',
      subtitle: 'Marcus Hutchins & the WannaCry Ransomware Crisis',
      eraOrYear: '2017 • Global Cyber Crisis',
      domainTag: 'Cybersecurity & Forensics',
      primaryDomainKey: 'cybersecurity',
      heroHook:
          'In May 2017, hospitals across the UK had to cancel surgeries as a ransomware worm locked over 200,000 computers in 150 countries. Then a 22-year-old researcher spotted one bizarre clue in the malware code.',
      excitingStory:
          'Self-taught security researcher Marcus Hutchins obtained a live sample of the WannaCry binary and ran it inside an isolated lab sandbox. Inspecting its network requests and disassembled code, he noticed the worm checked a strange, unregistered gibberish domain name before encrypting files. Curious to track its spread, he bought that domain for \$10.69 — and accidentally triggered a hidden "kill switch" inside the malware that stopped the global infection wave cold.',
      awarenessRealityCheck:
          'Awareness Lesson: WannaCry did not succeed because of Hollywood "magic hacking." Microsoft had already released a security patch two months earlier, but organizations delayed updating legacy systems. In real cybersecurity, disciplined patching, network segmentation, and vigilant SOC monitoring save lives.',
      curiosityQuestions: [
        StoryCuriosityQuestion(
          question:
              'How can a security analyst safely run dangerous ransomware on their own computer without getting infected?',
          sparkInsight:
              'They use isolated Virtual Machines (sandboxes), snapshots, and fake local DNS servers to watch every packet and system call safely — skills you can practice legally in TryHackMe or a home lab!',
        ),
        StoryCuriosityQuestion(
          question:
              'Why would malware authors put a domain check ("kill switch") inside a cyber weapon?',
          sparkInsight:
              'Malware analysts often use sandboxes that respond "yes" to every fake URL. The attackers tried to detect sandboxes by checking a non-existent domain — and that assumption backfired once the domain became real!',
        ),
      ],
      quizPrompt:
          'Which angle of the WannaCry story makes you want to open a laptop and learn more right now?',
      quizOptions: [
        StoryQuizOption(
          id: 'wc_opt_reverse',
          text:
              'Disassembling malware, inspecting network packets, and outsmarting attackers like a digital detective.',
          observationFeedback:
              'Classic Cybersecurity & Digital Forensics instinct — adversarial puzzles light you up!',
          excitementWeights: {'cybersecurity': 4, 'systemsEmbedded': 1},
        ),
        StoryQuizOption(
          id: 'wc_opt_network',
          text:
              'Understanding how DNS, TCP/IP networks, and automated patching protect thousands of servers at once.',
          observationFeedback:
              'You gravitate toward Networking, Cloud Security, and Infrastructure defense!',
          excitementWeights: {'infraDevops': 4, 'cybersecurity': 2},
        ),
        StoryQuizOption(
          id: 'wc_opt_health',
          text:
              'Protecting real hospital systems and patient lives from digital failure and medical record lockouts.',
          observationFeedback:
              'Mission-driven Health Informatics & Cyber Safety strongly resonates with you!',
          excitementWeights: {'interdisciplinary': 4, 'cybersecurity': 2},
        ),
        StoryQuizOption(
          id: 'wc_opt_ai',
          text:
              'Training anomaly-detection models that spot unusual ransomware behavior automatically in milliseconds.',
          observationFeedback:
              'You see the power of combining AI & Machine Learning with real-world threat data!',
          excitementWeights: {'aiData': 4, 'cybersecurity': 2},
        ),
      ],
      relatedFieldId: 'cybersecurity',
      relatedJobId: 'cybersecurity_analyst',
    ),
    CareerStory(
      id: 'alphafold_protein_breakthrough',
      title: 'Cracking Biology’s 50-Year Puzzle with Deep Learning',
      subtitle: 'DeepMind AlphaFold & the 2024 Nobel Prize',
      eraOrYear: '2020–2024 • AI & Science',
      domainTag: 'AI & Computational Science',
      primaryDomainKey: 'aiData',
      heroHook:
          'For half a century, predicting how a string of amino acids folds into a 3D protein took scientists years of expensive lab experiments. Then a neural network solved 200 million of them.',
      excitingStory:
          'Proteins are the microscopic machines that power every cell in your body, and their 3D shape determines how medicines interact with diseases. DeepMind researchers built AlphaFold by blending geometric deep learning, attention transformers, evolutionary biology, and physics constraints. By predicting near-atomic 3D structures in minutes instead of years, AlphaFold unlocked an open database used by millions of researchers fighting malaria, antibiotic resistance, and cancer — earning the 2024 Nobel Prize in Chemistry.',
      awarenessRealityCheck:
          'Awareness Lesson: Many newcomers think AI means simply calling a chatbot API. Real high-impact AI breakthroughs happen when engineers master linear algebra, probability, clean scientific datasets, and pair computing with another real-world domain like biology, agriculture, or healthcare.',
      curiosityQuestions: [
        StoryCuriosityQuestion(
          question:
              'Why couldn’t a brute-force supercomputer simply try every possible 3D fold of a protein?',
          sparkInsight:
              'Levinthal’s Paradox! A single protein has more possible 3D shapes (~10^300) than atoms in the observable universe. Brute force would take longer than the age of the universe — smart math & ML made it tractable.',
        ),
        StoryCuriosityQuestion(
          question:
              'Can a CSE student in Bangladesh really enter Bioinformatics or Medical AI without a biology degree?',
          sparkInsight:
              'Yes! Labs like icddr,b, CHRF, and global MS/PhD programs actively recruit CSE graduates who know Python, algorithms, and ML — you learn the focused molecular biology concepts along the way.',
        ),
      ],
      quizPrompt:
          'What excites you most about the AlphaFold breakthrough?',
      quizOptions: [
        StoryQuizOption(
          id: 'af_opt_math',
          text:
              'Designing transformer & neural network architectures powered by linear algebra and probability.',
          observationFeedback:
              'Deep Learning & AI Research energy! You love the math and intelligence behind models.',
          excitementWeights: {'aiData': 4, 'software': 1},
        ),
        StoryQuizOption(
          id: 'af_opt_bio',
          text:
              'Using computing to cure diseases, analyze DNA/proteins, and solve real biological mysteries.',
          observationFeedback:
              'Bioinformatics & Interdisciplinary Computing could be your true calling!',
          excitementWeights: {'interdisciplinary': 4, 'aiData': 2},
        ),
        StoryQuizOption(
          id: 'af_opt_data',
          text:
              'Building massive distributed GPU pipelines and open databases serving millions of scientists worldwide.',
          observationFeedback:
              'You love Cloud Infrastructure, Data Engineering, and scalable scientific platforms!',
          excitementWeights: {'infraDevops': 4, 'aiData': 1},
        ),
        StoryQuizOption(
          id: 'af_opt_app',
          text:
              'Turning complex research outputs into clean, interactive 3D visual tools doctors and biologists can actually use.',
          observationFeedback:
              'Product-minded Software & UI/UX Engineering shines brightly in your choice!',
          excitementWeights: {'software': 3, 'interdisciplinary': 3},
        ),
      ],
      relatedFieldId: 'ai_data_science',
      relatedJobId: 'machine_learning_engineer',
    ),
    CareerStory(
      id: 'linus_linux_git_hobby',
      title: 'How a 21-Year-Old’s "Just a Hobby" Now Runs the World',
      subtitle: 'Linus Torvalds, Linux & Git',
      eraOrYear: '1991 • University Dorm Room',
      domainTag: 'OS, Systems & Open Source',
      primaryDomainKey: 'systemsEmbedded',
      heroHook:
          'In 1991, a university CS student posted a humble message online: "I’m doing a (free) operating system — just a hobby, won’t be big and professional." Today that kernel powers almost the entire internet.',
      excitingStory:
          'Frustrated by expensive operating systems and wanting to explore his new 386 PC processor, 21-year-old Linus Torvalds started writing his own OS kernel in C and invited strangers online to send feedback and patches. That student project became Linux — now running ~96% of the world’s top cloud servers, every Android smartphone, supercomputers, and even spacecraft. Fourteen years later, when Linux contributors needed a faster version control tool, Linus built Git in under two weeks — the tool nearly every programmer on Earth now uses daily.',
      awarenessRealityCheck:
          'Awareness Lesson: Don’t wait until graduation or a dream job to start building. Scratching your own itch, reading how systems work under the hood, and sharing your code publicly on GitHub can take a student further than memorizing slides ever will.',
      curiosityQuestions: [
        StoryCuriosityQuestion(
          question:
              'Why do almost all giant tech companies (Google, Amazon, Meta) run their servers on a free OS started by a student?',
          sparkInsight:
              'Open-source transparency, extreme stability, security auditability, and zero per-server licensing fees allowed thousands of engineers worldwide to optimize Linux faster than any single company could alone.',
        ),
        StoryCuriosityQuestion(
          question:
              'How does Git track millions of lines of code changes across thousands of developers without losing work?',
          sparkInsight:
              'Git uses a Directed Acyclic Graph (DAG) and cryptographic SHA hashes — proving that your university Data Structures, Graphs, and Hashing classes power real tools used every minute!',
        ),
      ],
      quizPrompt:
          'What part of Linus Torvalds’ journey fires up your ambition most?',
      quizOptions: [
        StoryQuizOption(
          id: 'linus_opt_kernel',
          text:
              'Understanding how CPUs, memory, kernels, and low-level C/Rust code actually control hardware.',
          observationFeedback:
              'True Systems & Hardware Engineer DNA — you want to know how machines work under the hood!',
          excitementWeights: {'systemsEmbedded': 4, 'software': 2},
        ),
        StoryQuizOption(
          id: 'linus_opt_cloud',
          text:
              'Mastering Linux servers, open-source cloud clusters, and the infrastructure running the global internet.',
          observationFeedback:
              'You’re drawn to Cloud Computing, Linux Administration, and DevOps scale!',
          excitementWeights: {'infraDevops': 4, 'systemsEmbedded': 1},
        ),
        StoryQuizOption(
          id: 'linus_opt_tools',
          text:
              'Building clean developer tools, algorithms (like Git’s graph engine), and open-source software used by millions.',
          observationFeedback:
              'Core Software Engineering & Tooling Craftsmanship really excites you!',
          excitementWeights: {'software': 4, 'aiData': 1},
        ),
        StoryQuizOption(
          id: 'linus_opt_sec',
          text:
              'Auditing open-source operating systems and cryptography hashes to harden servers against attackers.',
          observationFeedback:
              'Strong Defensive Systems & Security mindset!',
          excitementWeights: {'cybersecurity': 4, 'systemsEmbedded': 2},
        ),
      ],
      relatedFieldId: 'computer_systems_hardware',
      relatedJobId: 'software_engineer',
    ),
    CareerStory(
      id: 'bkash_fintech_scale_bd',
      title: 'Engineering Financial Inclusion for Tens of Millions',
      subtitle: 'Mobile FinTech & High-Concurrency Banking in Bangladesh',
      eraOrYear: '2011–Present • Bangladesh Tech',
      domainTag: 'FinTech & Distributed Scale',
      primaryDomainKey: 'software',
      heroHook:
          'How do you move billions of Taka safely across millions of citizens — many using basic feature phones on slow rural networks — without losing a single Paisa?',
      excitingStory:
          'When mobile financial services like bKash launched in Bangladesh, most citizens didn’t own smartphones or have traditional bank accounts. Engineers had to design ultra-reliable transaction engines that worked over simple USSD menus and later evolved into sleek mobile apps handling tens of millions of accounts. On the night before Eid, traffic spikes violently — yet every cash-in, send-money, and merchant payment must preserve strict ACID ledger balance, instant SMS confirmation, and real-time fraud blocking.',
      awarenessRealityCheck:
          'Awareness Lesson: You don’t have to move to Silicon Valley to tackle world-class distributed systems problems. Real engineering constraints in Bangladesh — intermittent mobile networks, massive holiday traffic spikes, and strict anti-fraud rules — create some of the toughest and highest-paid backend challenges anywhere.',
      curiosityQuestions: [
        StoryCuriosityQuestion(
          question:
              'If two requests try to withdraw the last 500 Taka from the same wallet at the exact same millisecond, how does the system stop a "double spend"?',
          sparkInsight:
              'Through Database Transactions (ACID isolation), Pessimistic/Optimistic Locking, and Idempotency Keys — topics straight out of your Database Management Systems (DBMS) and Distributed Systems courses!',
        ),
        StoryCuriosityQuestion(
          question:
              'How do digital wallets catch scammers trying to trick users within seconds?',
          sparkInsight:
              'Real-time stream processing (Kafka) feeds transaction velocity and graph-network patterns into ML fraud models that flag suspicious rings before funds vanish.',
        ),
      ],
      quizPrompt:
          'Inside a national-scale FinTech platform, which engineering challenge excites you most?',
      quizOptions: [
        StoryQuizOption(
          id: 'fin_opt_ledger',
          text:
              'Building bulletproof high-concurrency payment APIs, mobile apps, and zero-error database ledgers.',
          observationFeedback:
              'FinTech Backend & Mobile Software Engineering fits your instincts naturally!',
          excitementWeights: {'software': 4, 'infraDevops': 1},
        ),
        StoryQuizOption(
          id: 'fin_opt_fraud',
          text:
              'Using Machine Learning and graph analytics to detect financial fraud rings in real time.',
          observationFeedback:
              'Applied AI & Data Science for high-stakes decision making excites you!',
          excitementWeights: {'aiData': 4, 'cybersecurity': 1},
        ),
        StoryQuizOption(
          id: 'fin_opt_sec',
          text:
              'Hardening payment gateways, encryption, and banking switches against hackers and phishing attacks.',
          observationFeedback:
              'High-stakes FinTech Cybersecurity & SOC defense calls to you!',
          excitementWeights: {'cybersecurity': 4, 'software': 1},
        ),
        StoryQuizOption(
          id: 'fin_opt_ux',
          text:
              'Designing simple, accessible mobile experiences so even first-time rural users can send money safely.',
          observationFeedback:
              'User-Centered Product Design & HCI impact is your superpower!',
          excitementWeights: {'interdisciplinary': 4, 'software': 2},
        ),
      ],
      relatedFieldId: 'software_engineering',
      relatedJobId: 'fintech_engineer',
    ),
    CareerStory(
      id: 'knight_capital_440m_bug',
      title: 'The \$440 Million Deployment Mistake in 45 Minutes',
      subtitle: 'Why DevOps, Automation & Testing Save Companies',
      eraOrYear: '2012 • Wall Street Outage',
      domainTag: 'DevOps, SRE & QA Awareness',
      primaryDomainKey: 'infraDevops',
      heroHook:
          'One engineer forgot to update just 1 out of 8 production servers during a manual rollout. Forty-five minutes later, a major financial firm had lost \$440 million — nearly \$10 million every single minute.',
      excitingStory:
          'Knight Capital was one of America’s largest stock-trading firms. When rolling out a new trading system, an engineer manually copied updated code to 7 servers — accidentally skipping the 8th server, which still held dormant 8-year-old test code triggered by a reused flag. When the stock market opened at 9:30 AM, that single server fired millions of unintended high-speed trades. Because there was no automated CI/CD verification, canary rollout, or automated kill switch, the firm suffered a catastrophic \$440 million loss before engineers could stop it.',
      awarenessRealityCheck:
          'Awareness Lesson: Newcomers often underestimate Testing, Git workflows, Docker, and DevOps as "boring extra steps." This real disaster proves why automated CI/CD pipelines, Infrastructure-as-Code, and Quality Engineering are among the most valuable, well-paid disciplines in tech.',
      curiosityQuestions: [
        StoryCuriosityQuestion(
          question:
              'How do modern tech companies deploy code 50+ times a day without suffering a Knight Capital disaster?',
          sparkInsight:
              'They eliminate manual server copying completely using Docker containers, Terraform (Infrastructure-as-Code), automated test suites, and Canary Releases that test changes on 1% of traffic first with automatic rollback!',
        ),
        StoryCuriosityQuestion(
          question:
              'What is a "postmortem" in Site Reliability Engineering, and why is it blameless?',
          sparkInsight:
              'Top engineering cultures don’t just fire the person who clicked deploy — they fix the broken system that made a human mistake capable of causing a \$440M outage.',
        ),
      ],
      quizPrompt:
          'After hearing how a 1-server deployment mistake cost \$440M, what makes you think "I want to build that safeguard"?',
      quizOptions: [
        StoryQuizOption(
          id: 'kc_opt_devops',
          text:
              'Building automated CI/CD pipelines, Docker/Kubernetes fleets, and self-healing canary rollouts.',
          observationFeedback:
              'Pure DevOps & Site Reliability Engineering mastery — you love bulletproof automation!',
          excitementWeights: {'infraDevops': 4, 'software': 1},
        ),
        StoryQuizOption(
          id: 'kc_opt_qa',
          text:
              'Writing automated tests, chaos simulations, and edge-case checks that catch deadly bugs before release.',
          observationFeedback:
              'Quality Engineering (SDET) & Disciplined Software Engineering fits you well!',
          excitementWeights: {'software': 4, 'infraDevops': 2},
        ),
        StoryQuizOption(
          id: 'kc_opt_monitor',
          text:
              'Building real-time anomaly alerts and security audit logs that trigger an instant circuit breaker.',
          observationFeedback:
              'You combine Security Operations vigilance with intelligent observability!',
          excitementWeights: {'cybersecurity': 3, 'aiData': 2, 'infraDevops': 2},
        ),
        StoryQuizOption(
          id: 'kc_opt_algo',
          text:
              'Understanding high-frequency quantitative models and financial risk limits behind trading engines.',
          observationFeedback:
              'Quantitative Data Science & FinTech Systems spark your analytical mind!',
          excitementWeights: {'aiData': 3, 'software': 2, 'interdisciplinary': 2},
        ),
      ],
      relatedFieldId: 'networking_cloud_devops',
      relatedJobId: 'cloud_devops_engineer',
    ),
    CareerStory(
      id: 'mars_ingenuity_linux',
      title: 'Flying a Helicopter on Mars with Open-Source Linux',
      subtitle: 'NASA Ingenuity — Embedded Systems & Autonomous Vision',
      eraOrYear: '2021–2024 • Jezero Crater, Mars',
      domainTag: 'Embedded, IoT & Robotics',
      primaryDomainKey: 'systemsEmbedded',
      heroHook:
          'Radio signals take up to 15 minutes to reach Mars — far too slow for a human pilot. Yet a tiny 1.8 kg robotic helicopter powered by a smartphone chip and Linux flew 72 times on another planet.',
      excitingStory:
          'Many skeptics thought powered flight on Mars was impossible because Mars’s atmosphere is only 1% as dense as Earth’s. NASA engineers built Ingenuity using an off-the-shelf Snapdragon processor running open-source Linux, paired with real-time embedded flight firmware and an onboard computer-vision camera taking 30 photos per second to track surface dust and balance itself autonomously. Planned for just 5 test flights, its resilient code carried it through 72 flights across nearly three years!',
      awarenessRealityCheck:
          'Awareness Lesson: Computing isn’t limited to websites and office dashboards. Embedded systems, IoT sensors, computer vision, and VLSI hardware let CSE graduates build drones, smart-agriculture monitors, medical ventilators, and autonomous robots that interact directly with the physical universe.',
      curiosityQuestions: [
        StoryCuriosityQuestion(
          question:
              'How did Ingenuity know where it was flying on Mars when there is no GPS satellite network there?',
          sparkInsight:
              'It used Visual Odometry (Computer Vision) + Inertial Measurement Units (IMU sensors) — comparing tiny rock features frame-by-frame in real time to estimate speed and drift!',
        ),
        StoryCuriosityQuestion(
          question:
              'How can a student start experimenting with embedded & robotics systems on a small budget?',
          sparkInsight:
              'With an affordable ESP32 or STM32 board (under \$8) plus free simulators like Wokwi or Gazebo + ROS 2, you can write real sensor firmware and autonomy loops right from your dorm desk.',
        ),
      ],
      quizPrompt:
          'When you picture Ingenuity lifting off on Mars, which technical piece excites you most?',
      quizOptions: [
        StoryQuizOption(
          id: 'mars_opt_embedded',
          text:
              'Writing ultra-reliable C/C++/Rust firmware that reads physical sensors and controls motors in real time.',
          observationFeedback:
              'Embedded Systems & Hardware Engineering is calling your name!',
          excitementWeights: {'systemsEmbedded': 4, 'software': 1},
        ),
        StoryQuizOption(
          id: 'mars_opt_vision',
          text:
              'Teaching cameras and AI perception algorithms to navigate unknown terrain without GPS.',
          observationFeedback:
              'Computer Vision, Robotics & Autonomous AI really energize you!',
          excitementWeights: {'aiData': 4, 'systemsEmbedded': 2},
        ),
        StoryQuizOption(
          id: 'mars_opt_geo',
          text:
              'Mapping planetary terrain, satellite imagery, and spatial geography to scout safe routes.',
          observationFeedback:
              'GIS, Spatial Computing & Interdisciplinary Science align with your curiosity!',
          excitementWeights: {'interdisciplinary': 4, 'aiData': 1},
        ),
        StoryQuizOption(
          id: 'mars_opt_comms',
          text:
              'Designing fault-tolerant deep-space telemetry protocols and automated mission control pipelines.',
          observationFeedback:
              'Networking, Distributed Protocols & Cloud Infrastructure intrigue you!',
          excitementWeights: {'infraDevops': 4, 'systemsEmbedded': 1},
        ),
      ],
      relatedFieldId: 'computer_systems_hardware',
      relatedJobId: 'software_engineer',
    ),
  ];

  static const Map<String, Map<String, dynamic>> _domainMeta = {
    'software': {
      'title': 'Software & FinTech Product Engineering',
      'summary':
          'You get excited by turning ideas into bulletproof apps, clean architectures, and high-scale transaction systems that millions of people rely on every day.',
      'fieldId': 'software_engineering',
      'jobId': 'software_engineer',
      'steps': [
        'Explore Software Engineering & Backend/Mobile sub-fields',
        'Try the Interactive SQL & System Design labs in Discover',
        'Build 1 real problem-solving app with clean Git history and tests',
      ],
    },
    'cybersecurity': {
      'title': 'Cybersecurity, Forensics & Digital Defense',
      'summary':
          'You light up around investigative puzzles, outsmarting attackers, dissecting hidden flaws, and protecting banks, hospitals, and critical networks.',
      'fieldId': 'cybersecurity',
      'jobId': 'cybersecurity_analyst',
      'steps': [
        'Explore Ethical Hacking, SOC, and AppSec sub-fields',
        'Complete the Safe Log Intrusion challenge in Discover',
        'Start TryHackMe Pre-Security and learn TCP/IP + Linux basics',
      ],
    },
    'aiData': {
      'title': 'AI, Machine Learning & Data Discovery',
      'summary':
          'You are energized by mathematical beauty, teaching machines to see/reason, uncovering patterns in huge datasets, and pushing scientific frontiers.',
      'fieldId': 'ai_data_science',
      'jobId': 'machine_learning_engineer',
      'steps': [
        'Explore Core ML, Deep Learning, NLP & Computer Vision sub-fields',
        'Strengthen Python, Linear Algebra, and Probability fundamentals',
        'Ship one end-to-end ML mini-project deployed with FastAPI or Hugging Face',
      ],
    },
    'infraDevops': {
      'title': 'Cloud Computing, DevOps & Reliability (SRE)',
      'summary':
          'You love behind-the-scenes superpowers: automating deployments, preventing multi-million-dollar outages, orchestrating Linux fleets, and keeping systems rock-solid.',
      'fieldId': 'networking_cloud_devops',
      'jobId': 'cloud_devops_engineer',
      'steps': [
        'Explore Cloud Architecture, DevOps/SRE, and Networking sub-fields',
        'Practice Linux CLI, Docker containers, and GitHub Actions CI/CD',
        'Try the Network Subnetting challenge in Discover',
      ],
    },
    'systemsEmbedded': {
      'title': 'Embedded Systems, Robotics & Hardware',
      'summary':
          'You love getting close to physical reality — writing low-level code for microcontrollers, operating systems, autonomous drones, and custom silicon chips.',
      'fieldId': 'computer_systems_hardware',
      'jobId': 'software_engineer',
      'steps': [
        'Explore Embedded Firmware, IoT, and Semiconductor/VLSI sub-fields',
        'Experiment with C/C++ or Rust and an ESP32 / Wokwi simulator',
        'Connect Digital Logic & OS university courses to hands-on hardware projects',
      ],
    },
    'interdisciplinary': {
      'title': 'Interdisciplinary Tech (Bio, Health, GIS & UX)',
      'summary':
          'You are driven by human and scientific impact — bridging CS with medicine, genomics, climate mapping, or human-centered UI/UX design.',
      'fieldId': 'interdisciplinary_disciplines',
      'jobId': 'bioinformatics_specialist',
      'steps': [
        'Explore Bioinformatics, Health Informatics, GIS, and UI/UX sub-fields',
        'Pick one domain you care about (healthcare, climate, design) and build a bridge project',
        'Check global funded MS/PhD pathways and NGO/HealthTech roles',
      ],
    },
  };

  /// Observes what excited the user across all answered story quizzes and returns
  /// a ranked Excitement Profile (highest excitement first).
  static List<ExcitementProfileItem> calculateExcitementProfile(
    Map<String, String> selectedOptionIdsByStory,
  ) {
    final Map<String, int> totals = {
      for (final key in _domainMeta.keys) key: 0,
    };

    int totalPoints = 0;

    for (final story in stories) {
      final chosenId = selectedOptionIdsByStory[story.id];
      if (chosenId == null) continue;
      for (final option in story.quizOptions) {
        if (option.id == chosenId) {
          option.excitementWeights.forEach((domainKey, weight) {
            if (totals.containsKey(domainKey)) {
              totals[domainKey] = (totals[domainKey] ?? 0) + weight;
              totalPoints += weight;
            }
          });
          break;
        }
      }
    }

    final int maxScore = totals.values.fold<int>(0, (a, b) => a > b ? a : b);

    final List<ExcitementProfileItem> items = _domainMeta.entries.map((entry) {
      final key = entry.key;
      final meta = entry.value;
      final score = totals[key] ?? 0;
      final int pct;
      if (totalPoints == 0 || maxScore == 0) {
        pct = 0;
      } else {
        // Normalize relative to top score so the strongest spark shows 95-100%
        // while keeping relative proportions clear for newcomers.
        pct = ((score / maxScore) * 100).round().clamp(0, 100);
      }

      return ExcitementProfileItem(
        domainKey: key,
        domainTitle: meta['title'] as String,
        excitementSummary: meta['summary'] as String,
        score: score,
        percentage: pct,
        recommendedFieldId: meta['fieldId'] as String,
        recommendedJobId: meta['jobId'] as String,
        starterNextSteps: List<String>.from(meta['steps'] as List),
      );
    }).toList();

    items.sort((a, b) => b.score.compareTo(a.score));
    return items;
  }
}
