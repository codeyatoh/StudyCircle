import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class TimePicker extends StatefulWidget {
  const TimePicker({
    super.key,
    required this.hour,
    required this.minute,
    required this.period,
    required this.onHourChange,
    required this.onMinuteChange,
    required this.onPeriodChange,
    this.hours = const [
      '01',
      '02',
      '03',
      '04',
      '05',
      '06',
      '07',
      '08',
      '09',
      '10',
      '11',
      '12',
    ],
    this.minutes = const ['00', '30'],
    this.periods = const ['AM', 'PM'],
  });

  final String hour;
  final String minute;
  final String period;
  final ValueChanged<String> onHourChange;
  final ValueChanged<String> onMinuteChange;
  final ValueChanged<String> onPeriodChange;
  final List<String> hours;
  final List<String> minutes;
  final List<String> periods;

  @override
  State<TimePicker> createState() => _TimePickerState();
}

class _TimePickerState extends State<TimePicker> {
  bool _hourOpen = false;
  bool _minuteOpen = false;
  bool _periodOpen = false;

  void _closeAll() {
    setState(() {
      _hourOpen = false;
      _minuteOpen = false;
      _periodOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FocusScope(
      child: Focus(
        onFocusChange: (value) {
          if (!value) _closeAll();
        },
        child: Row(
          children: [
            Expanded(
              child: _buildDropdown(
                label: widget.hour,
                isOpen: _hourOpen,
                onTap: () => setState(() {
                  _hourOpen = !_hourOpen;
                  _minuteOpen = false;
                  _periodOpen = false;
                }),
                items: widget.hours,
                onSelect: (value) {
                  widget.onHourChange(value);
                  _closeAll();
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text(':', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            Expanded(
              child: _buildDropdown(
                label: widget.minute,
                isOpen: _minuteOpen,
                onTap: () => setState(() {
                  _minuteOpen = !_minuteOpen;
                  _hourOpen = false;
                  _periodOpen = false;
                }),
                items: widget.minutes,
                onSelect: (value) {
                  widget.onMinuteChange(value);
                  _closeAll();
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildDropdown(
                label: widget.period,
                isOpen: _periodOpen,
                onTap: () => setState(() {
                  _periodOpen = !_periodOpen;
                  _hourOpen = false;
                  _minuteOpen = false;
                }),
                items: widget.periods,
                onSelect: (value) {
                  widget.onPeriodChange(value);
                  _closeAll();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required bool isOpen,
    required VoidCallback onTap,
    required List<String> items,
    required ValueChanged<String> onSelect,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white.withOpacity(isOpen ? 0.6 : 0.4),
              border: Border.all(
                color: isOpen
                    ? const Color(0x805EADAF)
                    : Colors.white.withOpacity(0.5),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                Icon(
                  isOpen ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                  size: 16,
                  color: const Color(0xFF4B5563),
                ),
              ],
            ),
          ),
        ),
        if (isOpen)
          Container(
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white.withOpacity(0.95),
              border: Border.all(color: Colors.white.withOpacity(0.6)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x26000000),
                  blurRadius: 16,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            constraints: const BoxConstraints(maxHeight: 200),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: items
                  .map(
                    (value) => InkWell(
                      onTap: () => onSelect(value),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        color: value == label
                            ? const Color(0x335EADAF)
                            : Colors.transparent,
                        child: Text(
                          value,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: const Color(0xFF374151),
                            fontWeight: value == label
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    );
  }
}
