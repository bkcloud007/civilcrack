import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../core/services/supabase_service.dart';
import '../core/services/auth_service.dart';
import '../core/models/question_model.dart';
import '../widgets/glass_card.dart';
import 'dart:async';

class BattleModeScreen extends StatefulWidget {
  const BattleModeScreen({Key? key}) : super(key: key);

  @override
  State<BattleModeScreen> createState() => _BattleModeScreenState();
}

class _BattleModeScreenState extends State<BattleModeScreen> {
  bool _searching = false;
  String? _opponentId;
  String? _opponentName;
  String? _battleId;
  BattleState _state = BattleState.idle;
  
  List<Question> _questions = [];
  int _currentQuestionIndex = 0;
  int _myScore = 0;
  int _opponentScore = 0;
  int _timeLeft = 30;
  Timer? _timer;
  StreamSubscription? _battleSubscription;

  @override
  void dispose() {
    _timer?.cancel();
    _battleSubscription?.cancel();
    super.dispose();
  }

  Future<void> _findOpponent() async {
    setState(() => _searching = true);

    final userId = AuthService.currentUserId;
    if (userId == null) return;

    try {
      // Call matchmaking function (simplified - should use queue system)
      await Future.delayed(const Duration(seconds: 2));
      
      // Mock opponent for now
      setState(() {
        _opponentId = 'opponent_${DateTime.now().millisecondsSinceEpoch}';
        _opponentName = 'Rival Student';
        _searching = false;
        _state = BattleState.ready;
      });
    } catch (e) {
      setState(() => _searching = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Matchmaking failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _startBattle() async {
    setState(() => _state = BattleState.active);
    
    // Load 5 random questions
    final questionsData = await SupabaseService.client
        .from('questions')
        .select()
        .limit(5);
    
    _questions = (questionsData as List).map((q) => Question.fromJson(q)).toList();
    
    _startQuestionTimer();
  }

  void _startQuestionTimer() {
    _timeLeft = 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        _answerQuestion(null); // Auto-submit no answer
      }
    });
  }

  void _answerQuestion(String? answer) {
    _timer?.cancel();
    
    final question = _questions[_currentQuestionIndex];
    final isCorrect = answer == question.correctAnswer;
    
    if (isCorrect) {
      setState(() => _myScore += 10);
    }
    
    // Simulate opponent answer (random)
    if (DateTime.now().second % 2 == 0) {
      setState(() => _opponentScore += 10);
    }
    
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() => _currentQuestionIndex++);
      _startQuestionTimer();
    } else {
      setState(() => _state = BattleState.finished);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepSpaceBlue,
      appBar: AppBar(
        backgroundColor: AppTheme.cardDark,
        title: Row(
          children: [
            const Icon(Icons.flash_on, color: Colors.amber),
            const SizedBox(width: 8),
            Text(
              'Battle Mode',
              style: GoogleFonts.outfit(color: Colors.white),
            ),
          ],
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    switch (_state) {
      case BattleState.idle:
        return _buildIdleScreen();
      case BattleState.ready:
        return _buildReadyScreen();
      case BattleState.active:
        return _buildBattleScreen();
      case BattleState.finished:
        return _buildResultScreen();
    }
  }

  Widget _buildIdleScreen() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.amber.withOpacity(0.3),
                    Colors.orange.withOpacity(0.1),
                    Colors.transparent,
                  ],
                ),
              ),
              child: const Icon(Icons.flash_on, size: 80, color: Colors.amber),
            ),
            
            const SizedBox(height: 32),
            
            Text(
              '1v1 Battle Mode',
              style: GoogleFonts.outfit(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            
            const SizedBox(height: 16),
            
            Text(
              'Compete against real opponents in\nfast-paced quiz battles!',
              style: GoogleFonts.dmSans(fontSize: 16, color: Colors.white60),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 32),
            
            GlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildRuleItem('⚡', '5 questions'),
                  _buildRuleItem('⏰', '30 seconds per question'),
                  _buildRuleItem('🏆', '+10 points for correct answer'),
                  _buildRuleItem('📊', 'Highest score wins'),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            _searching
                ? Column(
                    children: [
                      CircularProgressIndicator(color: Colors.amber),
                      const SizedBox(height: 16),
                      Text(
                        'Finding opponent...',
                        style: GoogleFonts.dmSans(color: Colors.white70),
                      ),
                    ],
                  )
                : ElevatedButton(
                    onPressed: _findOpponent,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search, color: AppTheme.deepSpaceBlue),
                        const SizedBox(width: 8),
                        Text(
                          'Find Opponent',
                          style: GoogleFonts.dmSans(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.deepSpaceBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildRuleItem(String icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 16),
          Text(
            text,
            style: GoogleFonts.dmSans(fontSize: 16, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildReadyScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Opponent Found!',
            style: GoogleFonts.outfit(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.amber,
            ),
          ),
          
          const SizedBox(height: 32),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildPlayerCard(
                AuthService.getCurrentProfile()?.name ?? 'You',
                Icons.person,
                AppTheme.neonEmerald,
              ),
              
              const SizedBox(width: 32),
              
              const Text('VS', style: TextStyle(fontSize: 32, color: Colors.amber)),
              
              const SizedBox(width: 32),
              
              _buildPlayerCard(
                _opponentName ?? 'Opponent',
                Icons.person_outline,
                Colors.orange,
              ),
            ],
          ),
          
          const SizedBox(height: 48),
          
          ElevatedButton(
            onPressed: _startBattle,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
            ),
            child: Text(
              'START BATTLE',
              style: GoogleFonts.dmSans(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepSpaceBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerCard(String name, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.2),
            border: Border.all(color: color, width: 3),
          ),
          child: Icon(icon, size: 40, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          style: GoogleFonts.dmSans(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildBattleScreen() {
    if (_questions.isEmpty) return const Center(child: CircularProgressIndicator());
    
    final question = _questions[_currentQuestionIndex];
    
    return Column(
      children: [
        // Score header
        Container(
          padding: const EdgeInsets.all(16),
          color: AppTheme.cardDark,
          child: Row(
            children: [
              Expanded(
                child: _buildScoreDisplay(
                  'You',
                  _myScore,
                  AppTheme.neonEmerald,
                ),
              ),
              Column(
                children: [
                  Text(
                    '${_currentQuestionIndex + 1}/${_questions.length}',
                    style: GoogleFonts.dmSans(color: Colors.white70),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$_timeLeft s',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _timeLeft < 10 ? Colors.red : Colors.amber,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: _buildScoreDisplay(
                  _opponentName!,
                  _opponentScore,
                  Colors.orange,
                ),
              ),
            ],
          ),
        ),
        
        // Progress bar
        LinearProgressIndicator(
          value: _timeLeft / 30,
          backgroundColor: Colors.white10,
          valueColor: AlwaysStoppedAnimation(
            _timeLeft < 10 ? Colors.red : Colors.amber,
          ),
        ),
        
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    question.questionText,
                    style: GoogleFonts.dmSans(
                      fontSize: 16,
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                ..._buildBattleOptions(question),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScoreDisplay(String name, int score, Color color) {
    return Column(
      children: [
        Text(
          name,
          style: GoogleFonts.dmSans(color: Colors.white70, fontSize: 12),
          textAlign: TextAlign.center,
        ),
        Text(
          score.toString(),
          style: GoogleFonts.outfit(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildBattleOptions(Question question) {
    final options = [
      ('A', question.optionA),
      ('B', question.optionB),
      ('C', question.optionC),
      ('D', question.optionD),
    ];

    return options.map((opt) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: ElevatedButton(
          onPressed: () => _answerQuestion(opt.$1),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white.withOpacity(0.05),
            padding: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.amber.withOpacity(0.2),
                ),
                child: Center(
                  child: Text(
                    opt.$1,
                    style: GoogleFonts.jetBrainsMono(
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  opt.$2,
                  style: GoogleFonts.dmSans(color: Colors.white, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _buildResultScreen() {
    final won = _myScore > _opponentScore;
    final draw = _myScore == _opponentScore;
    
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              won ? Icons.emoji_events : draw ? Icons.handshake : Icons.sentiment_neutral,
              size: 100,
              color: won ? Colors.amber : Colors.orange,
            ),
            
            const SizedBox(height: 24),
            
            Text(
              won ? '🎉 Victory!' : draw ? 'It\'s a Draw!' : 'Better Luck Next Time',
              style: GoogleFonts.outfit(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            
            const SizedBox(height: 32),
            
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _buildResultRow('Your Score', _myScore, AppTheme.neonEmerald),
                  const Divider(color: Colors.white24),
                  _buildResultRow('Opponent Score', _opponentScore, Colors.orange),
                  const Divider(color: Colors.white24),
                  _buildResultRow(
                    'Difference',
                    (_myScore - _opponentScore).abs(),
                    Colors.amber,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white30),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Exit'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _state = BattleState.idle;
                        _myScore = 0;
                        _opponentScore = 0;
                        _currentQuestionIndex = 0;
                        _questions = [];
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      'Play Again',
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.deepSpaceBlue,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, int value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.dmSans(color: Colors.white70),
          ),
          Text(
            value.toString(),
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

enum BattleState { idle, ready, active, finished }
