import 'models.dart';
import 'phone.dart';

/// Temporary cap for the first release. The PRD's free tier allows one
/// contact and premium three; billing is not built yet, so we allow three.
const int maxEmergencyContacts = 3;

enum ContactError { nameRequired, invalidPhone, duplicate, limitReached }

/// Returns the first problem found, or null when the contact can be added.
ContactError? validateNewContact({
  required String name,
  required String phone,
  required List<EmergencyContact> existing,
}) {
  if (name.trim().isEmpty) return ContactError.nameRequired;
  final normalized = normalizePhone(phone);
  if (normalized == null) return ContactError.invalidPhone;
  if (existing.any((c) => c.phone == normalized)) return ContactError.duplicate;
  if (existing.length >= maxEmergencyContacts) {
    return ContactError.limitReached;
  }
  return null;
}
