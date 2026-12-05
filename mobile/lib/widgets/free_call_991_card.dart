import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../services/emergency_call_service.dart';
import '../theme.dart';

/// High-visibility, one-tap 991 toll-free emergency & incident calling card.
/// Designed so citizens can immediately place a free voice call instead of
/// (or before) filling out a written report.
class FreeCall991Card extends StatefulWidget {
  final bool compact;
  final VoidCallback? onCallOverride;

  const FreeCall991Card({
    super.key,
    this.compact = false,
    this.onCallOverride,
  });

  @override
  State<FreeCall991Card> createState() => _FreeCall991CardState();
}

class _FreeCall991CardState extends State<FreeCall991Card> {
  bool _isCalling = false;

  Future<void> _handleCall() async {
    if (_isCalling) return;
    setState(() => _isCalling = true);
    try {
      if (widget.onCallOverride != null) {
        widget.onCallOverride!();
      } else {
        await EmergencyCallService.callHotline(context);
      }
    } finally {
      if (mounted) {
        setState(() => _isCalling = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _isCalling ? null : _handleCall,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFDC2626), Color(0xFF991B1B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: CivicColors.priorityCritical.withValues(alpha: 0.32),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(widget.compact ? 14 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Glowing phone icon badge
                    Container(
                      width: widget.compact ? 44 : 50,
                      height: widget.compact ? 44 : 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.45),
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.phone_in_talk_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: CivicColors.emeraldGreen,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'call_991_badge'.tr(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'call_991_title'.tr(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: widget.compact ? 15 : 17,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'call_991_desc'.tr(),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: widget.compact ? 12.5 : 13,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isCalling ? null : _handleCall,
                    icon: _isCalling
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Color(0xFFB91C1C),
                            ),
                          )
                        : const Icon(Icons.call_rounded, size: 20),
                    label: Text(
                      'call_991_button'.tr(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFFB91C1C),
                      elevation: 0,
                      padding: EdgeInsets.symmetric(
                        vertical: widget.compact ? 12 : 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
