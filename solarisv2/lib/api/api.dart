class Api {
  static const String companyCodeUrl = 'https://fg34kvb9-5001.inc1.devtunnels.ms';
 // static const String companyCodeUrl =   'https://solarisapi.trackbox.live';
  // static const String companyCodeUrl =
  //     'https://7qh4z02n-5001.inc1.devtunnels.ms';

  static const String companycode = '$companyCodeUrl/api/company/companycode';

  // static const String baseUrl = 'https://7qh4z02n-5000.inc1.devtunnels.ms';
  //static const String baseUrl = 'https://solarisdemoapi.trackbox.live';
  static const String baseUrl = 'https://fg34kvb9-5000.inc1.devtunnels.ms';

  static const String login = '$baseUrl/api/mobile/auth/mobile_login';
  static const String add_lead = '$baseUrl/api/shared/leads';
  static const String leads = '$baseUrl/api/mobile/leads/mobileleadslist';
  // static const String leads = '$baseUrl/mobileleadslist';
  static const String defaultEnquiryFor = '$baseUrl/api/web/enquiry-for';
  static const String leadCustomFields =
      '$baseUrl/api/shared/leads/custom-fields';
  static const String dropdown = '$baseUrl/api/shared/dropdown';
  static const String documents = '$baseUrl/api/shared/documents';
  static const String statusRules = '$baseUrl/api/web/status';
  static const String task = '$baseUrl/api/web/tasks';
  static const String leadTasks = '$baseUrl/api/shared/tasks/lead-tasks';
  static const String nextTaskProcessFlow =
      '$baseUrl/api/shared/task-process-flow/next-task';

  static String taskFollowUp(int taskId) => '$task/$taskId/followup';
  static String statusRuleById(int statusId) => '$statusRules/$statusId';
  static String taskTypeStatuses(int taskTypeId) =>
      '$baseUrl/api/shared/task-type/$taskTypeId/task-type-status';
}
