import 'package:flutter_test/flutter_test.dart';
import 'package:solarisv2/task/task_model.dart';
import 'package:solarisv2/task/task_process_flow_model.dart';

void main() {
  group('TaskItem.fromJson', () {
    test('parses enquiryForIds, processFlowString, and empty status', () {
      final item = TaskItem.fromJson({
        'taskId': 42,
        'leadId': 12,
        'leadName': 'Rahul',
        'taskName': 'Site Visit',
        'taskTypeId': 3,
        'taskStatusName': '',
        'enquiryForId': [1, 4],
        'enquiryFor': ['Solar', 'Inverter'],
        'processFlowString': '1-3-5',
      });

      expect(item.id, 42);
      expect(item.statusName, isEmpty);
      expect(item.enquiryForIds, [1, 4]);
      expect(item.processFlowString, '1-3-5');
    });
  });

  group('TaskProcessFlowResponse.fromJson', () {
    test('parses event selection and next tasks', () {
      final resp = TaskProcessFlowResponse.fromJson({
        'success': true,
        'data': {
          'leadId': 123,
          'requiresEventSelection': false,
          'flow': {
            'flowId': 10,
            'processFlowString': '1-3-5',
            'updateInLeadStatus': 1,
            'leadStatusId': 2,
            'leadStatusName': 'Qualified',
          },
          'customFields': [
            {
              'id': 1,
              'flowId': 10,
              'customFieldId': 12,
              'customFieldName': 'Roof Type',
              'customFieldType': 'dropdown',
              'isViewOnly': 0,
              'isEvent': 1,
              'isDataEntry': 1,
              'isMandatory': 1,
              'fieldName': 'roof_type',
              'options': [
                {'optionId': 4, 'optionLabel': 'Flat'},
              ],
            },
          ],
          'documents': [
            {
              'processFlowDocumentId': 3,
              'flowId': 10,
              'documentTypeId': 7,
              'documentName': 'Site Photo',
              'isView': 1,
              'isSelect': 1,
              'isMandatory': 1,
              'documentPath': null,
            },
          ],
          'nextTasks': [
            {
              'flowTaskId': 8,
              'flowId': 10,
              'taskTypeId': 6,
              'taskName': 'Design Proposal',
              'showUser': 1,
              'userName': 'John Doe',
            },
          ],
        },
      });

      expect(resp.requiresEventSelection, isFalse);
      expect(resp.flow?.leadStatusName, 'Qualified');
      expect(resp.customFields.single.isMandatory, isTrue);
      expect(resp.documents.single.isMandatory, isTrue);
      expect(resp.nextTasks.single.userName, 'John Doe');
    });
  });
}
