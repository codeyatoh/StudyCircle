import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class RoomParticipant {
  RoomParticipant({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.isOnStage = false,
    this.hasRequestedStage = false,
    this.isCameraOn = false,
    this.isMicOn = false,
  });

  final String id;
  final String name;
  final String? avatarUrl;
  final bool isOnStage;
  final bool hasRequestedStage;
  final bool isCameraOn;
  final bool isMicOn;

  RoomParticipant copyWith({
    bool? isOnStage,
    bool? hasRequestedStage,
    bool? isCameraOn,
    bool? isMicOn,
  }) {
    return RoomParticipant(
      id: id,
      name: name,
      avatarUrl: avatarUrl,
      isOnStage: isOnStage ?? this.isOnStage,
      hasRequestedStage: hasRequestedStage ?? this.hasRequestedStage,
      isCameraOn: isCameraOn ?? this.isCameraOn,
      isMicOn: isMicOn ?? this.isMicOn,
    );
  }
}

class SubjectRoomPage extends StatefulWidget {
  const SubjectRoomPage({
    super.key,
    required this.subject,
    required this.timerLabel,
    required this.participants,
    this.isHost = false,
    this.onBack,
  });

  final String subject;
  final String timerLabel;
  final List<RoomParticipant> participants;
  final bool isHost;
  final VoidCallback? onBack;

  @override
  State<SubjectRoomPage> createState() => _SubjectRoomPageState();
}

class _SubjectRoomPageState extends State<SubjectRoomPage> {
  late List<RoomParticipant> _participants;
  bool _hasRequestedStage = false;
  bool _isCameraOn = false;
  bool _isMicOn = true;
  bool _isScreenShareOn = false;
  bool _isBreak = false;
  int _breakSeconds = 0;
  Timer? _breakTimer;

  @override
  void initState() {
    super.initState();
    _participants = List<RoomParticipant>.from(widget.participants);
  }

  @override
  void dispose() {
    _breakTimer?.cancel();
    super.dispose();
  }

  List<RoomParticipant> get _onStage =>
      _participants.where((p) => p.isOnStage).toList();

  List<RoomParticipant> get _audience =>
      _participants.where((p) => !p.isOnStage).toList();

  List<RoomParticipant> get _requests =>
      _participants.where((p) => p.hasRequestedStage).toList();

  void _toggleRequestStage() {
    setState(() => _hasRequestedStage = !_hasRequestedStage);
  }

  void _handleBringOnStage(RoomParticipant participant) {
    setState(() {
      _participants = _participants
          .map(
            (p) => p.id == participant.id
                ? p.copyWith(isOnStage: true, hasRequestedStage: false)
                : p,
          )
          .toList();
    });
  }

  void _startBreak(int minutes) {
    setState(() {
      _isBreak = true;
      _breakSeconds = minutes * 60;
    });
    _breakTimer?.cancel();
    _breakTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_breakSeconds <= 0) {
        timer.cancel();
        setState(() => _isBreak = false);
      } else {
        setState(() => _breakSeconds--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed:
                            widget.onBack ?? () => Navigator.of(context).pop(),
                        icon: const Icon(LucideIcons.arrowLeft),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        widget.subject,
                        style: GoogleFonts.pacifico(fontSize: 30),
                      ),
                      const Spacer(),
                      if (widget.isHost)
                        TextButton.icon(
                          onPressed: _requests.isEmpty
                              ? null
                              : () => _showRequests(context),
                          icon: const Icon(LucideIcons.hand, size: 18),
                          label: Text('Requests (${_requests.length})'),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      _ControlButton(
                        icon: _isCameraOn
                            ? LucideIcons.video
                            : LucideIcons.videoOff,
                        label: _isCameraOn ? 'Camera On' : 'Camera Off',
                        onTap: () => setState(() => _isCameraOn = !_isCameraOn),
                      ),
                      const SizedBox(width: 10),
                      _ControlButton(
                        icon: _isMicOn ? LucideIcons.mic : LucideIcons.micOff,
                        label: _isMicOn ? 'Mic On' : 'Mic Off',
                        onTap: () => setState(() => _isMicOn = !_isMicOn),
                      ),
                      const SizedBox(width: 10),
                      _ControlButton(
                        icon: _isScreenShareOn
                            ? LucideIcons.monitor
                            : LucideIcons.monitorOff,
                        label: _isScreenShareOn ? 'Sharing' : 'Share',
                        onTap: () => setState(
                          () => _isScreenShareOn = !_isScreenShareOn,
                        ),
                      ),
                      const Spacer(),
                      if (widget.isHost)
                        TextButton.icon(
                          onPressed: () => _startBreak(10),
                          icon: const Icon(LucideIcons.coffee),
                          label: const Text('Coffee Break'),
                        )
                      else
                        TextButton.icon(
                          onPressed: _toggleRequestStage,
                          icon: const Icon(LucideIcons.hand),
                          label: Text(
                            _hasRequestedStage
                                ? 'Request Sent'
                                : 'Request Stage',
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'On Stage',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: _onStage.isEmpty
                              ? const Center(child: Text('No one on stage yet'))
                              : GridView.builder(
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: 12,
                                        mainAxisSpacing: 12,
                                        childAspectRatio: 1.3,
                                      ),
                                  itemCount: _onStage.length,
                                  itemBuilder: (context, index) {
                                    final participant = _onStage[index];
                                    return _VideoTile(
                                      participant: participant,
                                      isSelf: index == 0 && widget.isHost,
                                    );
                                  },
                                ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Audience (${_audience.length})',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 90,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _audience.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final person = _audience[index];
                              return GestureDetector(
                                onTap: widget.isHost && person.hasRequestedStage
                                    ? () => _handleBringOnStage(person)
                                    : null,
                                child: Column(
                                  children: [
                                    CircleAvatar(
                                      radius: 26,
                                      backgroundImage: person.avatarUrl != null
                                          ? NetworkImage(person.avatarUrl!)
                                          : null,
                                      child: person.avatarUrl == null
                                          ? Text(
                                              person.name
                                                  .substring(0, 2)
                                                  .toUpperCase(),
                                              style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            )
                                          : null,
                                    ),
                                    const SizedBox(height: 6),
                                    SizedBox(
                                      width: 70,
                                      child: Text(
                                        person.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                    if (person.hasRequestedStage)
                                      Container(
                                        margin: const EdgeInsets.only(top: 4),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFEDD5),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          'Request',
                                          style: GoogleFonts.poppins(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF9A3412),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (_isBreak)
              Container(
                color: Colors.black.withOpacity(0.7),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.coffee,
                        size: 48,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Coffee Break',
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _formatDuration(_breakSeconds),
                        style: GoogleFonts.poppins(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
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

  void _showRequests(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Presentation Requests',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (_requests.isEmpty)
                const Text('No requests at the moment')
              else
                ..._requests.map(
                  (participant) => ListTile(
                    leading: CircleAvatar(
                      backgroundImage: participant.avatarUrl != null
                          ? NetworkImage(participant.avatarUrl!)
                          : null,
                      child: participant.avatarUrl == null
                          ? Text(participant.name.substring(0, 2).toUpperCase())
                          : null,
                    ),
                    title: Text(participant.name),
                    trailing: TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _handleBringOnStage(participant);
                      },
                      child: const Text('Approve'),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remaining = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remaining.toString().padLeft(2, '0')}';
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: const Color(0x33FFFFFF),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16),
            const SizedBox(width: 6),
            Text(label, style: GoogleFonts.poppins(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _VideoTile extends StatelessWidget {
  const _VideoTile({required this.participant, this.isSelf = false});

  final RoomParticipant participant;
  final bool isSelf;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: const Color(0xFF1F2937),
        image: participant.avatarUrl != null
            ? DecorationImage(
                image: NetworkImage(participant.avatarUrl!),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: Stack(
        children: [
          if (participant.avatarUrl == null)
            Center(
              child: Text(
                participant.name.substring(0, 2).toUpperCase(),
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          Positioned(
            left: 12,
            bottom: 12,
            right: 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: Colors.black.withOpacity(0.5),
                  ),
                  child: Text(
                    isSelf ? 'You' : participant.name,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      participant.isMicOn
                          ? LucideIcons.mic
                          : LucideIcons.micOff,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      participant.isCameraOn
                          ? LucideIcons.video
                          : LucideIcons.videoOff,
                      size: 16,
                      color: Colors.white,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
