# Gemma 2B AI Tutor Integration Guide

## Overview
CivilAura uses Gemma 2B (2 billion parameter model) for on-device AI tutoring via TensorFlow Lite.

**Why Gemma 2B?**
- ✅ Runs on-device (no API costs, works offline)
- ✅ Small footprint (~1.4GB quantized)
- ✅ Fast inference on modern Android devices
- ✅ Conversational & context-aware
- ✅ Free to use (Apache 2.0 license)

---

## Prerequisites

1. **Flutter Packages:**
```bash
flutter pub add tflite_flutter
flutter pub add tflite_flutter_helper
```

2. **Model Files:**
Download Gemma 2B TFLite model:
- **Model**: Gemma 2B INT4 quantized (~1.4GB)
- **Tokenizer**: SentencePiece tokenizer
- **Source**: https://ai.google.dev/gemma/docs/tflite

Place in: `mobile/assets/models/`

---

## Implementation Steps

### 1. Add Model to Assets

**pubspec.yaml:**
```yaml
flutter:
  assets:
    - assets/models/gemma-2b-it-int4.tflite
    - assets/models/tokenizer.model
```

### 2. Create TFLite Service

**lib/core/services/gemma_service.dart:**

```dart
import 'package:tflite_flutter/tflite_flutter.dart';
import 'dart:typed_data';

class GemmaService {
  static Interpreter? _interpreter;
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Load model
      _interpreter = await Interpreter.fromAsset(
        'assets/models/gemma-2b-it-int4.tflite',
        options: InterpreterOptions()
          ..threads = 4
          ..useNnApiForAndroid = true,
      );

      _isInitialized = true;
      print('Gemma 2B loaded successfully');
    } catch (e) {
      print('Failed to load Gemma: $e');
    }
  }

  static Future<String> generateResponse(
    String prompt, {
    int maxTokens = 256,
    double temperature = 0.7,
  }) async {
    if (!_isInitialized) await initialize();
    if (_interpreter == null) throw Exception('Model not loaded');

    // Tokenize input
    final inputTokens = await _tokenize(prompt);

    // Prepare input tensor
    final input = [inputTokens];

    // Prepare output tensor
    final output = List.filled(1, List.filled(maxTokens, 0));

    // Run inference
    _interpreter!.run(input, output);

    // Detokenize output
    final response = await _detokenize(output[0]);

    return response;
  }

  static Future<List<int>> _tokenize(String text) async {
    // TODO: Implement SentencePiece tokenizer
    // For now, simple word-splitting (replace with proper tokenizer)
    return text.split(' ').map((w) => w.hashCode % 32000).toList();
  }

  static Future<String> _detokenize(List<int> tokens) async {
    // TODO: Implement SentencePiece detokenizer
    return tokens.map((t) => String.fromCharCode(t % 128)).join();
  }

  static void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isInitialized = false;
  }
}
```

### 3. Update AI Tutor Screen

**Replace mock responses in `ai_tutor_screen.dart`:**

```dart
Future<String> _getAIResponse(String userMessage) async {
  try {
    // Build context-aware prompt
    final context = widget.questionText != null
        ? 'Question: ${widget.questionText}\n'
          'Correct Answer: ${widget.correctAnswer}\n'
          'User Question: $userMessage\n\n'
          'Explain clearly and concisely:'
        : 'You are a civil engineering tutor. Answer: $userMessage';

    // Get AI response
    final response = await GemmaService.generateResponse(
      context,
      maxTokens: 300,
      temperature: 0.7,
    );

    return response;
  } catch (e) {
    return 'Sorry, I encountered an error. Please try again.';
  }
}
```

### 4. Initialize on App Start

**lib/main.dart:**

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Gemma model in background
  GemmaService.initialize();

  runApp(MyApp());
}
```

---

## Advanced Features

### 1. Context Retention (Chat History)

```dart
class AITutorScreen extends StatefulWidget {
  final List<String> _conversationHistory = [];

  Future<String> _getAIResponse(String userMessage) async {
    // Build conversation context
    final context = _conversationHistory.join('\n') + '\nUser: $userMessage';

    final response = await GemmaService.generateResponse(context);

    // Update history
    _conversationHistory.add('User: $userMessage');
    _conversationHistory.add('AI: $response');

    // Limit history to last 10 messages (memory constraint)
    if (_conversationHistory.length > 20) {
      _conversationHistory.removeRange(0, _conversationHistory.length - 20);
    }

    return response;
  }
}
```

### 2. Adaptive Difficulty

```dart
String _buildAdaptivePrompt(String question, String userLevel) {
  switch (userLevel) {
    case 'beginner':
      return 'Explain in simple terms with examples:\n$question';
    case 'intermediate':
      return 'Provide detailed explanation with formulas:\n$question';
    case 'advanced':
      return 'Give in-depth analysis with code references:\n$question';
    default:
      return question;
  }
}
```

### 3. Specialized Prompts

```dart
Map<String, String> promptTemplates = {
  'explain_concept': '''
You are a civil engineering professor. Explain this concept clearly:
{concept}

Include:
1. Definition
2. Real-world applications
3. Key formulas
4. Common mistakes
''',
  
  'solve_problem': '''
Solve this step-by-step:
{problem}

Show:
1. Given data
2. Required formula
3. Step-by-step solution
4. Final answer with units
''',
  
  'code_reference': '''
Explain relevant IS code provisions for:
{topic}

Include:
- Code number (IS 456, IS 800, etc.)
- Key clauses
- Practical implications
''',
};
```

---

## Performance Optimization

### 1. Lazy Loading
Load model only when AI Tutor screen is opened:

```dart
@override
void initState() {
  super.initState();
  _initializeAI();
}

Future<void> _initializeAI() async {
  setState(() => _loading = true);
  await GemmaService.initialize();
  setState(() => _loading = false);
}
```

### 2. Response Caching

```dart
class ResponseCache {
  static final Map<String, String> _cache = {};

  static String? get(String question) => _cache[question];

  static void set(String question, String response) {
    _cache[question] = response;
    
    // Limit cache size
    if (_cache.length > 50) {
      _cache.remove(_cache.keys.first);
    }
  }
}
```

### 3. Background Inference

```dart
import 'package:flutter/foundation.dart';

Future<String> _getAIResponseAsync(String message) async {
  return await compute(_runInference, message);
}

static String _runInference(String message) {
  // Run inference in isolate
  return GemmaService.generateResponse(message);
}
```

---

## Testing

**Test Questions:**
```dart
final testCases = [
  'Explain the difference between one-way and two-way slabs',
  'What is the purpose of stirrups in a beam?',
  'Calculate the bending moment for a simply supported beam with UDL',
  'What are the factors affecting the strength of concrete?',
];

for (final question in testCases) {
  final response = await GemmaService.generateResponse(question);
  print('Q: $question\nA: $response\n---\n');
}
```

---

## Troubleshooting

**Issue 1: Model too large for APK**
- ✅ Solution: Download model on first app launch
- Use Firebase Storage or CDN
- Show progress dialog during download

**Issue 2: Slow inference on older devices**
- ✅ Increase quantization (INT8 instead of INT4)
- Reduce `maxTokens` to 128
- Use GPU delegation: `options.addDelegate(GpuDelegateV2())`

**Issue 3: Out of memory**
- ✅ Limit conversation history to 10 messages
- Clear cache periodically
- Use smaller model variant (Gemma 1.1B)

---

## Production Checklist

- [ ] Model downloaded and placed in assets
- [ ] TensorFlow Lite packages added
- [ ] GemmaService implemented
- [ ] AI Tutor screen integrated
- [ ] Tested on real Android device (not emulator)
- [ ] Response caching implemented
- [ ] Error handling added
- [ ] Performance optimized (GPU delegation)
- [ ] User feedback mechanism (thumbs up/down)

---

## Alternative: Cloud-based AI (Fallback)

If on-device fails, use Google AI Studio API:

```dart
import 'package:google_generative_ai/google_generative_ai.dart';

final model = GenerativeModel(
  model: 'gemini-1.5-flash',
  apiKey: 'YOUR_API_KEY',
);

final response = await model.generateContent([
  Content.text('Explain RCC beam design'),
]);

print(response.text);
```

**Note:** This requires internet and has API costs (~$0.00025/1K tokens).

---

**Recommendation:** Start with cloud-based for rapid testing, then migrate to on-device Gemma 2B for production.
