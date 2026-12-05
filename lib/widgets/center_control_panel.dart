import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/character_unit.dart';
import '../providers/battle_provider.dart';
import '../utils/ui_scale.dart';
import 'dialogs/character_select_dialog.dart';
import 'dialogs/dice_dialog.dart';
import 'dialogs/history_dialog.dart';

class CenterControlPanel extends StatelessWidget {
  const CenterControlPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BattleProvider>();
    final activePlayerIndex = provider.activePlayerIndex;
    final isP1Active = activePlayerIndex == 0;
    final activeColor = isP1Active ? const Color(0xFF4D8EFF) : const Color(0xFFFF5451);
    final activeName = isP1Active ? 'P1' : 'P2';
    final ui = UiScale.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: ui.dp(8), vertical: ui.dp(4)),
      decoration: BoxDecoration(
        color: const Color(0xFF0C0E13), // bg-surface-container-lowest
        borderRadius: BorderRadius.circular(ui.dp(8)),
        border: Border.all(color: const Color(0xFF353945), width: 1.0),
      ),
      child: Row(
        children: [
          // 1. 左側：ROUND 徽章 + 行動指示標籤
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ROUND 標籤 (hud-chamfer bg-secondary-container text-on-secondary-container)
              Container(
                padding: EdgeInsets.symmetric(horizontal: ui.dp(8), vertical: ui.dp(3.5)),
                decoration: BoxDecoration(
                  color: const Color(0xFFEE9800),
                  borderRadius: BorderRadius.circular(ui.dp(4)),
                ),
                child: Text(
                  'ROUND ${provider.roundNumber}',
                  style: TextStyle(
                    color: const Color(0xFF2A1700),
                    fontSize: ui.sp(10.5),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              SizedBox(width: ui.dp(6)),

              // 行動狀態標籤 (hud-chamfer bg-primary-container / bg-tertiary-container)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(horizontal: ui.dp(8), vertical: ui.dp(3.5)),
                decoration: BoxDecoration(
                  color: activeColor,
                  borderRadius: BorderRadius.circular(ui.dp(4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: ui.dp(5),
                      height: ui.dp(5),
                      decoration: BoxDecoration(
                        color: isP1Active ? const Color(0xFF001C46) : const Color(0xFF450004),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: ui.dp(4)),
                    Text(
                      '$activeName 行動中',
                      style: TextStyle(
                        color: isP1Active ? const Color(0xFF001C46) : const Color(0xFF450004),
                        fontSize: ui.sp(10.5),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Spacer(),

          // 2. 正中間：結束回合按鈕 (btn-3d-primary)
          InkWell(
            onTap: provider.isGameOver
                ? () => _openRestartGameDialog(context, provider)
                : () => provider.nextTurn(),
            borderRadius: BorderRadius.circular(ui.dp(6)),
            child: Container(
              height: ui.dp(30),
              padding: EdgeInsets.symmetric(horizontal: ui.dp(16)),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: provider.isGameOver
                      ? [const Color(0xFFFBBF24), const Color(0xFFD97706)]
                      : [const Color(0xFF609BFF), const Color(0xFF2563EB)],
                ),
                borderRadius: BorderRadius.circular(ui.dp(6)),
                border: Border.all(
                  color: provider.isGameOver ? const Color(0xFFFDE68A) : const Color(0xFF93C5FD),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: provider.isGameOver ? const Color(0xFF78350F) : const Color(0xFF1E3A8A),
                    offset: const Offset(0, 3),
                    blurRadius: 0,
                  ),
                  BoxShadow(
                    color: Colors.black.withAlpha(100),
                    offset: const Offset(0, 5),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    provider.isGameOver ? Icons.refresh : Icons.swap_horiz,
                    size: ui.dp(15),
                    color: provider.isGameOver ? const Color(0xFF2A1700) : Colors.white,
                  ),
                  SizedBox(width: ui.dp(4)),
                  Text(
                    provider.isGameOver ? '重新選角' : '結束回合',
                    style: TextStyle(
                      fontSize: ui.sp(11.5),
                      fontWeight: FontWeight.w700,
                      color: provider.isGameOver ? const Color(0xFF2A1700) : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Spacer(),

          // 3. 右側：骰子 + 金屬輔助按鈕組 (btn-3d-gold, btn-3d-metal, btn-3d-danger)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 骰子按鈕 (btn-3d-gold)
              InkWell(
                onTap: () {
                  DiceDialog.show(
                    context: context,
                    onRoll: (sides, result) {
                      provider.rollDice(
                        sides: sides,
                        rollerName: provider.activePlayerName,
                      );
                    },
                  );
                },
                borderRadius: BorderRadius.circular(ui.dp(6)),
                child: Container(
                  height: ui.dp(30),
                  padding: EdgeInsets.symmetric(horizontal: ui.dp(10)),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFBBF24), Color(0xFFD97706)],
                    ),
                    borderRadius: BorderRadius.circular(ui.dp(6)),
                    border: Border.all(color: const Color(0xFFFDE68A), width: 1.0),
                    boxShadow: [
                      const BoxShadow(
                        color: Color(0xFF78350F),
                        offset: Offset(0, 3),
                        blurRadius: 0,
                      ),
                      BoxShadow(
                        color: Colors.black.withAlpha(90),
                        offset: const Offset(0, 5),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.casino_outlined, size: ui.dp(14), color: const Color(0xFF2A1700)),
                      SizedBox(width: ui.dp(3)),
                      Text(
                        '骰子',
                        style: TextStyle(
                          fontSize: ui.sp(11),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2A1700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: ui.dp(5)),

              // 復原 (Undo) 按鈕 (btn-3d-metal)
              _buildMetalButton(
                ui: ui,
                icon: Icons.undo,
                tooltip: '復原上一步操作 (Undo)',
                onTap: provider.canUndo ? () => provider.undo() : null,
                isEnabled: provider.canUndo,
              ),
              SizedBox(width: ui.dp(5)),

              // 紀錄 (History) 按鈕 (btn-3d-metal)
              _buildMetalButton(
                ui: ui,
                icon: Icons.history,
                tooltip: '查看戰局完整日誌',
                onTap: () => HistoryDialog.show(context: context, logs: provider.logs),
                isEnabled: true,
              ),
              SizedBox(width: ui.dp(5)),

              // 結束對戰按鈕 (btn-3d-danger)
              _buildDangerButton(
                ui: ui,
                isGameOver: provider.isGameOver,
                onTap: provider.isGameOver
                    ? () => _openRestartGameDialog(context, provider)
                    : () => _confirmEndGame(context, provider),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetalButton({
    required UiScale ui,
    required IconData icon,
    required String tooltip,
    required VoidCallback? onTap,
    required bool isEnabled,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ui.dp(6)),
        child: Container(
          width: ui.dp(30),
          height: ui.dp(30),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2E323D), Color(0xFF1A1D24)],
            ),
            borderRadius: BorderRadius.circular(ui.dp(6)),
            border: Border.all(
              color: isEnabled ? const Color(0xFF4B5162) : const Color(0xFF2E323D),
              width: 1.0,
            ),
            boxShadow: [
              const BoxShadow(
                color: Color(0xFF0B0D11),
                offset: Offset(0, 2),
                blurRadius: 0,
              ),
              BoxShadow(
                color: Colors.black.withAlpha(80),
                offset: const Offset(0, 4),
                blurRadius: 6,
              ),
            ],
          ),
          child: Icon(
            icon,
            size: ui.dp(15),
            color: isEnabled ? const Color(0xFFE2E2E9) : const Color(0xFF555968),
          ),
        ),
      ),
    );
  }

  Widget _buildDangerButton({
    required UiScale ui,
    required bool isGameOver,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: isGameOver ? '重新選擇角色與開始對戰' : '提前結束遊戲',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ui.dp(6)),
        child: Container(
          height: ui.dp(30),
          padding: EdgeInsets.symmetric(horizontal: ui.dp(8)),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF3B1A1F), Color(0xFF241013)],
            ),
            borderRadius: BorderRadius.circular(ui.dp(6)),
            border: Border.all(
              color: isGameOver ? const Color(0xFFFBBF24) : const Color(0x8CFF5451),
              width: 1.0,
            ),
            boxShadow: [
              const BoxShadow(
                color: Color(0xFF140709),
                offset: Offset(0, 2),
                blurRadius: 0,
              ),
              BoxShadow(
                color: Colors.black.withAlpha(80),
                offset: const Offset(0, 4),
                blurRadius: 6,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isGameOver ? Icons.refresh : Icons.stop_circle_outlined,
                size: ui.dp(13),
                color: isGameOver ? const Color(0xFFFBBF24) : const Color(0xFFFFB3AD),
              ),
              SizedBox(width: ui.dp(3)),
              Text(
                isGameOver ? '重選' : '結束',
                style: TextStyle(
                  fontSize: ui.sp(10.5),
                  fontWeight: FontWeight.w600,
                  color: isGameOver ? const Color(0xFFFBBF24) : const Color(0xFFFFB3AD),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openRestartGameDialog(BuildContext context, BattleProvider provider) {
    CharacterSelectDialog.show(
      context: context,
      initialStartingPlayer: 0,
      onConfirm: ({
        required CharacterUnit hero1,
        required CharacterUnit hero2,
        required int startingPlayerIndex,
      }) {
        provider.restartGame(
          startingPlayerIndex: startingPlayerIndex,
          hero1: hero1,
          hero2: hero2,
        );
      },
    );
  }

  void _confirmEndGame(BuildContext context, BattleProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1B21),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent),
            SizedBox(width: 8),
            Text('確定提前結束遊戲？', style: TextStyle(color: Color(0xFFE2E2E9), fontSize: 16)),
          ],
        ),
        content: const Text(
          '此操作將結束當前對戰局面。您可以重新開始新遊戲或檢視戰局歷史。',
          style: TextStyle(color: Color(0xFFC2C6D6), fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('繼續遊戲', style: TextStyle(color: Color(0xFF8C909F))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF5451)),
            onPressed: () {
              Navigator.of(ctx).pop();
              provider.manualEndGame();
            },
            child: const Text('確定結束', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
