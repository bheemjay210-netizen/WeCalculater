import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CalcVaultApp());
}

class CalcVaultApp extends StatelessWidget {
  const CalcVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F1115),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF5E8A),
          secondary: Color(0xFFFF9EBB),
        ),
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _expression = '';
  String _display = '0';

  void _onKeyPress(String key) {
    setState(() {
      if (key == 'C') {
        _expression = '';
        _display = '0';
        return;
      }

      if (key == '⌫') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
          _display = _expression.isEmpty ? '0' : _expression;
        }
        return;
      }

      if (key == '=') {
        // Secret unlock code: 23+72
        if (_expression.replaceAll(' ', '') == '23+72') {
          _expression = '';
          _display = '0';
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SecretSpaceScreen()),
          );
          return;
        }

        _display = _evaluateSimple(_expression);
        return;
      }

      _expression += key;
      _display = _expression;
    });
  }

  String _evaluateSimple(String exp) {
    final clean = exp.replaceAll('×', '*').replaceAll('÷', '/').replaceAll(' ', '');
    final match = RegExp(r'^(-?\d+(?:\.\d+)?)([+\-*/])(-?\d+(?:\.\d+)?)$').firstMatch(clean);
    if (match == null) return exp.isEmpty ? '0' : exp;

    final a = double.tryParse(match.group(1)!);
    final op = match.group(2)!;
    final b = double.tryParse(match.group(3)!);
    if (a == null || b == null) return 'Error';

    double res;
    switch (op) {
      case '+':
        res = a + b;
        break;
      case '-':
        res = a - b;
        break;
      case '*':
        res = a * b;
        break;
      case '/':
        if (b == 0) return 'Error';
        res = a / b;
        break;
      default:
        return 'Error';
    }

    if (res == res.roundToDouble()) {
      return res.toInt().toString();
    }
    return res.toStringAsFixed(2);
  }

  Widget _buildCalcButton(String label, {Color? bg, Color? fg, int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SizedBox(
          height: 68,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: bg ?? const Color(0xFF1E222B),
              foregroundColor: fg ?? Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
            ),
            onPressed: () => _onKeyPress(label),
            child: Text(
              label,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Calculator', style: TextStyle(fontSize: 18)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _expression,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 20, color: Colors.white54),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _display,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(children: [
                    _buildCalcButton('C', bg: const Color(0xFF2C3240), fg: const Color(0xFFFF8A80)),
                    _buildCalcButton('⌫', bg: const Color(0xFF2C3240)),
                    _buildCalcButton('÷', bg: const Color(0xFF3A2538), fg: const Color(0xFFFF7EB6)),
                    _buildCalcButton('×', bg: const Color(0xFF3A2538), fg: const Color(0xFFFF7EB6)),
                  ]),
                  Row(children: [
                    _buildCalcButton('7'),
                    _buildCalcButton('8'),
                    _buildCalcButton('9'),
                    _buildCalcButton('-', bg: const Color(0xFF3A2538), fg: const Color(0xFFFF7EB6)),
                  ]),
                  Row(children: [
                    _buildCalcButton('4'),
                    _buildCalcButton('5'),
                    _buildCalcButton('6'),
                    _buildCalcButton('+', bg: const Color(0xFF3A2538), fg: const Color(0xFFFF7EB6)),
                  ]),
                  Row(children: [
                    _buildCalcButton('1'),
                    _buildCalcButton('2'),
                    _buildCalcButton('3'),
                    _buildCalcButton('=', bg: const Color(0xFFFF4D7D), fg: Colors.white),
                  ]),
                  Row(children: [
                    _buildCalcButton('0', flex: 2),
                    _buildCalcButton('.'),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SecretSpaceScreen extends StatefulWidget {
  const SecretSpaceScreen({super.key});

  @override
  State<SecretSpaceScreen> createState() => _SecretSpaceScreenState();
}

class _SecretSpaceScreenState extends State<SecretSpaceScreen> {
  final AudioPlayer _player = AudioPlayer();
  final TextEditingController _partnerCodeCtrl = TextEditingController();
  final TextEditingController _msgCtrl = TextEditingController();

  String _myCode = '';
  String? _connectedPartnerCode;
  bool _isMusicPlaying = false;
  String _selectedSong = 'Soft Piano & Rain (Romantic Loop)';

  // Sample royalty-free ambient stream/track URL placeholder; replace with your own hosted mp3 if desired
  final String _sampleTrackUrl =
      'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';

  final List> _messages = [
    {'sender': 'them', 'text': 'Tum aagaye? Main yahin wait kar raha tha ❤️'},
    {'sender': 'me', 'text': 'Haan, calculator wale raaste se aa gaya 😊'},
  ];

  @override
  void initState() {
    super.initState();
    _initPairingState();
  }

  Future<void> _initPairingState() async {
    final prefs = await SharedPreferences.getInstance();
    var code = prefs.getString('my_vault_code');
    if (code == null) {
      code = _generateCode();
      await prefs.setString('my_vault_code', code);
    }
    final partner = prefs.getString('partner_vault_code');
    setState(() {
      _myCode = code!;
      _connectedPartnerCode = partner;
    });
  }

  String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random();
    final part1 = List.generate(4, (_) => chars[rnd.nextInt(chars.length)]).join();
    final part2 = List.generate(4, (_) => chars[rnd.nextInt(chars.length)]).join();
    return '$part1-$part2';
  }

  Future<void> _connectPartner() async {
    final input = _partnerCodeCtrl.text.trim().toUpperCase();
    if (input.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('partner_vault_code', input);
    setState(() {
      _connectedPartnerCode = input;
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Paired with $input (Private Room Ready)')),
    );
  }

  Future<void> _toggleMusic() async {
    if (_isMusicPlaying) {
      await _player.pause();
      setState(() => _isMusicPlaying = false);
    } else {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(UrlSource(_sampleTrackUrl));
      setState(() => _isMusicPlaying = true);
    }
  }

  Future<void> _openCallSheet({required bool isVideo}) async {
    final wasPlaying = _isMusicPlaying;
    if (_isMusicPlaying) {
      await _player.pause();
      setState(() => _isMusicPlaying = false);
    }

    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1019),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _CallPrototypeSheet(
        isVideo: isVideo,
        partnerLabel: _connectedPartnerCode ?? 'Partner',
      ),
    );

    if (wasPlaying && mounted) {
      await _player.resume();
      setState(() => _isMusicPlaying = true);
    }
  }

  void _sendMessage() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add({'sender': 'me', 'text': text});
      _msgCtrl.clear();
    });
  }

  @override
  void dispose() {
    _player.dispose();
    _partnerCodeCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final link = 'vault://pair/$_myCode';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF24111E),
        title: const Row(
          children: [
            Icon(Icons.favorite, color: Color(0xFFFF5E8A), size: 20),
            SizedBox(width: 8),
            Text('Our Private Space', style: TextStyle(fontSize: 18)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Quick Hide to Calculator',
            icon: const Icon(Icons.lock),
            onPressed: () async {
              await _player.stop();
              if (context.mounted) {
                Navigator.popUntil(context, (route) => route.isFirst);
              }
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF24111E), Color(0xFF120C14), Color(0xFF0E0E12)],
          ),
        ),
        child: Column(
          children: [
            // Pairing & Music Banner
            Padding(
              padding: const EdgeInsets.all(12),
              child: Card(
                color: const Color(0xFF2A1826),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'No Email • No Phone • Direct Link Pairing',
                        style: TextStyle(fontSize: 12, color: Color(0xFFFF9EBB)),
                      ),
                      const SizedBox(height: 6),
                      SelectableText(
                        'Your Link: $link',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 10),
                      if (_connectedPartnerCode == null)
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _partnerCodeCtrl,
                                textCapitalization: TextCapitalization.characters,
                                decoration: InputDecoration(
                                  hintText: 'Enter partner code (e.g. ABCD-1234)',
                                  isDense: true,
                                  filled: true,
                                  fillColor: const Color(0xFF170D15),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF5E8A),
                                foregroundColor: Colors.white,
                              ),
                              onPressed: _connectPartner,
                              child: const Text('Connect'),
                            ),
                          ],
                        )
                      else
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Connected Room: $_connectedPartnerCode',
                              style: const TextStyle(color: Colors.greenAccent, fontSize: 13),
                            ),
                            TextButton(
                              onPressed: () async {
                                final prefs = await SharedPreferences.getInstance();
                                await prefs.remove('partner_vault_code');
                                setState(() => _connectedPartnerCode = null);
                              },
                              child: const Text('Change'),
                            ),
                          ],
                        ),
                      const Divider(height: 18, color: Colors.white12),
                      Row(
                        children: [
                          Icon(
                            _isMusicPlaying ? Icons.music_note : Icons.music_off,
                            color: const Color(0xFFFF7EB6),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _selectedSong,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3E1D34),
                              foregroundColor: const Color(0xFFFF9EBB),
                            ),
                            onPressed: _toggleMusic,
                            icon: Icon(_isMusicPlaying ? Icons.pause : Icons.play_arrow),
                            label: Text(_isMusicPlaying ? 'Pause' : 'Play Vibe'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Audio & Video Call Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2D1B2E),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () => _openCallSheet(isVideo: false),
                      icon: const Icon(Icons.call, color: Color(0xFFFF7EB6)),
                      label: const Text('Audio Call'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF4D7D),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () => _openCallSheet(isVideo: true),
                      icon: const Icon(Icons.videocam),
                      label: const Text('Video Call'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Chat Messages List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final m = _messages[index];
                  final isMe = m['sender'] == 'me';
                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                      decoration: BoxDecoration(
                        color: isMe ? const Color(0xFFFF4D7D) : const Color(0xFF251926),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(m['text'] ?? '', style: const TextStyle(fontSize: 15)),
                    ),
                  );
                },
              ),
            ),

            // Chat Input
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _msgCtrl,
                        decoration: InputDecoration(
                          hintText: 'Likhiye kuch dil ki baat...',
                          filled: true,
                          fillColor: const Color(0xFF1D1520),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: const Color(0xFFFF4D7D),
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.white),
                        onPressed: _sendMessage,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CallPrototypeSheet extends StatefulWidget {
  final bool isVideo;
  final String partnerLabel;

  const _CallPrototypeSheet({required this.isVideo, required this.partnerLabel});

  @override
  State<_CallPrototypeSheet> createState() => _CallPrototypeSheetState();
}

class _CallPrototypeSheetState extends State<_CallPrototypeSheet> {
  bool _muted = false;
  bool _camOff = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.68,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                Text(
                  widget.isVideo ? 'Private Video Call' : 'Private Audio Call',
                  style: const TextStyle(fontSize: 14, color: Color(0xFFFF9EBB)),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.partnerLabel,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Prototype Call UI • Hook WebRTC here for live media',
                  style: TextStyle(fontSize: 12, color: Colors.white54),
                ),
              ],
            ),
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF281526),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFF5E8A).withOpacity(0.4)),
              ),
              child: Center(
                child: Icon(
                  widget.isVideo
                      ? (_camOff ? Icons.videocam_off : Icons.favorite)
                      : Icons.graphic_eq,
                  size: 72,
                  color: const Color(0xFFFF7EB6),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: const Color(0xFF2E2233)),
                  onPressed: () => setState(() => _muted = !_muted),
                  icon: Icon(_muted ? Icons.mic_off : Icons.mic),
                ),
                if (widget.isVideo)
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: const Color(0xFF2E2233)),
                    onPressed: () => setState(() => _camOff = !_camOff),
                    icon: Icon(_camOff ? Icons.videocam_off : Icons.videocam),
                  ),
                IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: Colors.redAccent),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.call_end),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
