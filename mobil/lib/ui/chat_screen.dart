import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../services/muhit_api.dart';
import '../widgets/area_card.dart';
import '../widgets/competitor_map.dart';
import '../widgets/property_card.dart';
import '../widgets/comparison_card.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();

  final TextEditingController _cityController = TextEditingController(
    text: 'Erzincan',
  );

  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> _messages = [];

  bool _isLoading = false;

  Map<String, dynamic>? _lastRequest;
  Map<String, dynamic>? _question;

  String? _error;

  final List<Map<String, dynamic>> _suggestions = [
    {
      'icon': LucideIcons.coffee,
      'title': 'Kafe açmak istiyorum',
      'description': 'Üniversiteye yakın bölgeleri keşfet.',
      'message':
          'Üniversiteye yakın kafe açmak istiyorum. Aylık kiram en fazla 30 bin TL olsun.',
    },
    {
      'icon': LucideIcons.store,
      'title': 'Yeni bir işletme kuracağım',
      'description': 'Rekabetin düşük olduğu bölgeleri araştır.',
      'message': 'Rekabetin düşük olduğu bir bölgede market açmak istiyorum.',
    },
    {
      'icon': LucideIcons.flower2,
      'title': 'Çiçekçi açmak istiyorum',
      'description': 'Hastanelere yakın konumları incele.',
      'message':
          'Hastaneye yakın bir çiçekçi açmak istiyorum. Aylık bütçem 40 bin TL.',
    },
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _cityController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage() async {
    if (_isLoading) return;

    final text = _messageController.text;
    final city = _cityController.text.trim();

    if (text.trim().isEmpty) return;

    if (city.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Lütfen bir şehir girin.')));
      return;
    }

    FocusScope.of(context).unfocus();

    final request = <String, dynamic>{'city': city, 'text': text};

    setState(() {
      _messages.add({'isUser': true, 'text': text});

      _messageController.clear();
    });

    await _analyze(request);
  }

  Future<void> _analyze(Map<String, dynamic> request) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _question = null;
      _lastRequest = Map<String, dynamic>.from(request);
    });

    _scrollToBottom();

    try {
      final response = await MuhitApi.analyze(
        city: request['city'] as String,
        text: request['text'] as String,
        sector: request['sector'] as String?,
        deal: request['deal'] as String?,
      );

      if (!mounted) return;

      final status = response['status'];
      final reply = response['reply']?.toString();

      if (status != 'ok' &&
          status != 'clarify' &&
          status != 'insufficient_data') {
        throw Exception('Beklenmeyen analiz yanıtı.');
      }

      setState(() {
        _messages.add({
          'isUser': false,
          'text': reply ?? 'Analiz yanıtı alındı.',
          'data': response,
        });

        if (status == 'clarify' &&
            response['question'] is Map<String, dynamic>) {
          _question = response['question'];
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _selectOption(String field, String id, String label) async {
    if (_lastRequest == null || _isLoading) return;

    if (!['city', 'sector', 'deal'].contains(field)) {
      return;
    }

    // Kullanıcının ilk isteğini koruyoruz.
    final request = Map<String, dynamic>.from(_lastRequest!);

    // Mevcut seçim seçeneklerini saklıyoruz.
    final rawOptions = _question?['options'];

    final options = rawOptions is List
        ? rawOptions.whereType<Map<String, dynamic>>().toList()
        : <Map<String, dynamic>>[];

    // Seçilmeyen sektörleri belirliyoruz.
    final alternativeOptions = options.where((option) {
      return option['id'] != null && option['id'].toString() != id;
    }).toList();

    // Seçilen alanı isteğe ekliyoruz.
    request[field] = id;

    if (field == 'city') {
      _cityController.text = label;
    }

    setState(() {
      _messages.add({'isUser': true, 'text': label});

      _question = null;
    });

    // Erdem'in backend servisine isteği gönderiyoruz.
    await _analyze(request);

    if (!mounted) return;

    // Hata oluştuysa alternatif gösterme.
    if (_error != null) return;

    // Backend başka bir soru sorduysa onu koru.
    if (_question != null) return;

    if (_messages.isEmpty) return;

    final lastResponse = _messages.last['data'];

    if (lastResponse is! Map) return;

    final status = lastResponse['status'];

    if (status != 'ok' && status != 'insufficient_data') {
      return;
    }

    // Diğer sektörleri ek analiz seçeneği olarak sun.
    if (field == 'sector' && alternativeOptions.isNotEmpty) {
      setState(() {
        _question = {
          'field': 'sector',
          'options': alternativeOptions.map((option) {
            final sectorLabel =
                option['originalLabel']?.toString() ??
                option['label']?.toString() ??
                '';

            return {
              'id': option['id'],
              'label': '$sectorLabel için de analiz yap',
              'originalLabel': sectorLabel,
            };
          }).toList(),
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chatBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: _messages.isEmpty
                  ? _buildWelcomeScreen()
                  : _buildChatMessages(),
            ),

            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  // Üst başlık

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              LucideIcons.mapPin,
              color: Colors.white,
              size: 24,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MUHİT-TİN',
                  style: AppTextStyles.sectionTitle.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: AppColors.brand,
                  ),
                ),

                Text('Konum analiz asistanı', style: AppTextStyles.helper),
              ],
            ),
          ),

          IconButton(
            tooltip: 'Yeni sohbet',
            onPressed: _isLoading
                ? null
                : () {
                    setState(() {
                      _messages.clear();
                      _question = null;
                      _lastRequest = null;
                      _error = null;
                      _messageController.clear();
                    });
                  },
            icon: const Icon(LucideIcons.squarePen, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  // Karşılama ekranı

  Widget _buildWelcomeScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),

          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.primarySubtle,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              LucideIcons.sparkles,
              size: 28,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            'Bugün hangi fırsatı\nkeşfedelim?',
            style: AppTextStyles.pageTitle.copyWith(
              color: AppColors.brand,
              letterSpacing: -0.6,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'İş fikrini ve bütçeni anlat. Senin için uygun bölgeleri, rekabeti ve yatırım fırsatlarını inceleyelim.',
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),

          const SizedBox(height: 24),

          Text('Araştırılacak şehir', style: AppTextStyles.label),

          const SizedBox(height: 8),

          TextField(
            controller: _cityController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              hintText: 'Şehir adı girin',
              prefixIcon: Icon(
                LucideIcons.mapPin,
                color: AppColors.primary,
                size: 20,
              ),
            ),
          ),

          const SizedBox(height: 24),

          Text('Örnek sorular', style: AppTextStyles.cardTitle),

          const SizedBox(height: 12),

          ..._suggestions.map(
            (suggestion) => _buildSuggestionCard(
              suggestion['icon'] as IconData,
              suggestion['title'] as String,
              suggestion['description'] as String,
              suggestion['message'] as String,
            ),
          ),
        ],
      ),
    );
  }

  // Örnek soru kartları

  Widget _buildSuggestionCard(
    IconData icon,
    String title,
    String description,
    String message,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            _messageController.text = message;

            _messageController.selection = TextSelection.collapsed(
              offset: message.length,
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 22),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.label.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(description, style: AppTextStyles.helper),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                const Icon(
                  LucideIcons.arrowUpRight,
                  size: 20,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Analiz filtrelerini karşılaştırmak için düzenler.
  String _normalizeFilter(dynamic value) {
    if (value == null) return '';

    if (value is List) {
      final items =
          value.map((item) => item.toString().trim().toLowerCase()).toList()
            ..sort();

      return items.join('|');
    }

    if (value is num) {
      return value.toDouble().toString();
    }

    return value.toString().trim().toLowerCase();
  }

  // Karşılaştırılabilir önceki analizi bulur.
  Map<String, dynamic>? _findPreviousAnalysis(
    Map<String, dynamic> currentMessage,
  ) {
    final currentData = currentMessage['data'];

    if (currentData is! Map<String, dynamic>) {
      return null;
    }

    if (currentData['status'] != 'ok') {
      return null;
    }

    final currentIntent = currentData['intent'];

    if (currentIntent is! Map) {
      return null;
    }

    final currentLocations = currentData['locations'];

    if (currentLocations is! List || currentLocations.isEmpty) {
      return null;
    }

    final currentIndex = _messages.indexOf(currentMessage);

    if (currentIndex <= 0) return null;

    // Önceki mesajları sondan başa inceler.
    for (int i = currentIndex - 1; i >= 0; i--) {
      final previousMessage = _messages[i];

      if (previousMessage['isUser'] == true) {
        continue;
      }

      final previousData = previousMessage['data'];

      if (previousData is! Map<String, dynamic>) {
        continue;
      }

      if (previousData['status'] != 'ok') {
        continue;
      }

      final previousIntent = previousData['intent'];

      if (previousIntent is! Map) {
        continue;
      }

      final previousLocations = previousData['locations'];

      if (previousLocations is! List || previousLocations.isEmpty) {
        continue;
      }

      final currentSector = _normalizeFilter(currentIntent['sector']);

      final previousSector = _normalizeFilter(previousIntent['sector']);

      // Aynı sektörleri karşılaştırma.
      if (currentSector.isEmpty ||
          previousSector.isEmpty ||
          currentSector == previousSector) {
        continue;
      }

      final currentCity = _normalizeFilter(
        currentIntent['cityId'] ?? currentIntent['city'],
      );

      final previousCity = _normalizeFilter(
        previousIntent['cityId'] ?? previousIntent['city'],
      );

      // Aynı şehir kontrolü.
      if (currentCity.isEmpty || currentCity != previousCity) {
        continue;
      }

      // Ortak filtrelerin kontrolü.
      const filterFields = [
        'district',
        'budget',
        'deal',
        'minArea',
        'focus',
        'avoid',
      ];

      final sameFilters = filterFields.every((field) {
        return _normalizeFilter(currentIntent[field]) ==
            _normalizeFilter(previousIntent[field]);
      });

      if (!sameFilters) continue;

      return previousData;
    }

    return null;
  }

  // Sohbet mesajları

  Widget _buildChatMessages() {
    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      children: [
        ..._messages.map((message) {
          final isUser = message['isUser'] == true;

          final data = message['data'];
          final previousAnalysis = _findPreviousAnalysis(message);
          final competitors = data is Map && data['competitors'] is List
              ? (data['competitors'] as List)
                    .whereType<Map<String, dynamic>>()
                    .toList()
              : <Map<String, dynamic>>[];

          final properties = data is Map && data['properties'] is List
              ? (data['properties'] as List)
                    .whereType<Map<String, dynamic>>()
                    .toList()
              : <Map<String, dynamic>>[];

          final selectedIndex = message['selectedIndex'] as int? ?? 0;

          final mapKey =
              message.putIfAbsent('mapKey', () => GlobalKey()) as GlobalKey;

          final locations =
              data is Map && data['status'] == 'ok' && data['locations'] is List
              ? (data['locations'] as List)
                    .whereType<Map<String, dynamic>>()
                    .take(3)
                    .toList()
              : <Map<String, dynamic>>[];
          // Aynı ildeki diğer taşınmaz adayları
          final otherProperties = data is Map && data['otherProperties'] is List
              ? (data['otherProperties'] as List)
                    .whereType<Map<String, dynamic>>()
                    .toList()
              : <Map<String, dynamic>>[];

          // Seçilen bölgenin kimliği
          final selectedLocationId =
              selectedIndex >= 0 && selectedIndex < locations.length
              ? locations[selectedIndex]['id']?.toString()
              : null;

          // Yalnızca seçilen bölgeye ait taşınmazlar
          final selectedProperties = properties.where((property) {
            final locationId = property['locationId']?.toString();

            return selectedLocationId != null &&
                selectedLocationId.isNotEmpty &&
                locationId == selectedLocationId;
          }).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mesaj balonu
              Align(
                alignment: isUser
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.85,
                  ),
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isUser
                        ? AppColors.userMessage
                        : AppColors.assistantMessage,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isUser ? 18 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 18),
                    ),
                    border: isUser ? null : Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    message['text'] as String,
                    style: AppTextStyles.body.copyWith(
                      color: isUser ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),

              // OTOMATİK SEKTÖR KARŞILAŞTIRMASI
              if (!isUser &&
                  previousAnalysis != null &&
                  data is Map<String, dynamic>) ...[
                ComparisonCard(
                  firstAnalysis: previousAnalysis,
                  secondAnalysis: data,
                ),

                const SizedBox(height: 12),
              ],

              // Backend analiz sonuçları
              if (!isUser && locations.isNotEmpty) ...[
                const SizedBox(height: 8),

                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primarySubtle,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        LucideIcons.chartColumn,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        'Önerilen bölgeler',
                        style: AppTextStyles.cardTitle,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Text(
                  '${locations.length} bölge araştırma için önerildi.',
                  style: AppTextStyles.helper,
                ),

                const SizedBox(height: 16),

                // İnteraktif analiz haritası
                CompetitorMap(
                  key: mapKey,
                  locations: locations,
                  competitors: competitors,
                  properties: properties,
                  selectedIndex: selectedIndex,
                  onLocationSelected: (index) {
                    setState(() {
                      message['selectedIndex'] = index;
                    });
                  },
                ),

                const SizedBox(height: 16),

                // Seçilen bölge bilgisi
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primary, width: 1),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.mapPin,
                        color: AppColors.primary,
                        size: 22,
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Haritada seçilen bölge',
                              style: AppTextStyles.helper,
                            ),

                            const SizedBox(height: 4),

                            Text(
                              locations[selectedIndex]['name']?.toString() ??
                                  'Bölge belirtilmedi',
                              style: AppTextStyles.cardTitle.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // SEÇİLEN BÖLGEDEKİ TAŞINMAZLAR
                const SizedBox(height: 8),

                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.property.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        LucideIcons.building2,
                        color: AppColors.property,
                        size: 22,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        'Eşleşen taşınmazlar',
                        style: AppTextStyles.cardTitle,
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.property.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${selectedProperties.length}',
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.property,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                if (selectedProperties.isNotEmpty) ...[
                  ...selectedProperties.map(
                    (property) => PropertyCard(property: property),
                  ),
                ] else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          LucideIcons.building2,
                          color: AppColors.textSecondary,
                          size: 32,
                        ),

                        const SizedBox(height: 12),

                        Text(
                          'Uygun ilan bulunamadı',
                          style: AppTextStyles.label.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'Seçilen bölgeyle eşleşen bir taşınmaz '
                          'kaydı bulunmuyor. Diğer bölgeleri inceleyebilirsin.',
                          style: AppTextStyles.helper,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],

                // AYNI İLDEKİ DİĞER ADAYLAR
                if (otherProperties.isNotEmpty) ...[
                  const SizedBox(height: 20),

                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Theme(
                      data: Theme.of(
                        context,
                      ).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        childrenPadding: const EdgeInsets.all(12),

                        leading: const Icon(
                          LucideIcons.building2,
                          color: AppColors.property,
                        ),

                        title: Text(
                          'Aynı ildeki diğer adaylar',
                          style: AppTextStyles.label.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        subtitle: Text(
                          '${otherProperties.length} alternatif ilan',
                          style: AppTextStyles.helper,
                        ),

                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: AppColors.infoSubtle,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Bu ilanların seçilen 800 metrelik analiz '
                              'alanında olduğu doğrulanmamıştır.',
                              style: AppTextStyles.helper,
                            ),
                          ),

                          ...otherProperties.map(
                            (property) => PropertyCard(property: property),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // BÖLGE ANALİZLERİ BAŞLIĞI
                Row(
                  children: [
                    const Icon(
                      LucideIcons.chartColumn,
                      color: AppColors.primary,
                      size: 22,
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        'Detaylı bölge analizleri',
                        style: AppTextStyles.cardTitle,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                // Gerçek bölge kartları
                ...locations.asMap().entries.map(
                  (entry) => AreaCard(
                    location: entry.value,
                    index: entry.key,
                    onMapPressed: () {
                      setState(() {
                        message['selectedIndex'] = entry.key;
                      });

                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        final mapContext = mapKey.currentContext;

                        if (mapContext != null && mapContext.mounted) {
                          Scrollable.ensureVisible(
                            mapContext,
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeInOut,
                            alignment: 0.1,
                          );
                        }
                      });
                    },
                  ),
                ),

                // Bilgilendirme
                Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        LucideIcons.info,
                        color: AppColors.primary,
                        size: 20,
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          'Uygunluk puanları mevcut verilere dayalı '
                          'karar destek göstergeleridir. '
                          'Kâr garantisi sunmaz.',
                          style: AppTextStyles.helper,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        }),

        // Ek soru seçenekleri
        if (_question != null) _buildQuestionOptions(),

        // Yükleniyor durumu
        if (_isLoading)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Text(
                    'Bölgeler analiz ediliyor...',
                    style: AppTextStyles.label,
                  ),
                ),
              ],
            ),
          ),

        // Hata durumu
        if (_error != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.errorSubtle,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _error!,
                  style: AppTextStyles.helper.copyWith(color: AppColors.error),
                ),

                const SizedBox(height: 12),

                OutlinedButton.icon(
                  onPressed: _lastRequest == null
                      ? null
                      : () => _analyze(_lastRequest!),
                  icon: const Icon(LucideIcons.refreshCw, size: 18),
                  label: const Text('Tekrar dene'),
                ),
              ],
            ),
          ),
      ],
    );
  }
  // AI ek bilgi istediğinde seçim butonları

  Widget _buildQuestionOptions() {
    final options = _question?['options'];

    if (options is! List) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.whereType<Map>().map((option) {
        final label = option['label']?.toString() ?? '';
        final id = option['id']?.toString() ?? '';

        return OutlinedButton(
          onPressed: () =>
              _selectOption(_question?['field']?.toString() ?? '', id, label),
          child: Text(label),
        );
      }).toList(),
    );
  }

  // Mesaj gönderme alanı

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              minLines: 1,
              maxLines: 4,
              keyboardType: TextInputType.multiline,
              decoration: const InputDecoration(
                hintText: 'İş fikrini anlat...',
                hintMaxLines: 2,
              ),
            ),
          ),

          const SizedBox(width: 12),

          SizedBox(
            width: 50,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _sendMessage,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Icon(
                LucideIcons.arrowUp,
                color: Colors.white,
                size: 24,
                semanticLabel: 'Gönder',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
