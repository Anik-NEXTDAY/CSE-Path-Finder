class AIMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<String>? suggestedFollowUps;
  final String? relatedLink;
  final String? badge;

  const AIMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.suggestedFollowUps,
    this.relatedLink,
    this.badge,
  });
}

class AIMentorService {
  static List<AIMessage> getInitialMessages() {
    return [
      AIMessage(
        text: 'Hello! I am your AI Pathfinder Mentor.\n\nI can help you navigate computer science specializations, higher study abroad (Germany, US, Canada, etc.), verified scholarships (DAAD, Erasmus Mundus, Fulbright), Bangladesh government facilities (EDGE, iDEA, BCC), and semester learning roadmaps.\n\nWhat would you like to explore today?',
        isUser: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
        suggestedFollowUps: [
          'Can I enter AI without advanced mathematics?',
          'How can I prepare for a master’s degree in Germany?',
          'What does an IT pro do in a pharmaceutical company?',
          'Which government ICT programmes match my profile?',
          'How do I become a cybersecurity analyst in Bangladesh?',
        ],
      ),
    ];
  }

  static Future<AIMessage> askMentor(String userQuery) async {
    // Artificial slight async delay for natural feeling
    await Future.delayed(const Duration(milliseconds: 600));

    final q = userQuery.toLowerCase().trim();

    if (q.contains('without') && (q.contains('math') || q.contains('mathematics')) && q.contains('ai')) {
      return AIMessage(
        text: '''### Can you enter AI without advanced mathematics?

**Short Answer:** Yes for *Applied AI & AI Engineering*, but No for *Core AI Algorithm Research*.

Here is the realistic distinction:

1. **Applied AI / AI Engineering (Low-to-Moderate Math):**
   - Focuses on utilizing pre-trained foundation models, APIs, Hugging Face transformers, vector databases, and building full-stack applications with LangChain / LlamaIndex.
   - You need clean Python programming, API design, database indexing, and basic statistics. You do **not** need to manually compute backpropagation derivatives.

2. **Machine Learning Scientist / Core Algorithm Research (Heavy Math Required):**
   - Developing novel neural architectures, training loss functions, or mathematical optimization.
   - Requires strong mastery of **Multivariate Calculus** (partial derivatives, gradients), **Linear Algebra** (Eigenvalues, SVD), and **Probability Distributions** (Bayesian estimation, Gaussian processes).

💡 **Mentor Recommendation:** Start building practical projects using high-level frameworks (Scikit-Learn, PyTorch, Hugging Face). As you encounter model underfitting or tuning challenges, strengthen your linear algebra fundamentals progressively.''',
        isUser: false,
        timestamp: DateTime.now(),
        badge: 'Verified Guidance',
        suggestedFollowUps: [
          'What beginner AI projects should I build?',
          'What is the difference between Data Science and Machine Learning?',
          'Show me the AI Engineer semester roadmap',
        ],
      );
    } else if (q.contains('germany') || (q.contains('master') && q.contains('europe'))) {
      return AIMessage(
        text: '''### Preparing for a Master’s Degree in Germany (Computer Science)

Germany is a premier destination for Bangladeshi CSE students due to **tuition-free education at public universities** and strong post-study work rights (EU Blue Card).

#### Key Requirements:
1. **Academic Recognition & ECTS Credits:**
   - German universities strictly evaluate theoretical computer science (Automata, Discrete Math) and practical credits. Ensure your university is recognized (H+ status on Anabin).
   - Minimum competitive CGPA: **3.20 - 3.50+** out of 4.00.
2. **Tuition:** Public universities are generally **tuition-free** (you pay only a semester social contribution of ~€150 - €350 which covers regional public transport).
3. **GRE:** Most public German universities do NOT require GRE, with exceptions like RWTH Aachen (which mandates minimum 160 Quantitative for non-EU applicants).
4. **Blocked Account / Funding:** You must show living funds in a German blocked account (~€11,208/year) OR win a competitive scholarship such as the **DAAD EPOS** (requires 2 years of work experience).
5. **English Requirements:** IELTS Academic 6.5 (min 6.0 in each band) or TOEFL iBT 90.

🎯 **Timeline:** Applications for Winter Semester (starting October) open around February to May 31.''',
        isUser: false,
        timestamp: DateTime.now(),
        badge: 'Global Education',
        suggestedFollowUps: [
          'Tell me more about Technical University of Munich (TUM)',
          'What is the DAAD scholarship eligibility?',
          'What is an EU Blue Card?',
        ],
      );
    } else if (q.contains('pharma') || q.contains('hospital') || q.contains('health')) {
      return AIMessage(
        text: '''### What does an IT Professional do in a Pharmaceutical or Healthcare Company?

Many students mistakenly assume tech jobs are only at software houses. In reality, healthcare and pharmaceuticals are among the highest-budget IT employers:

#### 1. In Pharmaceutical Companies (e.g., Incepta, Square, Novartis):
- **Laboratory Information Management Systems (LIMS):** Maintain systems that track chemical raw material potency, stability assays, and clinical batch records.
- **Regulatory Compliance (FDA 21 CFR Part 11):** Audit automated packaging lines to ensure electronic signatures and batch serialization prevent counterfeit medicines.
- **Bioinformatics & Drug Discovery:** Run computational molecular docking simulations to discover new therapeutic compounds.

#### 2. In Hospitals & Medical Networks (e.g., Apollo/Evercare, Square Hospitals, DGHS):
- **Hospital Management Information Systems (HMIS) & EHR:** Keep outpatient triage and inpatient medical history flowing in real time.
- **Medical Imaging (PACS & DICOM):** Manage multi-terabyte radiological image servers connecting CT/MRI scanners with doctor workstations.
- **Interoperability (HL7 FHIR):** Connect hospital lab analyzers and national health insurance records via standardized health data protocols.''',
        isUser: false,
        timestamp: DateTime.now(),
        badge: 'Cross-Industry',
        suggestedFollowUps: [
          'Explore Health Informatics Specialist job role',
          'Explore Bioinformatics Specialist job role',
          'Try the Hospital EHR Triage challenge',
        ],
      );
    } else if (q.contains('cyber') || q.contains('soc') || q.contains('security')) {
      return AIMessage(
        text: '''### How to Become a Cybersecurity Analyst in Bangladesh

Following Bangladesh Bank’s mandatory ICT security directives, every commercial bank, mobile financial service (bKash/Nagad), and telecom provider must operate a dedicated 24/7 Security Operations Center (SOC).

#### Step-by-Step Pathway:
1. **Master Networking & Operating Systems:**
   - Deeply understand TCP/IP, DNS, routing, and packet flow using **Wireshark**.
   - Become comfortable navigating the Linux CLI and understanding Windows Event Logs.
2. **Gain Practical Hands-On Experience:**
   - Complete the **TryHackMe Pre-Security** and **SOC Level 1** learning paths.
   - Build a free local homelab on a VM with **Wazuh SIEM** or Splunk Free.
3. **Target Recognized Certifications:**
   - Start with **CompTIA Security+** or **Cisco Certified CyberOps Associate** (BTL1 is also widely respected).
4. **Leverage Bangladesh Government Programs:**
   - Participate in the **BGD e-GOV CIRT National Cyber Drill**.
   - Look out for the **EDGE Project Cyber Defense training tracks** funded by the ICT Division.

💵 **Starting Salary:** BDT 35,000 - 55,000/month in local SOCs, scaling to BDT 100,000+ within 3 years.''',
        isUser: false,
        timestamp: DateTime.now(),
        badge: 'Career Roadmap',
        suggestedFollowUps: [
          'Try the Server Log Intrusion challenge in Try Before You Choose',
          'View detailed Cybersecurity Analyst job profile',
          'Check BGD e-GOV CIRT details',
        ],
      );
    } else if (q.contains('gov') || q.contains('government') || q.contains('bangladesh') || q.contains('edge') || q.contains('idea')) {
      return AIMessage(
        text: '''### Bangladesh Government Facilities for Tech Students & Professionals

The government of Bangladesh provides extensive training, startup grants, and career pipelines:

1. **EDGE Project (World Bank & ICT Division):**
   - Free/subsidized training in frontier technologies: AI, Cybersecurity, Cloud, and Software Engineering.
   - Subsidized international exam certification vouchers and job placement matchmaking.
2. **iDEA Project (BCC & ICT Division):**
   - Provides up to **BDT 10 Lakh (1,000,000 BDT)** in equity-free innovation grants for student and early-stage tech startups with a prototype.
   - Includes free co-working space at ICT Tower, Agargaon.
3. **B-JET Program (BCC & JICA):**
   - Free 3-month intensive Japanese language and IT engineering training for CSE graduates aiming for direct employment in Tokyo, Japan.
4. **BHTPA Hi-Tech Parks:**
   - Subsidized incubation centers and 10-year income tax exemption for software export businesses in Kaliakoir, Jashore, and Dhaka.
5. **BCS ICT Cadre (BPSC):**
   - Gazette Class-1 government officer positions (Assistant Programmer, Telecom Engineer) driving national e-governance systems.''',
        isUser: false,
        timestamp: DateTime.now(),
        badge: 'Bangladesh Initiatives',
        suggestedFollowUps: [
          'How do I apply for the iDEA Project 10 Lakh grant?',
          'Tell me more about B-JET Japanese training',
          'Explore Bangladesh Government Facilities directory in app',
        ],
      );
    } else {
      return AIMessage(
        text: '''### Pathfinder Mentor Insight

Thank you for your question about "$userQuery".

To help you effectively:
- If you are an **undergraduate student**, focus on building strong core fundamentals: **Data Structures & Algorithms, Object-Oriented Design, Operating Systems, and Relational Databases (SQL)**.
- If you are interested in **higher studies abroad**, maintain a high CGPA (≥ 3.30+), prepare early for **IELTS/TOEFL**, and get involved in undergraduate research.
- If you want to break into the **job market**, build 2-3 substantial projects solving real problems in industries like banking, healthcare, or agriculture, and document them thoroughly on GitHub.

Feel free to ask me about specific fields (AI, Cyber, DevOps), foreign studies in Germany or the US, or Bangladesh government initiatives!''',
        isUser: false,
        timestamp: DateTime.now(),
        suggestedFollowUps: [
          'Can I enter AI without advanced mathematics?',
          'How can I prepare for a master’s degree in Germany?',
          'What scholarships can undergraduate students apply for now?',
          'Which government ICT programmes should I investigate?',
        ],
      );
    }
  }
}
