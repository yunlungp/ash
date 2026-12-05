import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/battle_provider.dart';
import 'minion_slot.dart';
import 'unit_card.dart';

class PlayerPanel extends StatelessWidget {
  final int playerIndex; // 0: Player 1 (左), 1: Player 2 (右)

  const PlayerPanel({
    super.key,
    required this.playerIndex,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BattleProvider>();
    final isPlayer1 = playerIndex == 0;
    final hero = isPlayer1 ? provider.player1 : provider.player2;
    final minions = isPlayer1 ? provider.player1Minions : provider.player2Minions;
    final isActiveTurn = provider.activePlayerIndex == playerIndex;
    final themeColor = isPlayer1 ? const Color(0xFF3B82F6) : const Color(0xFFEF4444);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: const Color(0xFF111622),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActiveTurn ? themeColor : const Color(0xFF222B3A),
          width: isActiveTurn ? 2.0 : 1.2,
        ),
        boxShadow: [
          if (isActiveTurn)
            BoxShadow(
              color: themeColor.withAlpha(45),
              blurRadius: 14,
              spreadRadius: 1,
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 3.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 英雄主卡片 (緊湊尺寸，節省高度留給小兵)
              UnitCard(
                unit: hero,
                isPlayer1: isPlayer1,
                isCompact: false,
              ),
              const SizedBox(height: 2),

              // 下方小兵區域 (包含小兵數量指示列、3 個小兵槽位、長按拖曳提示)
              Expanded(
                child: MinionsSection(
                  playerIndex: playerIndex,
                  minions: minions,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
