import 'package:flutter/material.dart';

class MatchCard extends StatelessWidget {
  final String homeTeam;
  final String awayTeam;
  final String? homeScore;
  final String? awayScore;
  final String? homeLogoUrl;
  final String? awayLogoUrl;
  final String date;
  final String time;
  final String location;
  final String status;
  final Color statusColor;
  final String tournament;
  final VoidCallback? onTap;

  const MatchCard({
    super.key,
    required this.homeTeam,
    required this.awayTeam,
    this.homeScore,
    this.awayScore,
    this.homeLogoUrl,
    this.awayLogoUrl,
    required this.date,
    required this.time,
    required this.location,
    required this.status,
    required this.statusColor,
    required this.tournament,
    this.onTap,
  });

  bool get isFinished => homeScore != null && awayScore != null;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.emoji_events,
                          size: 14,
                          color: Color(0xFF2F5FED),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            tournament,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF2F5FED),
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _teamLogo(homeLogoUrl),
                        const SizedBox(height: 6),
                        Text(
                          homeTeam,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E232C),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Local',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF8391A1),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: isFinished
                        ? Row(
                            children: [
                              Text(
                                homeScore!,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E232C),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                '-',
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Color(0xFF8391A1),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                awayScore!,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E232C),
                                ),
                              ),
                            ],
                          )
                        : const Text(
                            'VS',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF8391A1),
                            ),
                          ),
                  ),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _teamLogo(awayLogoUrl),
                        const SizedBox(height: 6),
                        Text(
                          awayTeam,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E232C),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Visitante',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF8391A1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7FA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: Color(0xFF8391A1),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF8391A1),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Icon(
                      Icons.access_time,
                      size: 14,
                      color: Color(0xFF8391A1),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      time,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF8391A1),
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.location_on,
                      size: 14,
                      color: Color(0xFF8391A1),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        location,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF8391A1),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _teamLogo(String? url) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FA),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE0E5F2), width: 1.5),
      ),
      clipBehavior: Clip.hardEdge,
      child: url != null
          ? Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.shield,
                size: 24,
                color: Color(0xFF2F5FED),
              ),
            )
          : const Icon(
              Icons.shield,
              size: 24,
              color: Color(0xFF2F5FED),
            ),
    );
  }
}
