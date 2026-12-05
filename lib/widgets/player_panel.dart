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

    // 色系對標 design.txt:
    // P1 主色: primary-container (#4D8EFF)
    // P2 主色: tertiary-container (#FF5451)
    final topBarColor = isPlayer1
        ? const Color(0xFF4D8EFF)
        : const Color(0xFFFF5451).withAlpha(200);

    final borderColor = isActiveTurn
        ? (isPlayer1 ? const Color(0xFF4D8EFF).withAlpha(200) : const Color(0xFFFF5451).withAlpha(200))
        : const Color(0xFF353945); // outline-variant

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1B21), // bg-surface-container-low
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: borderColor,
          width: isActiveTurn ? 1.4 : 1.0,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Slanted HUD Top Accent (h-1 w-full)
            Container(
              height: 3,
              color: topBarColor,
            ),

            // 主卡片與小兵展示區 (p-gutter-sm flex flex-col gap-1.5 flex-1)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 4.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 英雄主卡片
                    UnitCard(
                      unit: hero,
                      isPlayer1: isPlayer1,
                      isCompact: false,
                    ),
                    const SizedBox(height: 3),

                    // 下方小兵區域 (包含小兵 Header、3 個 Deployment Bays、長按拖曳提示)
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
          ],
        ),
      ),
    );
  }
}
