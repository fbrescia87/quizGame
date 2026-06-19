import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../domain/quiz_models.dart';
import '../view_model/quiz_game_view_model.dart';

class QuizHomeScreen extends StatefulWidget {
  const QuizHomeScreen({required this.viewModel, super.key});

  final QuizGameViewModel viewModel;

  @override
  State<QuizHomeScreen> createState() => _QuizHomeScreenState();
}

class _QuizHomeScreenState extends State<QuizHomeScreen> {
  final _hostController = TextEditingController(text: '192.168.1.10');
  final _portController = TextEditingController(text: '8080');
  final _roomController = TextEditingController(text: 'ROOM_404');
  final _nameController = TextEditingController();
  PlayerRole _role = PlayerRole.player;

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _roomController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final viewModel = widget.viewModel;
        if (!viewModel.isConnected) {
          return _ConnectionScaffold(
            viewModel: viewModel,
            hostController: _hostController,
            portController: _portController,
            roomController: _roomController,
            nameController: _nameController,
            role: _role,
            onRoleChanged: (role) => setState(() => _role = role),
            onConnect: _connect,
          );
        }

        return _GameScaffold(viewModel: viewModel);
      },
    );
  }

  Future<void> _connect() async {
    final port = int.tryParse(_portController.text.trim()) ?? 8080;
    await widget.viewModel.connect(
      ConnectionSettings(
        serverHost: _hostController.text,
        port: port,
        quizId: _roomController.text,
        username: _nameController.text,
        role: _role,
      ),
    );
  }
}

class _ConnectionScaffold extends StatelessWidget {
  const _ConnectionScaffold({
    required this.viewModel,
    required this.hostController,
    required this.portController,
    required this.roomController,
    required this.nameController,
    required this.role,
    required this.onRoleChanged,
    required this.onConnect,
  });

  final QuizGameViewModel viewModel;
  final TextEditingController hostController;
  final TextEditingController portController;
  final TextEditingController roomController;
  final TextEditingController nameController;
  final PlayerRole role;
  final ValueChanged<PlayerRole> onRoleChanged;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    final isConnecting =
        viewModel.connectionStatus == ConnectionStatus.connecting;

    return Scaffold(
      backgroundColor: QuizCampColors.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 560;
            return ListView(
              padding: EdgeInsets.fromLTRB(
                compact ? 16 : 24,
                compact ? 16 : 24,
                compact ? 16 : 24,
                28,
              ),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _BrandHeader(),
                        const SizedBox(height: 16),
                        _SectionPanel(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const _IconTile(
                                    icon: Icons.router_outlined,
                                    color: QuizCampColors.teal,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Stanza LAN',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.headlineMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          viewModel.statusMessage,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.copyWith(
                                                color: QuizCampColors.mutedInk,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (viewModel.errorMessage != null) ...[
                                const SizedBox(height: 16),
                                _StatusBanner(
                                  icon: Icons.error_outline,
                                  text: viewModel.errorMessage!,
                                  color: QuizCampColors.red,
                                ),
                              ],
                              const SizedBox(height: 20),
                              TextField(
                                controller: hostController,
                                decoration: const InputDecoration(
                                  labelText: 'IP server',
                                  prefixIcon: Icon(Icons.dns_outlined),
                                ),
                                keyboardType: TextInputType.url,
                                textInputAction: TextInputAction.next,
                              ),
                              const SizedBox(height: 12),
                              _ResponsiveFields(
                                compact: compact,
                                first: TextField(
                                  controller: portController,
                                  decoration: const InputDecoration(
                                    labelText: 'Porta',
                                    prefixIcon: Icon(Icons.settings_ethernet),
                                  ),
                                  keyboardType: TextInputType.number,
                                  textInputAction: TextInputAction.next,
                                ),
                                second: TextField(
                                  controller: roomController,
                                  decoration: const InputDecoration(
                                    labelText: 'Stanza',
                                    prefixIcon: Icon(Icons.tag),
                                  ),
                                  textInputAction: TextInputAction.next,
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: nameController,
                                decoration: const InputDecoration(
                                  labelText: 'Nome',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.done,
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: SegmentedButton<PlayerRole>(
                                  segments: const [
                                    ButtonSegment(
                                      value: PlayerRole.player,
                                      icon: Icon(Icons.smartphone),
                                      label: Text('Giocatore'),
                                    ),
                                    ButtonSegment(
                                      value: PlayerRole.host,
                                      icon: Icon(Icons.cast_connected),
                                      label: Text('Host'),
                                    ),
                                  ],
                                  selected: {role},
                                  onSelectionChanged: (selection) {
                                    onRoleChanged(selection.first);
                                  },
                                ),
                              ),
                              const SizedBox(height: 18),
                              Semantics(
                                button: true,
                                label: isConnecting
                                    ? 'Connessione in corso'
                                    : 'Connetti alla stanza',
                                child: FilledButton.icon(
                                  onPressed: isConnecting ? null : onConnect,
                                  icon: isConnecting
                                      ? const SizedBox.square(
                                          dimension: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(Icons.wifi_tethering),
                                  label: Text(
                                    isConnecting ? 'Connessione' : 'Connetti',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GameScaffold extends StatelessWidget {
  const _GameScaffold({required this.viewModel});

  final QuizGameViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Camp'),
        actions: [
          IconButton(
            tooltip: 'Disconnetti',
            onPressed: viewModel.disconnect,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
              children: [
                _GameHeader(viewModel: viewModel),
                const SizedBox(height: 12),
                _RoomStatus(viewModel: viewModel),
                if (viewModel.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  _StatusBanner(
                    icon: Icons.warning_amber_rounded,
                    text: viewModel.errorMessage!,
                    color: QuizCampColors.red,
                  ),
                ],
                const SizedBox(height: 12),
                _MainGamePanel(viewModel: viewModel),
                const SizedBox(height: 12),
                _ScoreboardPanel(players: viewModel.players),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: QuizCampColors.tealDark,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const _IconTile(
            icon: Icons.bolt,
            color: QuizCampColors.canvasWarm,
            backgroundColor: Color(0xFF006C75),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quiz Camp',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 32,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Sfida rapida in rete locale',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFFDDEEF1),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GameHeader extends StatelessWidget {
  const _GameHeader({required this.viewModel});

  final QuizGameViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final settings = viewModel.settings;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: QuizCampColors.tealDark,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          _IconTile(
            icon: viewModel.isHost ? Icons.cast_connected : Icons.smartphone,
            color: QuizCampColors.canvasWarm,
            backgroundColor: QuizCampColors.teal,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  settings?.quizId ?? 'Stanza',
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  '${settings?.role.label ?? 'Ruolo'} - ${viewModel.statusMessage}',
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFDDEEF1),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (viewModel.secondsRemaining != null) ...[
            const SizedBox(width: 10),
            _TimerBadge(seconds: viewModel.secondsRemaining!),
          ],
        ],
      ),
    );
  }
}

class _RoomStatus extends StatelessWidget {
  const _RoomStatus({required this.viewModel});

  final QuizGameViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final settings = viewModel.settings;

    return _SectionPanel(
      padding: const EdgeInsets.all(14),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _Pill(
            icon: Icons.meeting_room_outlined,
            text: settings?.quizId ?? 'Stanza',
            color: QuizCampColors.navy,
          ),
          _Pill(
            icon: viewModel.isHost ? Icons.cast_connected : Icons.smartphone,
            text: settings?.role.label ?? 'Ruolo',
            color: QuizCampColors.teal,
          ),
          _Pill(
            icon: Icons.circle,
            text: viewModel.connectionStatus.label,
            color: QuizCampColors.green,
          ),
          _Pill(
            icon: Icons.info_outline,
            text: viewModel.statusMessage,
            color: QuizCampColors.amber,
          ),
        ],
      ),
    );
  }
}

class _MainGamePanel extends StatelessWidget {
  const _MainGamePanel({required this.viewModel});

  final QuizGameViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return switch (viewModel.phase) {
      RoundPhase.lobby ||
      RoundPhase.waitingForQuestion => _LobbyPanel(viewModel: viewModel),
      RoundPhase.questionActive || RoundPhase.answerSubmitted =>
        viewModel.isHost
            ? _HostQuestionPanel(viewModel: viewModel)
            : _PlayerQuestionPanel(viewModel: viewModel),
      RoundPhase.evaluating => _EvaluationPanel(viewModel: viewModel),
      RoundPhase.roundEnded => _RoundEndedPanel(viewModel: viewModel),
      RoundPhase.connectionLost => _ConnectionLostPanel(viewModel: viewModel),
      RoundPhase.setup => _LobbyPanel(viewModel: viewModel),
    };
  }
}

class _LobbyPanel extends StatelessWidget {
  const _LobbyPanel({required this.viewModel});

  final QuizGameViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return _SectionPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconTile(
                icon: viewModel.isHost ? Icons.tune : Icons.groups_2_outlined,
                color: viewModel.isHost
                    ? QuizCampColors.violet
                    : QuizCampColors.teal,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      viewModel.isHost ? 'Console host' : 'Lobby',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      viewModel.isHost
                          ? '${viewModel.players.length} giocatori connessi'
                          : "In attesa dell'host",
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: QuizCampColors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (viewModel.isHost) ...[
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: viewModel.canStartQuestion
                  ? viewModel.startNextQuestion
                  : null,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Avvia domanda'),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlayerQuestionPanel extends StatelessWidget {
  const _PlayerQuestionPanel({required this.viewModel});

  final QuizGameViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final question = viewModel.currentQuestion;
    if (question == null) {
      return _SectionPanel(
        child: Text('In attesa', style: Theme.of(context).textTheme.titleLarge),
      );
    }

    return _SectionPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuestionHeader(question: question, viewModel: viewModel),
          const SizedBox(height: 16),
          _AnswerGrid(viewModel: viewModel, question: question),
          if (viewModel.queuePosition != null) ...[
            const SizedBox(height: 16),
            _StatusBanner(
              icon: Icons.confirmation_number_outlined,
              text: 'Posizione in coda: ${viewModel.queuePosition}',
              color: QuizCampColors.green,
            ),
          ],
        ],
      ),
    );
  }
}

class _HostQuestionPanel extends StatelessWidget {
  const _HostQuestionPanel({required this.viewModel});

  final QuizGameViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final question = viewModel.currentQuestion;
    if (question == null) {
      return _LobbyPanel(viewModel: viewModel);
    }

    return _SectionPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuestionHeader(question: question, viewModel: viewModel),
          const SizedBox(height: 12),
          ...question.options.map(
            (option) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _OptionRow(
                option: option,
                isCorrect: option.id == question.correctAnswerId,
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: viewModel.canTriggerEvaluation
                ? viewModel.triggerEvaluation
                : null,
            icon: const Icon(Icons.fact_check_outlined),
            label: const Text('Chiudi e valuta'),
          ),
        ],
      ),
    );
  }
}

class _EvaluationPanel extends StatelessWidget {
  const _EvaluationPanel({required this.viewModel});

  final QuizGameViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final cascade = viewModel.lastCascade;

    return _SectionPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _IconTile(
                icon: Icons.manage_search,
                color: QuizCampColors.amber,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Valutazione',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StatusBanner(
            icon: Icons.manage_search,
            text: cascade == null
                ? 'Controllo risposte'
                : '${cascade.username ?? cascade.evaluatedUserId}: ${cascade.isCorrect ? 'corretto' : 'errato'}',
            color: cascade?.isCorrect == true
                ? QuizCampColors.green
                : QuizCampColors.amber,
          ),
          if (cascade?.nextInQueue != null) ...[
            const SizedBox(height: 10),
            Text(
              'Prossimo: ${cascade!.nextInQueue}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ],
      ),
    );
  }
}

class _RoundEndedPanel extends StatelessWidget {
  const _RoundEndedPanel({required this.viewModel});

  final QuizGameViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final result = viewModel.roundResult;
    final winner = result == null || !result.hasWinner
        ? 'Nessun vincitore'
        : result.winnerUsername ?? result.winnerUserId;

    return _SectionPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconTile(
                icon: result?.hasWinner == true
                    ? Icons.emoji_events_outlined
                    : Icons.flag_outlined,
                color: result?.hasWinner == true
                    ? QuizCampColors.amber
                    : QuizCampColors.navy,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Round chiuso',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StatusBanner(
            icon: result?.hasWinner == true
                ? Icons.emoji_events_outlined
                : Icons.remove_circle_outline,
            text: winner,
            color: result?.hasWinner == true
                ? QuizCampColors.green
                : QuizCampColors.mutedInk,
          ),
          const SizedBox(height: 12),
          Text(
            'Risposta corretta: ${result?.correctAnswerId ?? viewModel.currentQuestion?.correctAnswerId ?? 'C'}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (viewModel.isHost) ...[
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: viewModel.canStartQuestion
                  ? viewModel.startNextQuestion
                  : null,
              icon: const Icon(Icons.skip_next),
              label: const Text('Prossima domanda'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ConnectionLostPanel extends StatelessWidget {
  const _ConnectionLostPanel({required this.viewModel});

  final QuizGameViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return _SectionPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Connessione persa',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: viewModel.disconnect,
            icon: const Icon(Icons.arrow_back),
            label: const Text('Torna alla connessione'),
          ),
        ],
      ),
    );
  }
}

class _QuestionHeader extends StatelessWidget {
  const _QuestionHeader({required this.question, required this.viewModel});

  final QuizQuestion question;
  final QuizGameViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final seconds = viewModel.secondsRemaining;
    final duration = question.durationSeconds <= 0
        ? 1
        : question.durationSeconds;
    final progress = seconds == null
        ? null
        : (seconds / duration).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _Pill(
              icon: Icons.quiz_outlined,
              text: question.id,
              color: QuizCampColors.navy,
            ),
            const Spacer(),
            if (seconds != null) _TimerBadge(seconds: seconds),
          ],
        ),
        const SizedBox(height: 14),
        Text(question.text, style: Theme.of(context).textTheme.titleLarge),
        if (progress != null) ...[
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: progress,
              backgroundColor: const Color(0xFFE5EAF1),
              color: seconds! <= 5 ? QuizCampColors.red : QuizCampColors.teal,
            ),
          ),
        ],
      ],
    );
  }
}

class _AnswerGrid extends StatelessWidget {
  const _AnswerGrid({required this.viewModel, required this.question});

  final QuizGameViewModel viewModel;
  final QuizQuestion question;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 360 ? 1 : 2;
        return GridView.count(
          crossAxisCount: columns,
          childAspectRatio: columns == 1 ? 3.2 : 1.18,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final option in question.options)
              _AnswerButton(
                option: option,
                isSelected: viewModel.selectedAnswerId == option.id,
                isEnabled: viewModel.canSubmitAnswer,
                onPressed: () => viewModel.submitAnswer(option.id),
              ),
          ],
        );
      },
    );
  }
}

class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    required this.option,
    required this.isSelected,
    required this.isEnabled,
    required this.onPressed,
  });

  final AnswerOption option;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = _answerColor(option.id);

    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Risposta ${option.id}: ${option.text}',
      child: FilledButton(
        onPressed: isEnabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          disabledBackgroundColor: isSelected
              ? color.withValues(alpha: 0.78)
              : const Color(0xFFE5EAF1),
          foregroundColor: Colors.white,
          disabledForegroundColor: isSelected
              ? Colors.white
              : QuizCampColors.mutedInk,
          elevation: isEnabled ? 2 : 0,
          padding: const EdgeInsets.all(14),
          side: BorderSide(
            color: isSelected ? Colors.white : color.withValues(alpha: 0.18),
            width: isSelected ? 3 : 1,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.32),
                    ),
                  ),
                  child: Text(
                    option.id,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 10),
                  const Icon(Icons.check_circle, size: 28),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Flexible(
              child: Text(
                option.text,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.option, required this.isCorrect});

  final AnswerOption option;
  final bool isCorrect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCorrect
            ? QuizCampColors.green.withValues(alpha: 0.10)
            : QuizCampColors.surfaceAlt,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isCorrect
              ? QuizCampColors.green.withValues(alpha: 0.45)
              : QuizCampColors.line,
        ),
      ),
      child: Row(
        children: [
          _Pill(
            icon: isCorrect ? Icons.check : Icons.radio_button_unchecked,
            text: option.id,
            color: isCorrect ? QuizCampColors.green : QuizCampColors.mutedInk,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              option.text,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreboardPanel extends StatelessWidget {
  const _ScoreboardPanel({required this.players});

  final List<Player> players;

  @override
  Widget build(BuildContext context) {
    return _SectionPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const _IconTile(
                icon: Icons.leaderboard_outlined,
                color: QuizCampColors.navy,
                size: 42,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Classifica',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              _Pill(
                icon: Icons.person_outline,
                text: '${players.length}',
                color: QuizCampColors.teal,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (players.isEmpty)
            Text(
              'Nessun giocatore',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: QuizCampColors.mutedInk),
            )
          else
            for (var index = 0; index < players.length; index++)
              _ScoreRow(position: index + 1, player: players[index]),
        ],
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.position, required this.player});

  final int position;
  final Player player;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: position == 1
            ? QuizCampColors.canvasWarm
            : QuizCampColors.surfaceAlt,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: position == 1
              ? QuizCampColors.amber.withValues(alpha: 0.35)
              : QuizCampColors.line,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: position == 1 ? QuizCampColors.amber : QuizCampColors.ink,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$position',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              player.username,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            player.isOnline ? Icons.wifi : Icons.wifi_off,
            color: player.isOnline
                ? QuizCampColors.green
                : QuizCampColors.mutedInk,
            size: 20,
          ),
          const SizedBox(width: 10),
          Container(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 36),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: QuizCampColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: QuizCampColors.line),
            ),
            child: Text(
              '${player.score}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimerBadge extends StatelessWidget {
  const _TimerBadge({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final urgent = seconds <= 5;
    return Container(
      width: 68,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: urgent ? QuizCampColors.red : QuizCampColors.ink,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$seconds',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: QuizCampColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 36),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResponsiveFields extends StatelessWidget {
  const _ResponsiveFields({
    required this.compact,
    required this.first,
    required this.second,
  });

  final bool compact;
  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Column(children: [first, const SizedBox(height: 12), second]);
    }

    return Row(
      children: [
        Expanded(child: first),
        const SizedBox(width: 12),
        Expanded(child: second),
      ],
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({
    required this.icon,
    required this.color,
    this.backgroundColor,
    this.size = 48,
  });

  final IconData icon;
  final Color color;
  final Color? backgroundColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Icon(icon, color: color, size: size * 0.52),
    );
  }
}

class _SectionPanel extends StatelessWidget {
  const _SectionPanel({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: QuizCampColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: QuizCampColors.line),
        boxShadow: [
          BoxShadow(
            color: QuizCampColors.ink.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

Color _answerColor(String id) {
  return switch (id) {
    'A' => QuizCampColors.blue,
    'B' => QuizCampColors.green,
    'C' => QuizCampColors.amber,
    'D' => QuizCampColors.red,
    _ => QuizCampColors.navy,
  };
}
