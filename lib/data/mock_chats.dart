import '../models/chat_message.dart';

final Map<String, List<ChatMessage>> mockChats = {
  'pro-001': [
    ChatMessage(
      id: 'm1',
      senderId: 'pro-001',
      text: 'Szia! Megnéztem a kérésed, 15 percen belül ott tudok lenni.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 12)),
      isRead: true,
    ),
    ChatMessage(
      id: 'm2',
      senderId: 'user-001',
      text: 'Nagyszerű, köszönöm! Az 5. emeleten vagyok, Kossuth u. 12.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 11)),
      isRead: true,
    ),
    ChatMessage(
      id: 'm3',
      senderId: 'pro-001',
      text: 'Rendben, megvan a cím. Útban vagyok!',
      timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
      isRead: true,
    ),
    ChatMessage(
      id: 'm4',
      senderId: 'user-001',
      text: 'Kell esetleg valamilyen speciális szerszám?',
      timestamp: DateTime.now().subtract(const Duration(minutes: 8)),
      isRead: true,
    ),
    ChatMessage(
      id: 'm5',
      senderId: 'pro-001',
      text: 'Nem, minden van nálam. Ha van, a régi biztosítékot tegyük félre, hátha szükség lesz rá.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 7)),
      isRead: true,
    ),
    ChatMessage(
      id: 'm6',
      senderId: 'user-001',
      text: 'Oké, félretettem. Várjuk!',
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      isRead: false,
    ),
  ],
  'pro-002': [
    ChatMessage(
      id: 'n1',
      senderId: 'user-001',
      text: 'Szia Anna! Időpontot szeretnék foglalni hajvágásra.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: true,
    ),
    ChatMessage(
      id: 'n2',
      senderId: 'pro-002',
      text: 'Szia! Persze, mikor felelnél számodra? Ezen a héten szombaton van szabad helyem.',
      timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 45)),
      isRead: true,
    ),
    ChatMessage(
      id: 'n3',
      senderId: 'user-001',
      text: 'Szombat délelőtt tökéletes lenne, mondjuk 10 körül?',
      timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 30)),
      isRead: true,
    ),
    ChatMessage(
      id: 'n4',
      senderId: 'pro-002',
      text: 'Pontban 10:00 szabad! Feliratlak. Cím: Budapest, Nagy utca 5. Csengő: Anna.',
      timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 20)),
      isRead: false,
    ),
  ],
};

final List<String> mockAutoReplies = [
  'Rendben, megértettem! Hamarosan ott vagyok.',
  'Köszönöm az infót, nagyon hasznos!',
  'Oké, figyelembe veszem. Mindent meg fogok oldani.',
  'Jól hangzik! Hamarosan jelzek.',
  'Megvan, köszönöm! Út közben vagyok.',
  'Rendben, pár percen belül ott vagyok nálad.',
  '👍 Oké!',
  'Igen, természetesen. Nem lesz probléma.',
];
