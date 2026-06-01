import 'package:flutter/foundation.dart';

// ─── Enums ────────────────────────────────────────────────────────────────────

enum PathwayType {
  standard,
  competentAuthority,
  specialist,
  expeditedSpecialist,
}

extension PathwayTypeLabel on PathwayType {
  String get label {
    switch (this) {
      case PathwayType.standard:            return 'Standard Pathway';
      case PathwayType.competentAuthority:  return 'Competent Authority Pathway';
      case PathwayType.specialist:          return 'Specialist Pathway';
      case PathwayType.expeditedSpecialist: return 'Expedited Specialist Pathway';
    }
  }
}

enum DocStatus { missing, pending, verified }

enum ConnectionStatus { none, connected }

enum MentorRequestStatus { none, requested }

// ─── Models ───────────────────────────────────────────────────────────────────

class UserProfile {
  final String name;
  final String email;
  final PathwayType pathway;
  final String specialty;
  final String qualificationCountry;

  const UserProfile({
    required this.name,
    required this.email,
    required this.pathway,
    required this.specialty,
    required this.qualificationCountry,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }
}

class AppDocument {
  final String id;
  final String name;
  final String description;
  final int stage;
  DocStatus status;
  String? uploadedAt;

  AppDocument({
    required this.id,
    required this.name,
    required this.description,
    required this.stage,
    this.status = DocStatus.missing,
    this.uploadedAt,
  });
}

class PathwayStage {
  final int number;
  final String name;
  final String description;
  final List<String> checklistIds; // doc IDs that belong to this stage

  const PathwayStage({
    required this.number,
    required this.name,
    required this.description,
    required this.checklistIds,
  });
}

class CommunityPost {
  final String id;
  final String initials;
  final String name;
  final String meta;
  final String body;
  int likes;
  final int comments;
  final String? badge;
  bool likedByMe;

  CommunityPost({
    required this.id,
    required this.initials,
    required this.name,
    required this.meta,
    required this.body,
    required this.likes,
    required this.comments,
    this.badge,
    this.likedByMe = false,
  });
}

class PeerUser {
  final String initials;
  final String name;
  final String detail;
  ConnectionStatus connectionStatus;

  PeerUser({
    required this.initials,
    required this.name,
    required this.detail,
    this.connectionStatus = ConnectionStatus.none,
  });
}

class Mentor {
  final String initials;
  final String name;
  final String specialty;
  final String location;
  final String detail;
  MentorRequestStatus requestStatus;

  Mentor({
    required this.initials,
    required this.name,
    required this.specialty,
    required this.location,
    required this.detail,
    this.requestStatus = MentorRequestStatus.none,
  });
}

class JobListing {
  final String title;
  final String org;
  final String location;
  final List<String> tags;
  final bool isVerified;
  final bool isEducational;
  final String? state;
  final bool isRegional;
  final String? rating;
  bool expressedInterest;

  JobListing({
    required this.title,
    required this.org,
    required this.location,
    required this.tags,
    required this.isVerified,
    this.isEducational = false,
    this.state,
    this.isRegional = false,
    this.rating,
    this.expressedInterest = false,
  });
}

// ─── App State ────────────────────────────────────────────────────────────────

class AppState extends ChangeNotifier {
  UserProfile? _user;
  UserProfile? get user => _user;
  bool get isLoggedIn => _user != null;

  // ── Documents ──────────────────────────────────────────────────────────────
  final List<AppDocument> _documents = [
    AppDocument(id: 'medical_degree',      name: 'Primary medical degree',     description: 'Original or certified copy of your primary medical qualification', stage: 2),
    AppDocument(id: 'transcripts',         name: 'Medical school transcripts', description: 'Official academic transcripts for all years of study',             stage: 2),
    AppDocument(id: 'english_proof',       name: 'English language proficiency', description: 'IELTS Academic (overall 7.0+) or OET result',                    stage: 2),
    AppDocument(id: 'amc_form',            name: 'AMC application form',       description: 'Completed AMC Part 1 registration application',                    stage: 2),
    AppDocument(id: 'passport',            name: 'Passport (certified copy)',  description: 'Certified copy of valid passport — all pages',                     stage: 2),
    AppDocument(id: 'passport_photo',      name: 'Passport-sized photo',       description: 'Recent colour photograph meeting AMC specifications',              stage: 2),
    AppDocument(id: 'good_standing',       name: 'Certificate of good standing', description: 'From every medical board where you hold/held registration',      stage: 3),
    AppDocument(id: 'employment_history',  name: 'Employment history summary', description: 'CV / curriculum vitae covering all clinical experience',           stage: 3),
    AppDocument(id: 'referee_letters',     name: 'Professional referee letters', description: 'Two letters from senior medical practitioners',                  stage: 3),
    AppDocument(id: 'visa_docs',           name: 'Visa / work authorisation',  description: 'Evidence of Australian work rights or visa subclass',             stage: 4),
    AppDocument(id: 'ahpra_app',           name: 'AHPRA registration application', description: 'Completed AHPRA application for provisional registration',     stage: 4),
    AppDocument(id: 'supervision_plan',    name: 'Supervision agreement',      description: 'Signed supervision plan from your prospective employer',           stage: 5),
  ];

  List<AppDocument> get documents => List.unmodifiable(_documents);

  List<AppDocument> get stage2Docs  => _documents.where((d) => d.stage == 2).toList();
  List<AppDocument> get stage3Docs  => _documents.where((d) => d.stage == 3).toList();
  List<AppDocument> get stage4Docs  => _documents.where((d) => d.stage == 4).toList();
  List<AppDocument> get stage5Docs  => _documents.where((d) => d.stage == 5).toList();

  int get totalDocs     => _documents.length;
  int get uploadedDocs  => _documents.where((d) => d.status != DocStatus.missing).length;
  int get verifiedDocs  => _documents.where((d) => d.status == DocStatus.verified).length;
  int get missingDocs   => _documents.where((d) => d.status == DocStatus.missing).length;

  // ── Pathway progress ───────────────────────────────────────────────────────
  // Stage 1 always complete once registered. Stage 2–5 driven by docs + manual milestones.
  int get currentStage {
    final s2done = stage2Docs.every((d) => d.status == DocStatus.verified);
    final s3done = stage3Docs.every((d) => d.status == DocStatus.verified);
    final s4done = stage4Docs.every((d) => d.status == DocStatus.verified);
    if (s4done) return 5;
    if (s3done) return 4;
    if (s2done) return 3;
    return 2;
  }

  double get overallProgress {
    if (_documents.isEmpty) return 0;
    // Each verified doc contributes equally. Stage 1 = 10% baseline.
    final baseline = 0.10;
    final docContrib = (verifiedDocs / totalDocs) * 0.90;
    return baseline + docContrib;
  }

  // ── Community ──────────────────────────────────────────────────────────────
  final List<CommunityPost> _posts = [
    CommunityPost(id: '1', initials: 'PR', name: 'Priya R.', meta: '2h ago · Standard Pathway',
      body: 'Just got my Part 1 results — passed! For anyone preparing: the AMC question bank is essential. Give yourself at least 3 months of focused prep if working full time.',
      likes: 24, comments: 11, badge: 'Verified IMG'),
    CommunityPost(id: '2', initials: 'SL', name: 'Sofia L.', meta: 'Yesterday · Stage 2',
      body: 'Does anyone know if certified document copies need to be done by an Australian notary or can it be done overseas before I arrive?',
      likes: 5, comments: 8),
    CommunityPost(id: '3', initials: 'RB', name: 'Ravi B.', meta: '3 days ago · Stage 3',
      body: 'Just landed my first supervised role in Townsville! The regional pathway was much faster than expected. Happy to share my experience with anyone considering rural placements.',
      likes: 47, comments: 23, badge: 'Mentor'),
    CommunityPost(id: '4', initials: 'AM', name: 'Aisha M.', meta: '5 days ago · Expedited Pathway',
      body: 'For those coming from the UK: the Competent Authority Pathway is genuinely faster. Got my provisional AHPRA in 8 weeks from application. Key is having all docs certified before you submit.',
      likes: 61, comments: 19, badge: 'Verified IMG'),
  ];
  List<CommunityPost> get posts => List.unmodifiable(_posts);

  void toggleLike(String postId) {
    final post = _posts.firstWhere((p) => p.id == postId);
    post.likedByMe = !post.likedByMe;
    post.likes += post.likedByMe ? 1 : -1;
    notifyListeners();
  }

  // ── Connections ────────────────────────────────────────────────────────────
  final List<PeerUser> _peers = [
    PeerUser(initials: 'PR', name: 'Priya R.', detail: 'Standard Pathway · Cardiologist · Passed Part 1 Dec 2025'),
    PeerUser(initials: 'SL', name: 'Sofia L.', detail: 'Standard Pathway · Stage 2 · Graduated Philippines'),
    PeerUser(initials: 'JO', name: 'James O.', detail: 'Standard Pathway · Stage 3 · QLD region'),
    PeerUser(initials: 'FN', name: 'Fatima N.', detail: 'Expedited Specialist Pathway · GP · UK graduate'),
    PeerUser(initials: 'AM', name: 'Aisha M.', detail: 'Competent Authority Pathway · Internist · UK graduate'),
  ];
  List<PeerUser> get peers => List.unmodifiable(_peers);

  void toggleConnection(int index) {
    _peers[index].connectionStatus = _peers[index].connectionStatus == ConnectionStatus.none
        ? ConnectionStatus.connected
        : ConnectionStatus.none;
    notifyListeners();
  }

  int get connectionCount => _peers.where((p) => p.connectionStatus == ConnectionStatus.connected).length;

  // ── Mentors ────────────────────────────────────────────────────────────────
  final List<Mentor> _mentors = [
    Mentor(initials: 'MK', name: 'Dr Michael K.', specialty: 'Cardiologist', location: 'Gold Coast HHS, QLD', detail: 'Matched: Standard Pathway · AHPRA verified'),
    Mentor(initials: 'LP', name: 'Dr Lisa P.',    specialty: 'Internist',    location: 'Royal Melbourne Hospital, VIC', detail: 'Matched: Standard Pathway · AHPRA verified'),
    Mentor(initials: 'AR', name: 'Dr Amit R.',    specialty: 'Cardiologist', location: 'Townsville UHH, QLD', detail: 'Matched: India graduate · AHPRA verified'),
  ];
  List<Mentor> get mentors => List.unmodifiable(_mentors);

  void requestMentorship(int index) {
    _mentors[index].requestStatus = MentorRequestStatus.requested;
    notifyListeners();
  }

  // ── Jobs ───────────────────────────────────────────────────────────────────
  final List<JobListing> _jobs = [
    JobListing(title: 'Cardiologist (Supervised)', org: 'Gold Coast Hospital and Health Service',
      location: 'Gold Coast, QLD', tags: ['Visa sponsorship', 'Standard Pathway', 'Regional incentive'],
      isVerified: true, state: 'QLD'),
    JobListing(title: 'General Internal Medicine', org: 'Townsville University Hospital',
      location: 'Townsville, QLD (Regional)', tags: ['Rural incentive', 'Housing support', 'Supervisor assigned'],
      isVerified: true, state: 'QLD', isRegional: true),
    JobListing(title: 'Cardiology Fellow', org: 'Royal Melbourne Hospital',
      location: 'Melbourne, VIC', tags: ['WBA support', 'Research', 'CSANZ pathway'],
      isVerified: true, state: 'VIC'),
    JobListing(title: 'Australian Healthcare Orientation', org: 'Health Workforce Online',
      location: 'Online · Self-paced', tags: ['Medicare basics', 'PBS', 'Cultural safety'],
      isVerified: false, isEducational: true, rating: '4.8 (312 ratings)'),
    JobListing(title: 'Emergency Medicine (IMG Program)', org: 'Cairns Hospital',
      location: 'Cairns, QLD (Regional)', tags: ['Visa sponsorship', 'IMG-specific', 'Rural incentive'],
      isVerified: true, state: 'QLD', isRegional: true),
    JobListing(title: 'General Practice (Supervised)', org: 'NSW Rural Health',
      location: 'Wagga Wagga, NSW', tags: ['Rural incentive', 'AGPT eligible', 'Visa sponsorship'],
      isVerified: true, state: 'NSW', isRegional: true),
  ];
  List<JobListing> get jobs => List.unmodifiable(_jobs);

  void expressInterest(int index) {
    _jobs[index].expressedInterest = true;
    notifyListeners();
  }

  // ── Auth ───────────────────────────────────────────────────────────────────
  void login({required String name, required String email}) {
    _user = UserProfile(
      name: name,
      email: email,
      pathway: PathwayType.standard,
      specialty: 'General Practitioner',
      qualificationCountry: 'India',
    );
    notifyListeners();
  }

  void register({
    required String name,
    required String email,
    required PathwayType pathway,
    required String specialty,
    required String qualificationCountry,
  }) {
    _user = UserProfile(
      name: name,
      email: email,
      pathway: pathway,
      specialty: specialty,
      qualificationCountry: qualificationCountry,
    );
    notifyListeners();
  }

  void logout() {
    _user = null;
    // Reset any personalised state here if needed
    notifyListeners();
  }

  // ── Document upload (simulated) ────────────────────────────────────────────
  void uploadDocument(String docId) {
    final doc = _documents.firstWhere((d) => d.id == docId);
    doc.status = DocStatus.pending;
    doc.uploadedAt = _now();
    notifyListeners();
  }

  String _now() {
    final d = DateTime.now();
    return '${d.day} ${_month(d.month)} ${d.year}';
  }

  String _month(int m) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return months[m - 1];
  }
}
