/// true jika [a] dan [b] jatuh pada hari kalender yang sama.
bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
