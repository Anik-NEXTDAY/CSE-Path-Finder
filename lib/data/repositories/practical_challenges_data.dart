import '../models/practical_challenge.dart';

class PracticalChallengesData {
  static const List<PracticalChallenge> challenges = [
    PracticalChallenge(
      id: 'challenge_cyber_log',
      title: 'Defensive SOC Challenge: Identify Brute-Force Intrusion in Server Logs',
      field: 'Cybersecurity',
      difficulty: 'Beginner',
      objective: 'Analyze an authentic simulated server authentication log stream to detect an unauthorized brute-force attack, identify the attacker’s IP address, and find the breached account.',
      requiredKnowledge: 'Basic understanding of user logins, IP addresses, HTTP status codes, and timestamps.',
      instructions: 'Review the 10 log entries below. Find the anomalous pattern where repeated failed login attempts occur in rapid succession followed by an unauthorized successful login.',
      scenarioContext: 'At 02:14 AM, the security alert system in a commercial bank’s customer portal logged multiple failed authentication attempts against employee accounts.',
      interactiveType: 'security_hash',
      simulationData: {
        'logs': [
          {'id': 1, 'time': '02:14:01', 'ip': '192.168.1.105', 'user': 'admin', 'status': 'FAILED 401', 'country': 'BD'},
          {'id': 2, 'time': '02:14:03', 'ip': '192.168.1.105', 'user': 'admin', 'status': 'FAILED 401', 'country': 'BD'},
          {'id': 3, 'time': '02:14:05', 'ip': '192.168.1.105', 'user': 'admin', 'status': 'FAILED 401', 'country': 'BD'},
          {'id': 4, 'time': '02:14:08', 'ip': '45.154.255.89', 'user': 'root', 'status': 'FAILED 401', 'country': 'RU'},
          {'id': 5, 'time': '02:14:09', 'ip': '45.154.255.89', 'user': 'admin', 'status': 'FAILED 401', 'country': 'RU'},
          {'id': 6, 'time': '02:14:10', 'ip': '45.154.255.89', 'user': 'supervisor', 'status': 'FAILED 401', 'country': 'RU'},
          {'id': 7, 'time': '02:14:11', 'ip': '45.154.255.89', 'user': 'finance_lead', 'status': 'SUCCESS 200', 'country': 'RU'},
          {'id': 8, 'time': '02:15:30', 'ip': '103.112.54.12', 'user': 'john_doe', 'status': 'SUCCESS 200', 'country': 'BD'},
        ],
        'correctIp': '45.154.255.89',
        'compromisedUser': 'finance_lead',
        'remediationOptions': [
          'Immediately block IP 45.154.255.89 on firewall & force password reset on finance_lead with MFA',
          'Ignore the logs because it finally succeeded',
          'Turn off the entire bank server forever',
        ],
      },
      expectedOutput: 'Attacker IP: 45.154.255.89 | Compromised Account: finance_lead | Immediate Action: Firewall IP Drop & Revoke Session Tokens.',
      reflectionQuestions: [
        'Why did the attacker try "root", "admin", and "supervisor" before targeting "finance_lead"?',
        'How would multi-factor authentication (MFA) have completely prevented this breach even after the password was cracked?',
        'Does the fast 1-second cadence between attempts indicate a human typing or an automated Python brute-force script?',
      ],
      suggestedNextSteps: [
        'Explore the Cybersecurity Analyst career path in Module 3',
        'Try the TryHackMe "Intro to SIEM & Splunk" free interactive module',
        'Learn about Fail2ban and IP rate-limiting on Linux servers',
      ],
    ),
    PracticalChallenge(
      id: 'challenge_sql_query',
      title: 'Database Engineering: Querying Hospital ICU Bed Availability',
      field: 'Database Engineering',
      difficulty: 'Beginner',
      objective: 'Write and test a simulated SQL SELECT query to filter critical patients needing immediate ICU allocation.',
      requiredKnowledge: 'Basic relational concept: tables with columns (patient_id, name, triage_score, oxygen_level, needs_icu).',
      instructions: 'Filter patients whose oxygen level is below 92% OR whose triage_score is 1 (immediate resuscitation).',
      scenarioContext: 'The hospital emergency dashboard needs a fast SQL query to surface critical triage cases so the ICU ward can prepare ventilators.',
      interactiveType: 'sql_query',
      simulationData: {
        'initialQuery': 'SELECT name, oxygen_level, triage_score FROM patients WHERE oxygen_level < 92 OR triage_score = 1;',
        'mockTable': [
          {'id': 101, 'name': 'Rahim Uddin', 'oxygen_level': 96, 'triage_score': 3, 'icu': 'No'},
          {'id': 102, 'name': 'Fatema Begum', 'oxygen_level': 88, 'triage_score': 1, 'icu': 'URGENT'},
          {'id': 103, 'name': 'Kamal Hossain', 'oxygen_level': 94, 'triage_score': 1, 'icu': 'URGENT'},
          {'id': 104, 'name': 'Suraiya Akter', 'oxygen_level': 89, 'triage_score': 2, 'icu': 'URGENT'},
          {'id': 105, 'name': 'Tanvir Ahmed', 'oxygen_level': 98, 'triage_score': 4, 'icu': 'No'},
        ],
      },
      expectedOutput: '3 critical patients returned: Fatema Begum (88% O2), Kamal Hossain (Triage 1), Suraiya Akter (89% O2).',
      reflectionQuestions: [
        'Why is a relational database with indexes on oxygen_level and triage_score faster than scanning every patient record manually?',
        'What would happen if two doctors tried to admit a patient to the last available ICU bed simultaneously without database transaction locks?',
      ],
      suggestedNextSteps: [
        'Explore the Database Administrator (DBA) and Backend Engineer career paths',
        'Complete SQLZoo or Mode Analytics interactive SQL tutorials',
      ],
    ),
    PracticalChallenge(
      id: 'challenge_ai_classifier',
      title: 'AI & Data: Tuning a Fraud Decision Boundary Simulator',
      field: 'Artificial Intelligence',
      difficulty: 'Beginner to Intermediate',
      objective: 'Adjust the decision probability threshold of a simulated loan fraud detection model to minimize false negatives (missed frauds) while keeping false rejections reasonable.',
      requiredKnowledge: 'Understanding trade-offs between Precision (how accurate alerts are) and Recall (how many frauds are caught).',
      instructions: 'Use the interactive threshold slider to observe the trade-off between caught frauds and inconvenienced legitimate customers.',
      scenarioContext: 'A digital micro-lending app processes 10,000 daily loan requests. Lending to a fraudster loses 100% of the loan amount; rejecting an honest customer loses future interest revenue.',
      interactiveType: 'ai_classifier',
      simulationData: {
        'defaultThreshold': 0.50,
        'fraudCases': 100,
        'legitimateCases': 9900,
      },
      expectedOutput: 'Optimal threshold around 0.35 - 0.40 catches 95%+ of frauds while keeping false rejection of good users below 3%.',
      reflectionQuestions: [
        'Why is a threshold of 0.50 not always the best choice in high-risk financial or medical systems?',
        'If a cancer detection model must choose between false alarms and missing a tumor, which one should it prioritize?',
      ],
      suggestedNextSteps: [
        'Explore the Machine Learning Engineer and Data Scientist career paths',
        'Learn about the Confusion Matrix, ROC-AUC curves, and F1-Score in Coursera Andrew Ng ML course',
      ],
    ),
    PracticalChallenge(
      id: 'challenge_network_routing',
      title: 'Networking: Subnet Calculation & Packet Gateway Route',
      field: 'Networking & Infrastructure',
      difficulty: 'Beginner',
      objective: 'Determine whether a client computer with IP 192.168.10.45/26 can ping a database server on 192.168.10.75 without crossing a default gateway router.',
      requiredKnowledge: 'Subnet masks, CIDR notation (/24 vs /26), and local broadcast domains.',
      instructions: 'Calculate the valid host range for the /26 subnet (block size of 64). Identify if both IPs belong to the same subnet block (0-63 or 64-127).',
      scenarioContext: 'An enterprise bank is segmenting its teller workstations from the backend database server to prevent direct unauthorized access.',
      interactiveType: 'network_packet',
      simulationData: {
        'clientIp': '192.168.10.45',
        'serverIp': '192.168.10.75',
        'mask': '/26 (255.255.255.192)',
        'subnet1Range': '192.168.10.0 - 192.168.10.63',
        'subnet2Range': '192.168.10.64 - 192.168.10.127',
      },
      expectedOutput: 'Different subnets! 192.168.10.45 is in Subnet 1 (0-63), while 192.168.10.75 is in Subnet 2 (64-127). Traffic MUST pass through the router/firewall gateway.',
      reflectionQuestions: [
        'Why is it a security best practice to place backend databases on a different subnet from employee workstations?',
        'How does an enterprise firewall inspect traffic flowing between subnets?',
      ],
      suggestedNextSteps: [
        'Explore the Network Engineer and Cloud Infrastructure career tracks',
        'Download Cisco Packet Tracer and build a simulated 3-router network',
      ],
    ),
  ];
}
