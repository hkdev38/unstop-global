import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';
import 'package:unstop_global_client/unstop_global_client.dart';

late Client client;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const envUrl = String.fromEnvironment('SERVER_URL');
  client = Client("https://unstop-global.api.serverpod.space/")
    ..connectivityMonitor = FlutterConnectivityMonitor();
  runApp(const UnstopGlobalApp());
}

class UnstopGlobalApp extends StatelessWidget {
  const UnstopGlobalApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unstop Global AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF38BDF8),
          brightness: Brightness.dark,
        ),
      ),
      home: const GlobalDashboard(),
    );
  }
}

class GlobalDashboard extends StatefulWidget {
  const GlobalDashboard({super.key});
  @override
  State<GlobalDashboard> createState() => _GlobalDashboardState();
}

class _GlobalDashboardState extends State<GlobalDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  String _role = 'AI/ML';
  double _tz = 5.5;
  List<dynamic> _synergy = [];
  List<dynamic> _clusters = [];
  Map<String, dynamic>? _rag;
  Map<String, dynamic>? _fx;
  bool _loading = false;

  final _ragCtrl = TextEditingController(
    text:
        'What are US \$5,000 hackathon tax and payout rules for Indian students?',
  );
  final _pitchCtrl = TextEditingController(
    text:
        'We are building Unstop Global to connect Indian and global developers across timezones.',
  );
  final _nameCtrl = TextEditingController();
  final _countryCtrl = TextEditingController(text: 'India');
  String _lang = 'de';
  String _curr = 'USD';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _loadML();
  }

  Future<void> _loadML() async {
    setState(() => _loading = true);
    try {
      final s = await client.global.predictTeamSynergy(_role, _tz);
      final c = await client.global.runKMeansClustering(3);
      setState(() {
        _synergy = jsonDecode(s);
        _clusters = jsonDecode(c);
      });
    } catch (e) {
      debugPrint('$e');
    }
    setState(() => _loading = false);
  }

  Future<void> _askRag() async {
    setState(() => _loading = true);
    final res = await client.global.queryComplianceRAG(_ragCtrl.text);
    setState(() {
      _rag = jsonDecode(res);
      _loading = false;
    });
  }

  Future<void> _runFx() async {
    setState(() => _loading = true);
    final res = await client.global.liveTranslateAndConvert(
      _pitchCtrl.text,
      _lang,
      5000,
      _curr,
    );
    setState(() {
      _fx = jsonDecode(res);
      _loading = false;
    });
  }

  void _joinDialog() {
    String dialogRole = 'Full-Stack';
    double dialogTz = 1.0;
    String dialogLang = 'German/English';
    double aiSkill = 0.5;
    double webSkill = 0.8;
    double designSkill = 0.6;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Join Global Talent Pool (Custom Profile)'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full Name (e.g. Yuki Tanaka)',
                  ),
                ),
                TextField(
                  controller: _countryCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Country (e.g. Japan, USA, Germany)',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: dialogRole,
                  decoration: const InputDecoration(labelText: 'Primary Role'),
                  items: ['AI/ML', 'Full-Stack', 'UI/UX', 'Product/Pitch']
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => dialogRole = v!),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: dialogLang,
                  decoration: const InputDecoration(
                    labelText: 'Languages Spoken',
                  ),
                  items:
                      [
                            'Hindi/English',
                            'German/English',
                            'Japanese/English',
                            'Spanish/English',
                            'Mandarin/English',
                            'Arabic/English',
                          ]
                          .map(
                            (l) => DropdownMenuItem(value: l, child: Text(l)),
                          )
                          .toList(),
                  onChanged: (v) => setDialogState(() => dialogLang = v!),
                ),
                const SizedBox(height: 12),
                Text(
                  'Timezone: UTC ${dialogTz >= 0 ? "+$dialogTz" : dialogTz}',
                ),
                Slider(
                  value: dialogTz,
                  min: -8,
                  max: 10,
                  divisions: 36,
                  onChanged: (v) => setDialogState(() => dialogTz = v),
                ),
                Text(
                  'AI Skill: ${(aiSkill * 100).round()}% | Web: ${(webSkill * 100).round()}% | Design: ${(designSkill * 100).round()}%',
                ),
                Slider(
                  value: aiSkill,
                  onChanged: (v) => setDialogState(() => aiSkill = v),
                ),
                Slider(
                  value: webSkill,
                  onChanged: (v) => setDialogState(() => webSkill = v),
                ),
                Slider(
                  value: designSkill,
                  onChanged: (v) => setDialogState(() => designSkill = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final name = _nameCtrl.text.trim();
                final country = _countryCtrl.text.trim();
                if (name.isEmpty) return;
                Navigator.of(ctx).pop();
                try {
                  await client.global.joinGlobalPool(
                    name,
                    country,
                    dialogTz,
                    dialogRole,
                    aiSkill,
                    webSkill,
                    designSkill,
                    dialogLang,
                  );
                  _nameCtrl.clear();
                  await _loadML();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '$name ($country • UTC $dialogTz) joined & re-clustered!',
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Could not add user: $e')),
                    );
                  }
                }
              },
              child: const Text('Join & Re-Cluster'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Unstop Global — AI Cross-Border Engine'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: _joinDialog,
              icon: const Icon(Icons.person_add),
              label: const Text('Join Pool'),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(icon: Icon(Icons.handshake), text: 'Supervised Match'),
            Tab(icon: Icon(Icons.hub), text: 'K-Means Clusters'),
            Tab(icon: Icon(Icons.gavel), text: 'RAG Tax/Visa'),
            Tab(icon: Icon(Icons.translate), text: 'Live Pitch & FX'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabs,
              children: [_synergyView(), _clusterView(), _ragView(), _fxView()],
            ),
    );
  }

  Widget _synergyView() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              DropdownButton<String>(
                value: _role,
                items: ['AI/ML', 'Full-Stack', 'UI/UX', 'Product/Pitch']
                    .map(
                      (r) =>
                          DropdownMenuItem(value: r, child: Text('Role: $r')),
                    )
                    .toList(),
                onChanged: (v) {
                  setState(() => _role = v!);
                  _loadML();
                },
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Slider(
                  value: _tz,
                  min: -8,
                  max: 10,
                  divisions: 36,
                  label: 'UTC $_tz',
                  onChanged: (v) => setState(() => _tz = v),
                  onChangeEnd: (_) => _loadML(),
                ),
              ),
            ],
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _synergy.length,
              itemBuilder: (_, i) {
                final d = _synergy[i];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${d['synergyScore']}%')),
                    title: Text(
                      '${d['name']} (${d['country']}) — ${d['role']}',
                    ),
                    subtitle: Text(
                      'Overlap: ${d['overlapHours']} hrs/day • Lang: ${d['lang']}',
                    ),
                    trailing: FilledButton(
                      onPressed: () =>
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Squad Created with ${d['name']}!'),
                            ),
                          ),
                      child: const Text('Connect'),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _clusterView() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _clusters.length,
      itemBuilder: (_, i) {
        final c = _clusters[i];
        return Card(
          child: ListTile(
            leading: Chip(label: Text('Cluster ${c['clusterId'] + 1}')),
            title: Text('${c['name']} (${c['country']})'),
            subtitle: Text(
              '${c['clusterLabel']} | AI: ${c['ai']}, Web: ${c['web']}, Design: ${c['design']}',
            ),
          ),
        );
      },
    );
  }

  Widget _ragView() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _ragCtrl,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Ask Policy / Tax / Visa Question',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _askRag,
            icon: const Icon(Icons.search),
            label: const Text('Retrieve Policy (RAG)'),
          ),
          const SizedBox(height: 16),
          if (_rag != null)
            Card(
              color: Colors.blueGrey.shade900,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Source: ${_rag!['citation']} (${_rag!['similarityScore']})',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.lightBlueAccent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(_rag!['answer']),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _fxView() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _pitchCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Pitch Message (English)',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              DropdownButton<String>(
                value: _lang,
                items: const [
                  DropdownMenuItem(value: 'de', child: Text('German')),
                  DropdownMenuItem(value: 'ja', child: Text('Japanese')),
                  DropdownMenuItem(value: 'es', child: Text('Spanish')),
                  DropdownMenuItem(value: 'hi', child: Text('Hindi')),
                ],
                onChanged: (v) => setState(() => _lang = v!),
              ),
              const SizedBox(width: 16),
              DropdownButton<String>(
                value: _curr,
                items: const [
                  DropdownMenuItem(value: 'USD', child: Text('\$5,000 USD')),
                  DropdownMenuItem(value: 'EUR', child: Text('€5,000 EUR')),
                  DropdownMenuItem(value: 'SGD', child: Text('S\$5,000 SGD')),
                ],
                onChanged: (v) => setState(() => _curr = v!),
              ),
              const Spacer(),
              FilledButton(
                onPressed: _runFx,
                child: const Text('Translate & Convert'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_fx != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Translated (${_fx!['targetLang']}): ${_fx!['translatedText']}',
                    ),
                    const Divider(),
                    Text(
                      'Live Forex: ${_fx!['originalAmount']} ➔ ${_fx!['convertedInr']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.greenAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
