class JobPost {
  final String id;
  final String employerId;
  final String companyName;
  final String title;
  final String description;
  final String salary;
  final double? salaryMin;
  final double? salaryMax;
  final String currency;
  final String location;
  final String jobType;
  final String category;
  final String requirements;
  final List<String> skills;
  final String? contactEmail;
  final String? contactPhone;
  final String status;
  final String moderationStatus;
  final String? rejectionReason;
  final bool isFeatured;
  final DateTime? expiresAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const JobPost({
    required this.id,
    required this.employerId,
    this.companyName = '',
    required this.title,
    this.description = '',
    this.salary = '',
    this.salaryMin,
    this.salaryMax,
    this.currency = 'MWK',
    this.location = '',
    this.jobType = 'full-time',
    this.category = '',
    this.requirements = '',
    this.skills = const [],
    this.contactEmail,
    this.contactPhone,
    this.status = 'active',
    this.moderationStatus = 'pending',
    this.rejectionReason,
    this.isFeatured = false,
    this.expiresAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory JobPost.fromJson(Map<String, dynamic> json) {
    return JobPost(
      id: json['id'] as String,
      employerId: json['employer_id'] as String? ?? '',
      companyName: json['company_name'] as String? ?? '',
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      salary: json['salary'] as String? ?? '',
      salaryMin: (json['salary_min'] as num?)?.toDouble(),
      salaryMax: (json['salary_max'] as num?)?.toDouble(),
      currency: json['currency'] as String? ?? 'MWK',
      location: json['location'] as String? ?? '',
      jobType: json['job_type'] as String? ?? 'full-time',
      category: json['category'] as String? ?? '',
      requirements: json['requirements'] as String? ?? '',
      skills: (json['skills'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      contactEmail: json['contact_email'] as String?,
      contactPhone: json['contact_phone'] as String?,
      status: json['status'] as String? ?? 'active',
      moderationStatus: json['moderation_status'] as String? ?? 'pending',
      rejectionReason: json['rejection_reason'] as String?,
      isFeatured: json['is_featured'] as bool? ?? false,
      expiresAt: json['expires_at'] != null ? DateTime.tryParse(json['expires_at'] as String) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : DateTime.now(),
    );
  }
}

class JobApplication {
  final String id;
  final String jobId;
  final String applicantId;
  final String applicantName;
  final String email;
  final String phoneNumber;
  final String? cvUrl;
  final String coverLetter;
  final String message;
  final String status;
  final String? employerNotes;
  final DateTime? reviewedAt;
  final DateTime appliedAt;

  const JobApplication({
    required this.id,
    required this.jobId,
    required this.applicantId,
    this.applicantName = '',
    this.email = '',
    this.phoneNumber = '',
    this.cvUrl,
    this.coverLetter = '',
    this.message = '',
    this.status = 'pending',
    this.employerNotes,
    this.reviewedAt,
    required this.appliedAt,
  });

  factory JobApplication.fromJson(Map<String, dynamic> json) {
    return JobApplication(
      id: json['id'] as String,
      jobId: json['job_id'] as String,
      applicantId: json['applicant_id'] as String,
      applicantName: json['applicant_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '',
      cvUrl: json['cv_url'] as String?,
      coverLetter: json['cover_letter'] as String? ?? '',
      message: json['message'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      employerNotes: json['employer_notes'] as String?,
      reviewedAt: json['reviewed_at'] != null ? DateTime.tryParse(json['reviewed_at'] as String) : null,
      appliedAt: json['applied_at'] != null ? DateTime.parse(json['applied_at'] as String) : DateTime.now(),
    );
  }
}