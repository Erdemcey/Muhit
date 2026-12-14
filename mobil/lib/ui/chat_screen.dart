import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:intl/intl.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../services/muhit_api.dart';
import '../widgets/area_card.dart';
import '../widgets/competitor_map.dart';
import '../widgets/property_card.dart';
import '../widgets/comparison_card.dart';
import '../widgets/financial_card.dart';
import '../widgets/financial_form.dart';

typedef JsonMap = Map<String, dynamic>;

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();

  final _cityController = TextEditingController(text: 'Erzincan');

  final _scrollController = ScrollController();

  final List<JsonMap> _messages = [];

  bool _isLoading = false;

  int _radius = 800;
  int _requestId = 0;

  String _profile = 'auto';

  JsonMap? _lastRequest;
  JsonMap? _question;
  JsonMap? _economics;

  List<JsonMap> _alternativeOptions = [];

  static const Map<String, String> _profiles = {
    'auto': 'Otomatik',
    'entrepreneur': 'Girişimci',
    'family': 'Aile',
    'merchant': 'Esnaf',
    'branch': 'Şube',
    'planning': 'Planlama',
  };

  @override
  void dispose() {
    _requestId++;
    _messageController.dispose();
    _cityController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  JsonMap _map(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return {};
  }

  List<JsonMap> _list(dynamic value) {
    if (value is! List) return [];

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  String _radiusLabel(int value) {
    return value == 1500 ? '1,5 km' : '$value m';
  }

  String _money(num amount) {
    return '${NumberFormat('#,##0.##', 'tr_TR').format(amount)} TL';
  }

  void _newChat() {
    FocusScope.of(context).unfocus();

    setState(() {
      _requestId++;
      _messages.clear();
      _messageController.clear();
      _lastRequest = null;
      _question = null;
      _economics = null;
      _alternativeOptions = [];
      _isLoading = false;
      _profile = 'auto';
      _radius = 800;
    });

    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _scrollTo(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final target = key.currentContext;

      if (target != null && target.mounted) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          alignment: 0.04,
        );
      }
    });
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    final city = _cityController.text.trim();

    if (_isLoading || text.isEmpty) return;

    if (city.isEmpty) {
      _showMessage('Lütfen bir şehir gir.');
      return;
    }

    if (text.length > 600) {
      _showMessage('Mesaj en fazla 600 karakter olabilir.');
      return;
    }

    final request = <String, dynamic>{
      'city': city,
      'text': text,
      'radiusM': _radius,
      if (_profile != 'auto') 'profile': _profile,
    };

    _alternativeOptions = [];
    _economics = null;
    _messageController.clear();

    await _analyze(request, text);
  }

  Future<void> _analyze(JsonMap request, String userText) async {
    FocusScope.of(context).unfocus();

    final currentId = ++_requestId;
    final messageKey = GlobalKey();

    setState(() {
      _isLoading = true;
      _question = null;
      _lastRequest = Map<String, dynamic>.from(request);

      _messages.add({'isUser': true, 'text': userText, 'key': messageKey});
    });

    _scrollTo(messageKey);

    try {
      final data = await MuhitApi.analyzeRequest(request);

      if (!mounted || currentId != _requestId) return;

      final status = data['status'];
      final intent = _map(data['intent']);

      final isFamily =
          intent['profile'] == 'family' || intent['sector'] == 'family';

      JsonMap? comparison;

      if (status == 'ok' && !isFamily) {
        comparison = _findPreviousAnalysis(data);
      }

      setState(() {
        _isLoading = false;

        if (status == 'clarify') {
          _question = _map(data['question']);
        }

        if (intent['radiusM'] is num) {
          _radius = (intent['radiusM'] as num).toInt();
        }

        if (intent['city'] != null) {
          _cityController.text = intent['city'].toString();
        }

        _messages.add({
          'isUser': false,
          'text':
              data['reply']?.toString() ??
              'Analiz sonucunu görüntüleyebilirsin.',
          'data': data,
          'request': Map<String, dynamic>.from(request),
          'comparison': comparison,
          'selectedIndex': 0,
          'mapKey': GlobalKey(),
          'alternatives': List<JsonMap>.from(_alternativeOptions),
        });
      });

      _scrollTo(messageKey);
    } catch (e) {
      if (!mounted || currentId != _requestId) return;

      setState(() {
        _isLoading = false;

        _messages.add({
          'isUser': false,
          'error': true,
          'text': e.toString().replaceFirst('Exception: ', ''),
          'request': Map<String, dynamic>.from(request),
        });
      });

      _scrollTo(messageKey);
    }
  }

  JsonMap? _findPreviousAnalysis(JsonMap current) {
    final currentIntent = _map(current['intent']);

    if (_list(current['locations']).isEmpty) {
      return null;
    }

    for (final message in _messages.reversed) {
      final previous = _map(message['data']);

      if (previous['status'] != 'ok') continue;

      final previousIntent = _map(previous['intent']);

      if (previousIntent['profile'] == 'family' ||
          previousIntent['sector'] == 'family') {
        continue;
      }

      if (_list(previous['locations']).isEmpty) {
        continue;
      }

      final sameCity =
          (previousIntent['cityId'] ?? previousIntent['city']) ==
          (currentIntent['cityId'] ?? currentIntent['city']);

      final sameFilters =
          [
            'district',
            'budget',
            'deal',
            'minArea',
            'radiusM',
            'profile',
            'focus',
            'avoid',
            'avoidKeys',
          ].every(
            (key) =>
                previousIntent[key].toString() == currentIntent[key].toString(),
          );

      final differentSector =
          previousIntent['sector'] != currentIntent['sector'];

      if (sameCity && sameFilters && differentSector) {
        return previous;
      }
    }

    return null;
  }

  Future<void> _selectOption(JsonMap option) async {
    if (_isLoading || _lastRequest == null || _question == null) {
      return;
    }

    final field = _question!['field']?.toString();

    if (field == null || field.isEmpty) return;

    if (field == 'sector') {
      _alternativeOptions = _list(
        _question!['options'],
      ).where((item) => item['id'] != option['id']).toList();
    }

    final request = <String, dynamic>{
      ..._lastRequest!,
      field: option['id'],
      'radiusM': _radius,
    };

    await _analyze(request, option['label']?.toString() ?? 'Seçim yapıldı');
  }

  Future<void> _analyzeAlternative(JsonMap option, JsonMap request) async {
    if (_isLoading) return;

    _alternativeOptions = [];
    _economics = null;

    final nextRequest = <String, dynamic>{
      ...request,
      'sector': option['id'],
      'radiusM': _radius,
    }..remove('economics');

    await _analyze(nextRequest, '${option['label']} için de analiz yap');
  }

  Future<void> _changeRadius(int value) async {
    if (_radius == value) return;

    setState(() {
      _radius = value;
    });

    if (_lastRequest == null) return;

    final request = <String, dynamic>{..._lastRequest!, 'radiusM': value};

    await _analyze(request, '${_radiusLabel(value)} çevresini incele');
  }

  Future<void> _openFinancialForm(JsonMap request) async {
    if (_isLoading) return;

    final result = await showFinancialForm(context, initial: _economics);

    if (!mounted || result == null) return;

    _economics = result;

    final updatedRequest = <String, dynamic>{
      ...request,
      'economics': result,
      'radiusM': _radius,
    };

    await _analyze(updatedRequest, 'Finansal simülasyonu çalıştır');
  }

  void _useExample(String text) {
    _messageController.text = text;

    _messageController.selection = TextSelection.collapsed(offset: text.length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_messages.isEmpty)
                      _buildWelcome()
                    else
                      for (int i = 0; i < _messages.length; i++)
                        _buildMessage(_messages[i], i == _messages.length - 1),

                    if (_isLoading) _buildLoading(),

                    if (!_isLoading && _question != null) _buildOptions(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            if (_messages.isNotEmpty) _buildCompactRadius(),

            _buildInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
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
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _messages.isEmpty
                      ? 'Konum analiz asistanı'
                      : '${_cityController.text} • '
                            '${_radiusLabel(_radius)}',
                  style: AppTextStyles.helper,
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: _newChat,
            tooltip: 'Yeni sohbet',
            icon: const Icon(
              LucideIcons.squarePen,
              color: AppColors.primary,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),

        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: AppColors.primarySubtle,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(
            LucideIcons.sparkles,
            color: AppColors.primary,
            size: 27,
          ),
        ),

        const SizedBox(height: 18),

        Text(
          'Bugün hangi fırsatı\nkeşfedelim?',
          style: AppTextStyles.pageTitle,
        ),

        const SizedBox(height: 10),

        Text(
          'İş fikrini veya yaşam tercihlerini anlat. '
          'Sana uygun bölgeleri birlikte keşfedelim.',
          style: AppTextStyles.body.copyWith(
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),

        const SizedBox(height: 24),

        Text('Araştırılacak şehir', style: AppTextStyles.label),

        const SizedBox(height: 8),

        TextField(
          controller: _cityController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Şehir gir',
            prefixIcon: Icon(
              LucideIcons.mapPin,
              size: 20,
              color: AppColors.primary,
            ),
          ),
        ),

        const SizedBox(height: 20),

        Text('Kullanım amacı', style: AppTextStyles.label),

        const SizedBox(height: 8),

        DropdownButtonFormField<String>(
          initialValue: _profile,
          isExpanded: true,
          decoration: const InputDecoration(
            prefixIcon: Icon(
              Icons.person_outline_rounded,
              color: AppColors.primary,
            ),
          ),
          items: _profiles.entries.map((entry) {
            return DropdownMenuItem<String>(
              value: entry.key,
              child: Text(entry.value),
            );
          }).toList(),
          onChanged: (value) {
            if (value == null) return;

            setState(() {
              _profile = value;
              _messageController.clear();
            });
          },
        ),

        const SizedBox(height: 20),

        Text('Analiz yarıçapı', style: AppTextStyles.label),

        const SizedBox(height: 10),

        _radiusButtons(),

        const SizedBox(height: 24),

        Text('Örnek sorular', style: AppTextStyles.sectionTitle),

        const SizedBox(height: 12),

        if (_profile == 'family') ...[
          _exampleCard(
            Icons.home_outlined,
            'Kiralık ev arıyorum',
            'Okula ve parka yakın bölgeleri keşfet.',
            'Okula ve parka yakın kiralık ev arıyorum. '
                'Aylık bütçem 20 bin TL.',
          ),
          _exampleCard(
            Icons.local_hospital_outlined,
            'Sağlık hizmetlerine yakın',
            'Günlük ihtiyaçlara erişimi incele.',
            'Hastaneye ve markete yakın bir ev arıyorum.',
          ),
        ] else ...[
          _exampleCard(
            LucideIcons.coffee,
            'Kafe açmak istiyorum',
            'Üniversiteye yakın bölgeleri keşfet.',
            'Üniversiteye yakın kafe açmak istiyorum. '
                'Aylık kiram en fazla 30 bin TL olsun.',
          ),

          _exampleCard(
            LucideIcons.chartColumn,
            'Kafe mi, fırın mı?',
            'İki farklı iş kolunu karşılaştır.',
            'Kafe mi yoksa fırın mı açayım?',
          ),

          _exampleCard(
            LucideIcons.flower2,
            'Çiçekçi açmak istiyorum',
            'Hastaneye yakın bölgeleri incele.',
            'Hastaneye yakın çiçekçi açmak istiyorum.',
          ),

          if (_profile == 'auto')
            _exampleCard(
              Icons.home_outlined,
              'Ailem için ev arıyorum',
              'Okul ve park erişimini değerlendir.',
              'Okula ve parka yakın kiralık ev arıyorum. '
                  'Aylık bütçem 20 bin TL.',
            ),
        ],
      ],
    );
  }

  Widget _exampleCard(
    IconData icon,
    String title,
    String subtitle,
    String text,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        onTap: () => _useExample(text),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.primarySubtle,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: AppColors.primary, size: 21),
        ),
        title: Text(title, style: AppTextStyles.label),
        subtitle: Text(subtitle, style: AppTextStyles.helper),
        trailing: const Icon(
          LucideIcons.arrowUpRight,
          color: AppColors.primary,
          size: 19,
        ),
      ),
    );
  }

  Widget _radiusButtons() {
    return Row(
      children: [
        for (final value in [400, 800, 1500])
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Material(
                color: _radius == value ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _changeRadius(value),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _radius == value
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                    ),
                    child: Text(
                      _radiusLabel(value),
                      style: AppTextStyles.label.copyWith(
                        color: _radius == value
                            ? Colors.white
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCompactRadius() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 2),
      child: _radiusButtons(),
    );
  }

  Widget _buildMessage(JsonMap message, bool isLast) {
    final isUser = message['isUser'] == true;
    final data = _map(message['data']);
    final request = _map(message['request']);

    return Padding(
      key: message['key'] as Key?,
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.82,
              ),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: isUser ? AppColors.primary : AppColors.surface,
                border: isUser ? null : Border.all(color: AppColors.border),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(19),
                  topRight: const Radius.circular(19),
                  bottomLeft: Radius.circular(isUser ? 19 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 19),
                ),
              ),
              child: Text(
                message['text']?.toString() ?? '',
                style: AppTextStyles.body.copyWith(
                  color: isUser ? Colors.white : AppColors.textPrimary,
                  height: 1.5,
                ),
              ),
            ),
          ),

          if (message['error'] == true && isLast)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: OutlinedButton.icon(
                onPressed: () => _analyze(request, 'Tekrar dene'),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Tekrar dene'),
              ),
            ),

          if (data['status'] == 'insufficient_data' && isLast)
            _insufficientData(data, request),

          if (data['status'] == 'ok' && isLast) _buildAnalysis(message),

          if (data['status'] == 'ok' && !isLast)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '${_map(data['intent'])['sectorLabel'] ?? ''} '
                '• ${_list(data['locations']).length} bölge incelendi',
                style: AppTextStyles.helper.copyWith(color: AppColors.primary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _insufficientData(JsonMap data, JsonMap request) {
    final intent = _map(data['intent']);
    final district = intent['district']?.toString();

    if (district == null || district.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: OutlinedButton(
        onPressed: () {
          final cityRequest = JsonMap.from(request);

          cityRequest.remove('district');

          cityRequest['text'] = request['text']
              .toString()
              .replaceAll(
                RegExp(RegExp.escape(district), caseSensitive: false),
                '',
              )
              .trim();

          if (cityRequest['text'].toString().isEmpty) {
            cityRequest['text'] = 'İl genelinde araştır';
          }

          _analyze(cityRequest, 'İl genelinde araştır');
        },
        child: const Text('İlçe filtresini kaldır'),
      ),
    );
  }

  Widget _buildOptions() {
    final options = _list(_question?['options']);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        return OutlinedButton(
          onPressed: () => _selectOption(option),
          child: Text(option['label']?.toString() ?? ''),
        );
      }).toList(),
    );
  }

  bool _validProperty(JsonMap property, JsonMap intent) {
    final expires = property['expiresAt']?.toString();

    if (expires != null && expires.isNotEmpty) {
      final date = DateTime.tryParse(
        expires.length == 10 ? '${expires}T23:59:59+03:00' : expires,
      );

      if (date != null && date.isBefore(DateTime.now())) {
        return false;
      }
    }

    final budget = intent['budget'];
    final price = property['priceTRY'];

    if (budget is num && price is num && price > budget) {
      return false;
    }

    return true;
  }

  Widget _buildAnalysis(JsonMap message) {
    final data = _map(message['data']);
    final request = _map(message['request']);
    final intent = _map(data['intent']);

    final locations = _list(data['locations']);
    final competitors = _list(data['competitors']);

    final properties = _list(
      data['properties'],
    ).where((p) => _validProperty(p, intent)).toList();

    final otherProperties = _list(
      data['otherProperties'],
    ).where((p) => _validProperty(p, intent)).toList();

    final family =
        intent['profile'] == 'family' || intent['sector'] == 'family';

    final comparison = _map(message['comparison']);
    final scenario = _map(data['scenario']);

    final radius = (intent['radiusM'] as num?)?.toInt() ?? _radius;

    final alternatives = _list(message['alternatives']);

    final focusSatisfied = data['focusSatisfied'] != false;

    final selectedIndex = message['selectedIndex'] as int? ?? 0;

    final mapKey = message['mapKey'] as GlobalKey;

    if (locations.isEmpty) {
      return _infoBox('Bu filtreler için gösterilebilecek bölge bulunamadı.');
    }

    final selected = locations[selectedIndex];

    final propertyIds = selected['propertyIds'];

    final selectedProperties = properties.where((property) {
      if (propertyIds is List) {
        return propertyIds.contains(property['id']);
      }

      return property['locationId'] == selected['id'];
    }).toList();

    final propertyCheck = _map(data['propertyCheck']);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),

        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            _tag(intent['city']?.toString() ?? ''),
            _tag(intent['sectorLabel']?.toString() ?? ''),
            _tag(_radiusLabel(radius)),

            if (intent['district'] != null) _tag(intent['district'].toString()),

            if (intent['budget'] is num) _tag(_money(intent['budget'] as num)),

            if (intent['assumedDeal'] == true) _tag('Kiralama varsayıldı'),
          ],
        ),

        if (!focusSatisfied) ...[
          const SizedBox(height: 12),
          _infoBox(
            'Yakınlık tercihin tam olarak karşılanamadı. '
            'Aşağıdaki bölgeler alternatif olarak sunuluyor.',
          ),
        ],

        if (!family && alternatives.isNotEmpty) ...[
          const SizedBox(height: 14),

          for (final option in alternatives)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton.icon(
                onPressed: () => _analyzeAlternative(option, request),
                icon: const Icon(LucideIcons.chartColumn, size: 19),
                label: Text('${option['label']} için de analiz yap'),
              ),
            ),
        ],

        if (!family && comparison.isNotEmpty) ...[
          const SizedBox(height: 18),

          ComparisonCard(firstAnalysis: comparison, secondAnalysis: data),
        ],

        if (!family && scenario.isNotEmpty) ...[
          const SizedBox(height: 18),

          FinancialCard(
            scenario: scenario,
            economics: _map(request['economics']),
          ),
        ],

        if (!family) ...[
          const SizedBox(height: 16),

          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => _openFinancialForm(request),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(LucideIcons.calculator, size: 20),
              label: Text(
                scenario.isEmpty
                    ? 'Finansal simülasyon yap'
                    : 'Simülasyonu güncelle',
              ),
            ),
          ),
        ],

        const SizedBox(height: 24),

        _sectionTitle(LucideIcons.mapPin, 'Önerilen bölgeler'),

        const SizedBox(height: 12),

        CompetitorMap(
          key: mapKey,
          locations: locations,
          competitors: family ? <JsonMap>[] : competitors,
          properties: properties,
          selectedIndex: selectedIndex,
          radiusM: radius,
          isFamily: family,
          competitorsTruncated: data['competitorsTruncated'] == true,
          onLocationSelected: (index) {
            if (index < 0 || index >= locations.length) return;

            setState(() {
              message['selectedIndex'] = index;
            });
          },
        ),

        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppColors.primarySubtle,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withAlpha(70)),
          ),
          child: Row(
            children: [
              const Icon(
                LucideIcons.mapPin,
                color: AppColors.primary,
                size: 22,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Haritada seçilen bölge', style: AppTextStyles.helper),

                    const SizedBox(height: 4),

                    Text(
                      selected['name']?.toString() ?? '',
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

        const SizedBox(height: 22),

        _sectionTitle(
          LucideIcons.building2,
          family ? 'Eşleşen konutlar' : 'Eşleşen taşınmazlar',
        ),

        const SizedBox(height: 12),

        if (selectedProperties.isEmpty)
          _infoBox(
            properties.isEmpty
                ? propertyCheck['note']?.toString() ??
                      'Bu filtrelere uygun ilan bulunamadı.'
                : 'Seçilen bölgede eşleşen ilan bulunamadı. '
                      'Diğer bölgeleri inceleyebilirsin.',
          )
        else
          for (final property in selectedProperties)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: PropertyCard(property: property),
            ),

        if (otherProperties.isNotEmpty) ...[
          const SizedBox(height: 12),

          Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              title: Text(
                'İl genelindeki diğer ilanlar '
                '(${otherProperties.length})',
                style: AppTextStyles.label,
              ),
              subtitle: Text(
                'Önerilen analiz alanlarının dışında',
                style: AppTextStyles.helper,
              ),
              childrenPadding: const EdgeInsets.all(12),
              children: [
                for (final property in otherProperties)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: PropertyCard(property: property),
                  ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 24),

        _sectionTitle(LucideIcons.chartColumn, 'Detaylı bölge analizleri'),

        const SizedBox(height: 12),

        for (int i = 0; i < locations.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: AreaCard(
              location: locations[i],
              index: i,
              isFamily: family,
              radiusM: radius,
              focusSatisfied: focusSatisfied,
              onMapPressed: () {
                setState(() {
                  message['selectedIndex'] = i;
                });

                _scrollTo(mapKey);
              },
            ),
          ),

        _infoBox(
          family
              ? 'Uygunluk puanları mevcut çevre kayıtlarına '
                    'dayanır. Konut ve çevre koşullarını yerinde doğrula.'
              : 'Uygunluk puanları mevcut verilere dayalı karar '
                    'destek göstergeleridir. Kâr garantisi sunmaz.',
        ),
      ],
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 21),

        const SizedBox(width: 10),

        Expanded(child: Text(title, style: AppTextStyles.cardTitle)),
      ],
    );
  }

  Widget _tag(String text) {
    if (text.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.primarySubtle,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: AppTextStyles.helper.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _infoBox(String text) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primarySubtle,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(LucideIcons.info, color: AppColors.primary, size: 18),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              text,
              style: AppTextStyles.helper.copyWith(
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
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
              'Bölgeler ve çevre verileri inceleniyor…',
              style: AppTextStyles.body,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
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
              enabled: !_isLoading,
              minLines: 1,
              maxLines: 4,
              maxLength: 600,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                counterText: '',
                hintText: _profile == 'family'
                    ? 'Nasıl bir ev arıyorsun?'
                    : 'Ne araştırmak istiyorsun?',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          Material(
            color: _isLoading ? AppColors.border : AppColors.primary,
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: _isLoading ? null : _sendMessage,
              child: const SizedBox(
                width: 50,
                height: 50,
                child: Icon(LucideIcons.arrowUp, color: Colors.white, size: 24),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
