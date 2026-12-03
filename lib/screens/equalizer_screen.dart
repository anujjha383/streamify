import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/audio_player_service.dart';
import '../services/equalizer_service.dart';
import '../theme/app_theme.dart';

class EqualizerScreen extends StatefulWidget {
  const EqualizerScreen({super.key});

  @override
  State<EqualizerScreen> createState() => _EqualizerScreenState();
}

class _EqualizerScreenState extends State<EqualizerScreen> {
  bool _available = false;
  bool _enabled = false;
  bool _checking = true;
  List<String> _frequencies = [];
  final Map<int, double> _bandLevels = {};
  double _bassBoost = 0;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final player = context.read<AudioPlayerService>();
    final sessionId = player.androidAudioSessionId;
    if (sessionId == null) {
      setState(() => _checking = false);
      return;
    }
    final ok = await EqualizerService.init(sessionId);
    if (ok) {
      final freqs = await EqualizerService.getBandFrequencies();
      setState(() {
        _available = true;
        _frequencies = freqs;
        for (var i = 0; i < freqs.length; i++) {
          _bandLevels[i] = 0;
        }
      });
    }
    setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Equalizer', style: TextStyle(color: AppColors.textPrimary)),
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),
      body: _checking
          ? const Center(child: CircularProgressIndicator())
          : !_available
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Equalizer isn\'t available right now — play a song first, then open this screen.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    SwitchListTile(
                      title: Text('Enable equalizer',
                          style: TextStyle(color: AppColors.textPrimary)),
                      value: _enabled,
                      activeColor: AppColors.accent,
                      onChanged: (v) {
                        setState(() => _enabled = v);
                        EqualizerService.setEnabled(v);
                      },
                    ),
                    const SizedBox(height: 16),
                    Text('Bass Boost',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold)),
                    Slider(
                      value: _bassBoost,
                      min: 0,
                      max: 1000,
                      onChanged: (v) {
                        setState(() => _bassBoost = v);
                        EqualizerService.setBassBoost(v.round());
                      },
                    ),
                    const SizedBox(height: 24),
                    Text('Equalizer bands',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (var i = 0; i < _frequencies.length; i++)
                          Column(
                            children: [
                              SizedBox(
                                height: 160,
                                child: RotatedBox(
                                  quarterTurns: 3,
                                  child: Slider(
                                    value: _bandLevels[i] ?? 0,
                                    min: -1000,
                                    max: 1000,
                                    onChanged: (v) {
                                      setState(() => _bandLevels[i] = v);
                                      EqualizerService.setBandLevel(i, v.round());
                                    },
                                  ),
                                ),
                              ),
                              Text(_frequencies[i],
                                  style: const TextStyle(
                                      color: AppColors.textSecondary, fontSize: 11)),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
    );
  }
}
