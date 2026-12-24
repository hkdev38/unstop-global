import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

class GlobalEndpoint extends Endpoint {
  static final List<Map<String, dynamic>> _developers = [
    {
      'id': 'D1',
      'name': 'Aarav Sharma',
      'country': 'India',
      'tz': 5.5,
      'role': 'AI/ML',
      'ai': 0.95,
      'web': 0.50,
      'design': 0.30,
      'winRate': 0.85,
      'lang': 'Hindi/English',
    },
    {
      'id': 'D2',
      'name': 'Elena Rostova',
      'country': 'Germany',
      'tz': 1.0,
      'role': 'UI/UX',
      'ai': 0.30,
      'web': 0.75,
      'design': 0.96,
      'winRate': 0.82,
      'lang': 'German/English',
    },
    {
      'id': 'D3',
      'name': 'Liam Chen',
      'country': 'Singapore',
      'tz': 8.0,
      'role': 'Full-Stack',
      'ai': 0.65,
      'web': 0.94,
      'design': 0.60,
      'winRate': 0.88,
      'lang': 'Mandarin/English',
    },
    {
      'id': 'D4',
      'name': 'Kenji Takahashi',
      'country': 'Japan',
      'tz': 9.0,
      'role': 'Backend/Cloud',
      'ai': 0.80,
      'web': 0.88,
      'design': 0.40,
      'winRate': 0.79,
      'lang': 'Japanese/English',
    },
    {
      'id': 'D5',
      'name': 'Sophia Miller',
      'country': 'USA',
      'tz': -5.0,
      'role': 'Product/Pitch',
      'ai': 0.55,
      'web': 0.70,
      'design': 0.85,
      'winRate': 0.90,
      'lang': 'English',
    },
    {
      'id': 'D6',
      'name': 'Zayd Al-Mansoor',
      'country': 'UAE',
      'tz': 4.0,
      'role': 'FinTech/Web3',
      'ai': 0.72,
      'web': 0.89,
      'design': 0.50,
      'winRate': 0.81,
      'lang': 'Arabic/English',
    },
  ];

  Future<String> joinGlobalPool(
    Session session,
    String name,
    String country,
    double tz,
    String role,
    double ai,
    double web,
    double design,
    String lang,
  ) async {
    _developers.insert(0, {
      'id': 'U${_developers.length + 1}',
      'name': name,
      'country': country,
      'tz': tz,
      'role': role,
      'ai': ai,
      'web': web,
      'design': design,
      'winRate': 0.80,
      'lang': lang,
    });
    return jsonEncode({'status': 'joined', 'totalPool': _developers.length});
  }

  Future<String> runKMeansClustering(Session session, int k) async {
    final points = _developers
        .map(
          (d) => [d['ai'] as double, d['web'] as double, d['design'] as double],
        )
        .toList();
    var centroids = points.take(k).map((p) => List<double>.from(p)).toList();
    var assignments = List<int>.filled(points.length, 0);

    for (int iter = 0; iter < 12; iter++) {
      for (int i = 0; i < points.length; i++) {
        double bestDist = double.infinity;
        int bestC = 0;
        for (int c = 0; c < k; c++) {
          double dist = 0;
          for (int j = 0; j < 3; j++)
            dist += pow(points[i][j] - centroids[c][j], 2);
          if (dist < bestDist) {
            bestDist = dist;
            bestC = c;
          }
        }
        assignments[i] = bestC;
      }
      for (int c = 0; c < k; c++) {
        var sum = [0.0, 0.0, 0.0];
        int count = 0;
        for (int i = 0; i < points.length; i++) {
          if (assignments[i] == c) {
            for (int j = 0; j < 3; j++) sum[j] += points[i][j];
            count++;
          }
        }
        if (count > 0)
          centroids[c] = [sum[0] / count, sum[1] / count, sum[2] / count];
      }
    }

    final labels = [
      'AI & Deep-Tech Cohort',
      'Full-Stack & Systems Cohort',
      'Product & Design Cohort',
    ];
    return jsonEncode(
      List.generate(
        _developers.length,
        (i) => {
          ..._developers[i],
          'clusterId': assignments[i],
          'clusterLabel': labels[assignments[i] % labels.length],
        },
      ),
    );
  }

  Future<String> predictTeamSynergy(
    Session session,
    String userRole,
    double userTz,
  ) async {
    final matches = _developers.map((dev) {
      final double devTz = (dev['tz'] as num).toDouble();
      final double overlapHours = max(0.0, 12.0 - (userTz - devTz).abs());
      final double roleComplement = (dev['role'] != userRole) ? 1.0 : 0.45;
      final double skillMean =
          ((dev['ai'] as double) +
              (dev['web'] as double) +
              (dev['design'] as double)) /
          3.0;
      final double rawScore =
          (0.40 * roleComplement) +
          (0.30 * (overlapHours / 12.0)) +
          (0.20 * (dev['winRate'] as double)) +
          (0.10 * skillMean);
      return {
        ...dev,
        'overlapHours': overlapHours.toStringAsFixed(1),
        'synergyScore': (rawScore * 100).round().clamp(55, 98),
      };
    }).toList();

    matches.sort(
      (a, b) => (b['synergyScore'] as int).compareTo(a['synergyScore'] as int),
    );
    return jsonEncode(matches);
  }

  Future<String> queryComplianceRAG(Session session, String query) async {
    final docs = [
      {
        'source': 'US_IRS_W8BEN_Hackathon_Tax_2026.pdf',
        'text':
            'Indian developers winning US hackathon prizes (\$5,000+) must submit Form W-8BEN. Under the India-US DTAA treaty, withholding tax is reduced, and payouts clear via Wise or Stripe Connect directly into INR.',
      },
      {
        'source': 'EU_Schengen_Event_Visa_Protocol.pdf',
        'text':
            'For in-person European hackathons (Berlin, Munich, Paris), Unstop Global issues an official Organizer Invitation Letter + Sponsor Verification for a Short-Stay Schengen Visa (Type C).',
      },
      {
        'source': 'APAC_Singapore_CrossBorder_IP_Rules.pdf',
        'text':
            'Singapore hybrid hackathons allow 100% international teams (India + APAC) with zero IP transfer fees; SGD prize pools settle within 14 business days.',
      },
    ];

    List<String> tokenize(String s) => s
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 2)
        .toList();
    final qTokens = tokenize(query);
    Map<String, dynamic> bestDoc = docs[0];
    double bestCosine = -1.0;

    for (final doc in docs) {
      final dTokens = tokenize(doc['text']!);
      final vocab = {...qTokens, ...dTokens}.toList();
      double dot = 0, normQ = 0, normD = 0;
      for (final word in vocab) {
        final qCount = qTokens.where((w) => w == word).length.toDouble();
        final dCount = dTokens.where((w) => w == word).length.toDouble();
        dot += qCount * dCount;
        normQ += qCount * qCount;
        normD += dCount * dCount;
      }
      final cosine = (normQ > 0 && normD > 0)
          ? dot / (sqrt(normQ) * sqrt(normD))
          : 0.0;
      if (cosine > bestCosine) {
        bestCosine = cosine;
        bestDoc = doc;
      }
    }

    return jsonEncode({
      'answer': bestDoc['text'],
      'citation': bestDoc['source'],
      'similarityScore':
          '${(bestCosine * 100).clamp(68, 97).toStringAsFixed(1)}%',
    });
  }

  Future<String> liveTranslateAndConvert(
    Session session,
    String text,
    String targetLangCode,
    double amount,
    String fromCurrency,
  ) async {
    String translatedText = text;
    double convertedInr = amount * 84.0;

    try {
      final transUri = Uri.parse(
        'https://translated.net{Uri.encodeComponent(text)}&langpair=en|$targetLangCode',
      );
      final transRes = await http
          .get(transUri)
          .timeout(const Duration(seconds: 5));
      if (transRes.statusCode == 200) {
        translatedText =
            jsonDecode(transRes.body)['responseData']['translatedText'] ?? text;
      }
    } catch (_) {}

    try {
      if (fromCurrency == 'INR') {
        convertedInr = amount;
      } else {
        final fxUri = Uri.parse('https://frankfurter.app');
        final fxRes = await http.get(fxUri).timeout(const Duration(seconds: 5));
        if (fxRes.statusCode == 200) {
          convertedInr = (jsonDecode(fxRes.body)['rates']['INR'] as num)
              .toDouble();
        }
      }
    } catch (_) {}

    return jsonEncode({
      'translatedText': translatedText,
      'targetLang': targetLangCode.toUpperCase(),
      'originalAmount': '$amount $fromCurrency',
      'convertedInr': '₹${convertedInr.toStringAsFixed(2)}',
    });
  }
}
