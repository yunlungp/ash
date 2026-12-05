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
    final activeColor = isP1Active ? const Color(0xFF3B82F6) : const Color(0xFFEF4444);
    final activeName = isP1Active ? 'P1' : 'P2';
    final ui = UiScale.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: ui.dp(6), vertical: ui.dp(3)),
      child: Row(
        children: [
          // 1. 左側：ROUND 徽章 (橘黃膠囊)
          Container(
            padding: EdgeInsets.symmetric(horizontal: ui.dp(10), vertical: ui.dp(4)),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE58A1F), Color(0xFFD97706)],
              ),
              borderRadius: BorderRadius.circular(ui.dp(14)),
              border: Border.all(color: const Color(0xFFF59E0B), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withAlpha(50),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Text(
              'ROUND ${provider.roundNumber}',
              style: TextStyle(
                color: const Color(0xFF1E1405),
                fontSize: ui.sp(11.5),
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
          ),
          SizedBox(width: ui.dp(6)),

          // 2. 當前行動指示標籤 (深藍/深紅底帶小圓點)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: EdgeInsets.symmetric(horizontal: ui.dp(10), vertical: ui.dp(4)),
            decoration: BoxDecoration(
              color: isP1Active ? const Color(0xFF193256) : const Color(0xFF4C1D24),
              borderRadius: BorderRadius.circular(ui.dp(14)),
              border: Border.all(
                color: isP1Active ? const Color(0xFF3B82F6) : const Color(0xFFEF4444),
                width: 1.2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: ui.dp(6),
                  height: ui.dp(6),
                  decoration: BoxDecoration(
                    color: activeColor,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: ui.dp(5)),
                Text(
                  '$activeName 行動中',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: ui.sp(11),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          // 3. 中間偏右：結束回合按鈕 (深藍/深紅底、白字)
          SizedBox(
            height: ui.dp(28),
            child: ElevatedButton.icon(
              onPressed: provider.isGameOver
                  ? () => _openRestartGameDialog(context, provider)
                  : () => provider.nextTurn(),
              icon: Icon(
                provider.isGameOver ? Icons.refresh : Icons.sync_alt,
                size: ui.dp(14),
                color: Colors.white,
              ),
              label: Text(
                provider.isGameOver ? '重新選角' : '結束回合',
                style: TextStyle(
                  fontSize: ui.sp(11),
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: provider.isGameOver
                    ? Colors.amber.shade700
                    : const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: ui.dp(14)),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(ui.dp(8)),
                  side: BorderSide(
                    color: provider.isGameOver ? Colors.amberAccent : const Color(0xFF60A5FA),
                    width: 1.0,
                  ),
                ),
              ),
            ),
          ),

          const Spacer(),

          // 4. 右側工具列 (骰子、復原、紀錄、結束)
          // 骰子按鈕 (琥珀金)
          SizedBox(
            height: ui.dp(28),
            child: ElevatedButton.icon(
              onPressed: () {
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
              icon: Icon(Icons.casino_outlined, size: ui.dp(14), color: const Color(0xFF1A1305)),
              label: Text(
                '骰子',
                style: TextStyle(
                  fontSize: ui.sp(11),
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF1A1305),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD97706),
                padding: EdgeInsets.symmetric(horizontal: ui.dp(10)),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(ui.dp(7)),
                  side: const BorderSide(color: Color(0xFFF59E0B), width: 1.0),
                ),
              ),
            ),
          ),
          SizedBox(width: ui.dp(5)),

          // 復原 (Undo) 按鈕
          _toolSquareBtn(
            ui: ui,
            icon: Icons.undo,
            tooltip: '復原上一步操作 (Undo)',
            onTap: provider.canUndo ? () => provider.undo() : null,
            isEnabled: provider.canUndo,
          ),
          SizedBox(width: ui.dp(4)),

          // 紀錄 (History) 按鈕
          _toolSquareBtn(
            ui: ui,
            icon: Icons.history,
            tooltip: '查看戰局完整日誌',
            onTap: () => HistoryDialog.show(context: context, logs: provider.logs),
            isEnabled: true,
          ),
          SizedBox(width: ui.dp(4)),

          // 結束遊戲 / 重新選角按鈕 (深紅底邊框)
          _endGameBtn(context, provider, ui),
        ],
      ),
    );
  }

  Widget _toolSquareBtn({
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
          width: ui.dp(28),
          height: ui.dp(28),
          decoration: BoxDecoration(
            color: const Color(0xFF19202D),
            borderRadius: BorderRadius.circular(ui.dp(6)),
            border: Border.all(
              color: isEnabled ? const Color(0xFF334155) : const Color(0xFF202938),
              width: 1.0,
            ),
          ),
          child: Icon(
            icon,
            size: ui.dp(14),
            color: isEnabled ? Colors.white70 : Colors.white24,
          ),
        ),
      ),
    );
  }

  Widget _endGameBtn(BuildContext context, BattleProvider provider, UiScale ui) {
    final isGameOver = provider.isGameOver;
    return Tooltip(
      message: isGameOver ? '重新選擇角色與開始對戰' : '提前結束遊戲',
      child: InkWell(
        onTap: isGameOver
            ? () => _openRestartGameDialog(context, provider)
            : () => _confirmEndGame(context, provider),
        borderRadius: BorderRadius.circular(ui.dp(6)),
        child: Container(
          height: ui.dp(28),
          padding: EdgeInsets.symmetric(horizontal: ui.dp(8)),
          decoration: BoxDecoration(
            color: isGameOver ? const Color(0xFF3A2814) : const Color(0xFF2A1519),
            borderRadius: BorderRadius.circular(ui.dp(6)),
            border: Border.all(
              color: isGameOver ? const Color(0xFFF59E0B) : const Color(0xFF7F1D1D),
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isGameOver ? Icons.refresh : Icons.power_settings_new,
                size: ui.dp(13),
                color: isGameOver ? Colors.amberAccent : const Color(0xFFF87171),
              ),
              SizedBox(width: ui.dp(3)),
              Text(
                isGameOver ? '重選' : '結束',
                style: TextStyle(
                  fontSize: ui.sp(10.5),
                  fontWeight: FontWeight.bold,
                  color: isGameOver ? Colors.amberAccent : const Color(0xFFF87171),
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
        backgroundColor: const Color(0xFF1E2430),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent),
            SizedBox(width: 8),
            Text('確定提前結束遊戲？', style: TextStyle(color: Colors.white, fontSize: 16)),
          ],
        ),
        content: const Text(
          '此操作將結束當前對戰局面。您可以重新開始新遊戲或檢視戰局歷史。',
          style: TextStyle(color: Colors.white70, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('繼續遊戲', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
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
