import 'package:flutter/material.dart';

class TournamentListItem extends StatelessWidget {
  final String name;
  final String sport;
  final String category;
  final int teams;
  final String status;
  final Color statusColor;
  final String startDate;
  final String? imageUrl;
  final VoidCallback? onTap;
  final Widget? bottomActions;

  const TournamentListItem({
    super.key,
    required this.name,
    required this.sport,
    required this.category,
    required this.teams,
    required this.status,
    required this.statusColor,
    required this.startDate,
    this.imageUrl,
    this.onTap,
    this.bottomActions,
  });

  String _formatDate(String raw) {
    try {
      final d = DateTime.parse(raw);
      final day   = d.day.toString().padLeft(2, '0');
      final month = d.month.toString().padLeft(2, '0');
      final year  = (d.year % 100).toString().padLeft(2, '0');
      return '$day/$month/$year';
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = _formatDate(startDate);
    final url = (imageUrl != null && imageUrl!.isNotEmpty) ? imageUrl : null;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            SizedBox(
              height: 155,
              width: double.infinity,
              child: url != null
                  ? Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _imagePlaceholder(),
                    )
                  : _imagePlaceholder(),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E232C),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  
                  Text(
                    '$sport · $category',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF8391A1),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  
                  Row(
                    children: [
                      
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: statusColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  status,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      
                      const Icon(Icons.group,
                          size: 14, color: Color(0xFF8391A1)),
                      const SizedBox(width: 4),
                      Text(
                        '$teams eq.',
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF8391A1)),
                      ),
                      const SizedBox(width: 10),
                      
                      const Icon(Icons.calendar_today,
                          size: 14, color: Color(0xFF8391A1)),
                      const SizedBox(width: 4),
                      Text(
                        formattedDate,
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF8391A1)),
                      ),
                    ],
                  ),
                  if (bottomActions != null) ...[   
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: Color(0xFFE8ECF4)),
                    const SizedBox(height: 10),
                    bottomActions!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() => Container(
        color: const Color(0xFFE8EEFF),
        child: const Center(
          child: Icon(Icons.emoji_events, size: 56, color: Color(0xFF2F5FED)),
        ),
      );
}
