import 'package:flutter_test/flutter_test.dart';
import 'package:nestiy_mobile_app/api/family_api.dart';
import 'package:nestiy_mobile_app/shared/services/family_service.dart';

void main() {
  group('invitation links', () {
    test('app link', () {
      expect(FamilyService.codeFromLink(Uri.parse('mygrocery://family/join?code=ABCD2345')), 'ABCD2345');
    });
    test('website link, code with a dash in lower case', () {
      expect(FamilyService.codeFromLink(Uri.parse('https://www.nestiy.com/family.html?code=abcd-2345')), 'ABCD2345');
    });
    test('other links are ignored', () {
      expect(FamilyService.codeFromLink(Uri.parse('https://www.nestiy.com/?reset=x')), isNull);
      expect(FamilyService.codeFromLink(Uri.parse('mygrocery://family/join?code=SHORT')), isNull);
      expect(FamilyService.codeFromLink(null), isNull);
    });
  });

  group('family status from nestiy.com', () {
    test('member of someone else\'s family can\'t edit', () {
      final s = FamilyStatus.fromJson({
        'role': 'member',
        'owner': {'id': 1, 'name': 'Ann Lee', 'email': 'ann@x.dev'},
        'members': [
          {'id': 2, 'name': '', 'email': 'ben@x.dev', 'role': 'member'},
        ],
      });
      expect(s.canEdit, isFalse);
      expect(s.isOwner, isFalse);
      expect(s.owner!.displayName, 'Ann Lee');
      expect(s.members.single.displayName, 'ben');
    });
    test('admins and owners can edit; no family counts as owner', () {
      expect(FamilyStatus.fromJson({'role': 'admin'}).canEdit, isTrue);
      expect(FamilyStatus.fromJson({'role': 'owner'}).canEdit, isTrue);
      final none = FamilyStatus.fromJson({'role': 'none'});
      expect(none.canEdit && none.isOwner, isTrue);
    });
  });
}
