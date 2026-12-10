import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Palette
// ---------------------------------------------------------------------------
const Color _xColor = Color(0xFF38D9FF); // neon cyan
const Color _oColor = Color(0xFFFF5CA8); // neon pink
const Color _gold = Color(0xFFFFD166); // winner gold
const Color _violet = Color(0xFF8B5CF6);
const Color _muted = Color(0xFFB9C6E6);
const Color _bg = Color(0xFF05070F);

void main() {
  runApp(const TicTacToeApp());
}

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic Tac Toe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _violet,
          brightness: Brightness.dark,
        ),
      ),
      home: const GameScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// Game
// ---------------------------------------------------------------------------
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  List<String> board = List.filled(9, '');
  String currentPlayer = 'X';
  String? winner;
  bool isDraw = false;
  List<int>? winningLine;

  int xScore = 0;
  int oScore = 0;
  int drawScore = 0;

  static const List<List<int>> winLines = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8], // rows
    [0, 3, 6], [1, 4, 7], [2, 5, 8], // columns
    [0, 4, 8], [2, 4, 6], // diagonals
  ];

  bool get gameOver => winner != null || isDraw;

  Color get statusColor {
    if (winner != null) return _gold;
    if (isDraw) return _muted;
    return currentPlayer == 'X' ? _xColor : _oColor;
  }

  String get statusText {
    if (winner != null) return 'PLAYER $winner WINS!';
    if (isDraw) return "IT'S A DRAW";
    return 'PLAYER $currentPlayer TURN';
  }

  void onCellTap(int index) {
    if (gameOver || board[index] != '') return;

    setState(() {
      board[index] = currentPlayer;
      final line = _findWinLine();
      if (line != null) {
        winningLine = line;
        winner = currentPlayer;
        if (winner == 'X') {
          xScore++;
        } else {
          oScore++;
        }
      } else if (!board.contains('')) {
        isDraw = true;
        drawScore++;
      } else {
        currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
      }
    });
  }

  List<int>? _findWinLine() {
    for (final line in winLines) {
      final a = board[line[0]];
      if (a != '' && a == board[line[1]] && a == board[line[2]]) {
        return line;
      }
    }
    return null;
  }

  void resetGame() {
    setState(() {
      board = List.filled(9, '');
      currentPlayer = 'X';
      winner = null;
      isDraw = false;
      winningLine = null;
    });
  }

  void resetScores() {
    setState(() {
      xScore = 0;
      oScore = 0;
      drawScore = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, screen) {
              final compact = screen.maxHeight < 780;
              final contentWidth =
                  math.min(screen.maxWidth - 40, 460.0).toDouble();
              final boardSize = math.max(
                230.0,
                math.min(
                    contentWidth, math.min(430.0, screen.maxHeight * 0.46)),
              );

              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: compact ? 14 : 26,
                  ),
                  child: SizedBox(
                    width: contentWidth,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        NeonTitle(compact: compact),
                        SizedBox(height: compact ? 14 : 22),
                        StatusBar(text: statusText, color: statusColor),
                        SizedBox(height: compact ? 12 : 18),
                        Row(
                          children: [
                            Expanded(
                              child: ScoreChip(
                                label: 'X',
                                value: xScore,
                                color: _xColor,
                                active: gameOver
                                    ? winner == 'X'
                                    : currentPlayer == 'X',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ScoreChip(
                                label: 'DRAWS',
                                value: drawScore,
                                color: _muted,
                                active: false,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ScoreChip(
                                label: 'O',
                                value: oScore,
                                color: _oColor,
                                active: gameOver
                                    ? winner == 'O'
                                    : currentPlayer == 'O',
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: compact ? 16 : 22),
                        ShakeWhen(
                          active: isDraw,
                          child: SizedBox.square(
                            dimension: boardSize,
                            child: GameBoard(
                              board: board,
                              winningLine: winningLine,
                              currentPlayer: currentPlayer,
                              enabled: !gameOver,
                              onTap: onCellTap,
                            ),
                          ),
                        ),
                        SizedBox(height: compact ? 18 : 26),
                        NeonButton(
                          label: 'NEW ROUND',
                          icon: Icons.refresh_rounded,
                          onTap: resetGame,
                          onLongPress: resetScores,
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: resetScores,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white.withValues(alpha: .5),
                          ),
                          child: const Text(
                            'RESET SCORES',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Background
// ---------------------------------------------------------------------------
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 26),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF05070F),
                    Color(0xFF0A1026),
                    Color(0xFF0C0819)
                  ],
                ),
              ),
            ),
            CustomPaint(painter: _AuroraPainter(_controller.value)),
            const IgnorePointer(
              child: CustomPaint(painter: _DotGridPainter()),
            ),
            child!,
          ],
        );
      },
      child: widget.child,
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(this.t);

  final double t;

  void _blob(
      Canvas canvas, Offset center, double radius, Color color, double alpha) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color.withValues(alpha: alpha), color.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final a = t * 2 * math.pi;

    _blob(
      canvas,
      Offset(w * (0.2 + 0.06 * math.sin(a)), h * (0.16 + 0.05 * math.cos(a))),
      w * 0.62,
      _violet,
      0.32,
    );
    _blob(
      canvas,
      Offset(w * (0.84 + 0.05 * math.cos(a * 0.8)),
          h * (0.78 + 0.06 * math.sin(a * 0.7))),
      w * 0.7,
      _oColor,
      0.16,
    );
    _blob(
      canvas,
      Offset(w * (0.5 + 0.08 * math.sin(a * 0.6 + 1)),
          h * (0.5 + 0.06 * math.cos(a * 0.5))),
      w * 0.5,
      _xColor,
      0.1,
    );
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter oldDelegate) =>
      oldDelegate.t != t;
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 26.0;
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.045);
    for (double y = spacing / 2; y < size.height; y += spacing) {
      for (double x = spacing / 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Title
// ---------------------------------------------------------------------------
class NeonTitle extends StatefulWidget {
  const NeonTitle({super.key, required this.compact});

  final bool compact;

  @override
  State<NeonTitle> createState() => _NeonTitleState();
}

class _NeonTitleState extends State<NeonTitle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.compact ? 32.0 : 40.0;
    final style = TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w900,
      letterSpacing: widget.compact ? 4 : 6,
      height: 1.1,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _pulse,
          builder: (context, _) {
            final glow = 16 + 14 * Curves.easeInOut.transform(_pulse.value);
            return Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  'TIC TAC TOE',
                  style: style.copyWith(
                    color: Colors.transparent,
                    shadows: [
                      Shadow(
                        color: _xColor.withValues(alpha: .55),
                        blurRadius: glow,
                      ),
                      Shadow(
                        color: _oColor.withValues(alpha: .4),
                        blurRadius: glow * 1.7,
                      ),
                    ],
                  ),
                ),
                ShaderMask(
                  shaderCallback: (rect) => const LinearGradient(
                    colors: [
                      Color(0xFF8AF3FF),
                      Color(0xFFB39DFF),
                      Color(0xFFFF9CCB)
                    ],
                  ).createShader(rect),
                  blendMode: BlendMode.srcIn,
                  child: Text(
                    'TIC TAC TOE',
                    style: style.copyWith(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _line(),
            const SizedBox(width: 10),
            Text(
              'NEON  EDITION',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 3.4,
                color: Colors.white.withValues(alpha: .5),
              ),
            ),
            const SizedBox(width: 10),
            _line(),
          ],
        ),
      ],
    );
  }

  Widget _line() {
    return Container(
      width: 26,
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: .3)
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status bar + typewriter
// ---------------------------------------------------------------------------
class StatusBar extends StatelessWidget {
  const StatusBar({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .045),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: .4), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: .16),
              blurRadius: 26,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PulseDot(color: color),
            const SizedBox(width: 10),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.8,
                height: 1.3,
              ),
              child: TypewriterText(text: text, caretColor: color),
            ),
          ],
        ),
      ),
    );
  }
}

class PulseDot extends StatefulWidget {
  const PulseDot({super.key, required this.color});

  final Color color;

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_controller.value);
        return Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: .35 + .35 * t),
                blurRadius: 6 + 8 * t,
                spreadRadius: 1 + 2 * t,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Types the status text out character by character, with a blinking caret.
class TypewriterText extends StatefulWidget {
  const TypewriterText({
    super.key,
    required this.text,
    required this.caretColor,
  });

  final String text;
  final Color caretColor;

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText>
    with TickerProviderStateMixin {
  late final AnimationController _typing;
  late final AnimationController _caret;

  Duration _durationFor(String text) =>
      Duration(milliseconds: math.max(1, text.length).clamp(1, 34) * 34);

  @override
  void initState() {
    super.initState();
    _typing =
        AnimationController(vsync: this, duration: _durationFor(widget.text))
          ..forward();
    _caret = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant TypewriterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _typing
        ..duration = _durationFor(widget.text)
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _typing.dispose();
    _caret.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;

    return AnimatedBuilder(
      animation: Listenable.merge([_typing, _caret]),
      builder: (context, _) {
        final count = (widget.text.length * _typing.value)
            .round()
            .clamp(0, widget.text.length);
        final visible = widget.text.substring(0, count);

        return Stack(
          alignment: Alignment.centerLeft,
          children: [
            // Invisible copy reserves the final width so the pill never jitters.
            Opacity(
              opacity: 0,
              child: Text('${widget.text}   ', style: style),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(visible, style: style, maxLines: 1),
                Opacity(
                  opacity: .2 + .8 * _caret.value,
                  child: Text(
                    '\u258D',
                    style: style.copyWith(color: widget.caretColor),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Scores
// ---------------------------------------------------------------------------
class ScoreChip extends StatelessWidget {
  const ScoreChip({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.active,
  });

  final String label;
  final int value;
  final Color color;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: active
            ? color.withValues(alpha: .14)
            : Colors.white.withValues(alpha: .035),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: active
              ? color.withValues(alpha: .8)
              : Colors.white.withValues(alpha: .08),
          width: active ? 1.6 : 1.1,
        ),
        boxShadow: active
            ? [
                BoxShadow(
                  color: color.withValues(alpha: .3),
                  blurRadius: 22,
                  spreadRadius: 0,
                ),
              ]
            : const [],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 2.2,
              color: color.withValues(alpha: active ? 1 : .65),
            ),
          ),
          const SizedBox(height: 3),
          TweenAnimationBuilder<double>(
            key: ValueKey<int>(value),
            tween: Tween(begin: .55, end: 1),
            duration: const Duration(milliseconds: 500),
            curve: Curves.elasticOut,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Text(
              '$value',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: active ? color : Colors.white.withValues(alpha: .85),
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Board
// ---------------------------------------------------------------------------
class GameBoard extends StatelessWidget {
  const GameBoard({
    super.key,
    required this.board,
    required this.winningLine,
    required this.currentPlayer,
    required this.enabled,
    required this.onTap,
  });

  final List<String> board;
  final List<int>? winningLine;
  final String currentPlayer;
  final bool enabled;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth, constraints.maxHeight);
        final gap = size * 0.035;
        final cell = (size - gap * 2) / 3;

        final line = winningLine;
        final winnerMark = line == null ? null : board[line.first];
        final accent = winnerMark == 'X'
            ? _xColor
            : winnerMark == 'O'
                ? _oColor
                : _gold;

        return SizedBox.square(
          dimension: size,
          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var row = 0; row < 3; row++) ...[
                    if (row > 0) SizedBox(height: gap),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var col = 0; col < 3; col++) ...[
                          if (col > 0) SizedBox(width: gap),
                          SizedBox.square(
                            dimension: cell,
                            child: BoardCell(
                              key: ValueKey<String>('cell-${row * 3 + col}'),
                              mark: board[row * 3 + col],
                              previewMark: currentPlayer,
                              accent: currentPlayer == 'X' ? _xColor : _oColor,
                              highlight:
                                  line != null && line.contains(row * 3 + col),
                              highlightColor: accent,
                              enabled: enabled,
                              onTap: () => onTap(row * 3 + col),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
              if (line != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey<String>('win-${line.join('-')}'),
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 950),
                      builder: (context, progress, _) {
                        return CustomPaint(
                          painter: _WinOverlayPainter(
                            line: line,
                            cell: cell,
                            gap: gap,
                            progress: progress,
                            color: accent,
                            burst: _makeBurst(line, accent),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class BoardCell extends StatefulWidget {
  const BoardCell({
    super.key,
    required this.mark,
    required this.previewMark,
    required this.accent,
    required this.highlight,
    required this.highlightColor,
    required this.enabled,
    required this.onTap,
  });

  final String mark;
  final String previewMark;
  final Color accent;
  final bool highlight;
  final Color highlightColor;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<BoardCell> createState() => _BoardCellState();
}

class _BoardCellState extends State<BoardCell> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.highlight
        ? widget.highlightColor.withValues(alpha: .9)
        : _hover && widget.enabled
            ? widget.accent.withValues(alpha: .6)
            : Colors.white.withValues(alpha: .13);

    final tileColor = widget.highlight
        ? widget.highlightColor.withValues(alpha: .2)
        : _hover && widget.enabled
            ? widget.accent.withValues(alpha: .09)
            : Colors.white.withValues(alpha: .055);

    return MouseRegion(
      cursor:
          widget.enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) {
        setState(() {
          _hover = false;
          _pressed = false;
        });
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled ? widget.onTap : null,
        onTapDown:
            widget.enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp:
            widget.enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel:
            widget.enabled ? () => setState(() => _pressed = false) : null,
        child: AnimatedScale(
          scale: _pressed ? .94 : 1,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: tileColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: borderColor,
                width: widget.highlight ? 2 : 1.3,
              ),
              boxShadow: widget.highlight || (_hover && widget.enabled)
                  ? [
                      BoxShadow(
                        color: (widget.highlight
                                ? widget.highlightColor
                                : widget.accent)
                            .withValues(alpha: .32),
                        blurRadius: 22,
                        spreadRadius: 1,
                      ),
                    ]
                  : const [],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (widget.mark.isEmpty && _hover && widget.enabled)
                  CustomPaint(
                    painter: _MarkPainter(
                      mark: widget.previewMark,
                      progress: .5,
                      color: widget.accent.withValues(alpha: .16),
                    ),
                  ),
                if (widget.mark.isNotEmpty)
                  TweenAnimationBuilder<double>(
                    key: const ValueKey<String>('mark'),
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutCubic,
                    builder: (context, progress, _) {
                      return CustomPaint(
                        painter: _MarkPainter(
                          mark: widget.mark,
                          progress: progress,
                          color: widget.highlight
                              ? widget.highlightColor
                              : widget.mark == 'X'
                                  ? _xColor
                                  : _oColor,
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Painters
// ---------------------------------------------------------------------------
class _MarkPainter extends CustomPainter {
  _MarkPainter({
    required this.mark,
    required this.progress,
    required this.color,
  });

  final String mark;
  final double progress;
  final Color color;

  Path _partialPath(Path source, double t) {
    final metrics = source.computeMetrics().toList();
    final total = metrics.fold<double>(0, (sum, m) => sum + m.length);
    var remaining = total * t.clamp(0.0, 1.0);
    final out = Path();
    for (final metric in metrics) {
      if (remaining <= 0) break;
      final length = math.min(remaining, metric.length);
      out.addPath(metric.extractPath(0, length), Offset.zero);
      remaining -= length;
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || mark.isEmpty) return;

    final side = size.shortestSide;
    final stroke = side * 0.095;
    final rect = Rect.fromLTWH(
      size.width * 0.26,
      size.height * 0.26,
      size.width * 0.48,
      size.height * 0.48,
    );

    final glowPaint = Paint()
      ..color = color.withValues(alpha: .55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke * 1.7
      ..strokeCap = StrokeCap.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, stroke * 1.3);
    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (mark == 'O') {
      final oval = Rect.fromCircle(
        center: Offset(size.width / 2, size.height / 2),
        radius: side * 0.245,
      );
      const start = -math.pi / 2;
      final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
      canvas.drawArc(oval, start, sweep, false, glowPaint);
      canvas.drawArc(oval, start, sweep, false, linePaint);
    } else {
      final path = Path()
        ..moveTo(rect.left, rect.top)
        ..lineTo(rect.right, rect.bottom)
        ..moveTo(rect.right, rect.top)
        ..lineTo(rect.left, rect.bottom);
      final partial = _partialPath(path, progress);
      canvas.drawPath(partial, glowPaint);
      canvas.drawPath(partial, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MarkPainter oldDelegate) =>
      oldDelegate.mark != mark ||
      oldDelegate.progress != progress ||
      oldDelegate.color != color;
}

class _BurstParticle {
  const _BurstParticle({
    required this.angle,
    required this.distance,
    required this.radius,
    required this.color,
  });

  final double angle;
  final double distance;
  final double radius;
  final Color color;
}

List<_BurstParticle> _makeBurst(List<int> line, Color accent) {
  final random = math.Random(line.first * 31 + line.last * 7 + 13);
  return List.generate(26, (index) {
    final palette = [accent, _gold, Colors.white, accent];
    return _BurstParticle(
      angle: random.nextDouble() * math.pi * 2,
      distance: .16 + random.nextDouble() * .34,
      radius: 1.4 + random.nextDouble() * 2.6,
      color: palette[index % palette.length],
    );
  });
}

class _WinOverlayPainter extends CustomPainter {
  _WinOverlayPainter({
    required this.line,
    required this.cell,
    required this.gap,
    required this.progress,
    required this.color,
    required this.burst,
  });

  final List<int> line;
  final double cell;
  final double gap;
  final double progress;
  final Color color;
  final List<_BurstParticle> burst;

  Offset _center(int index) {
    final row = index ~/ 3;
    final col = index % 3;
    return Offset(
      col * (cell + gap) + cell / 2,
      row * (cell + gap) + cell / 2,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.clamp(0.0, 1.0);
    final p1 = _center(line.first);
    final p2 = _center(line.last);
    final delta = p2 - p1;
    final distance = delta.distance;
    final dir = distance == 0 ? const Offset(1, 0) : delta / distance;

    final start = p1 - dir * cell * .2;
    final end = p2 + dir * cell * .2;
    final tip = Offset.lerp(start, end, t)!;
    final stroke = cell * .075;

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(tip.dx, tip.dy);

    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: .5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * 1.9
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, stroke * 1.4),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: .85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * .35
        ..strokeCap = StrokeCap.round,
    );

    // Spark at the drawing tip.
    if (t < .99) {
      canvas.drawCircle(
        tip,
        stroke * .75,
        Paint()
          ..color = Colors.white
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, stroke * .7),
      );
    }

    // Confetti-ish burst from the middle of the winning line.
    final origin = Offset.lerp(p1, p2, .5)!;
    final eased = Curves.easeOutCubic.transform(t);
    final alpha = (1 - t).clamp(0.0, 1.0);
    for (final particle in burst) {
      final pos = origin +
          Offset(math.cos(particle.angle), math.sin(particle.angle)) *
              (particle.distance * size.width * eased);
      canvas.drawCircle(
        pos,
        particle.radius * (.5 + .5 * (1 - t)),
        Paint()..color = particle.color.withValues(alpha: alpha * .9),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WinOverlayPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

// ---------------------------------------------------------------------------
// Small animated helpers
// ---------------------------------------------------------------------------
class ShakeWhen extends StatefulWidget {
  const ShakeWhen({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<ShakeWhen> createState() => _ShakeWhenState();
}

class _ShakeWhenState extends State<ShakeWhen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _controller.forward();
  }

  @override
  void didUpdateWidget(covariant ShakeWhen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _controller.forward(from: 0);
    } else if (!widget.active) {
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final dx = math.sin(t * math.pi * 5) * (1 - t) * 9;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: widget.child,
    );
  }
}

class NeonButton extends StatefulWidget {
  const NeonButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.onLongPress,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  State<NeonButton> createState() => _NeonButtonState();
}

class _NeonButtonState extends State<NeonButton> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() {
        _hover = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? .97 : (_hover ? 1.02 : 1),
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF5B8CFF),
                  Color(0xFF9B5CFF),
                  Color(0xFFFF5CA8)
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: _violet.withValues(alpha: _hover ? .5 : .32),
                  blurRadius: _hover ? 30 : 20,
                  spreadRadius: _hover ? 3 : 1,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                splashColor: Colors.white.withValues(alpha: .12),
                highlightColor: Colors.white.withValues(alpha: .06),
                onTap: widget.onTap,
                onLongPress: widget.onLongPress,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(widget.icon, size: 20, color: Colors.white),
                      const SizedBox(width: 10),
                      Text(
                        widget.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
