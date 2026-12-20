import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/reservation_model.dart';
import '../../models/table_model.dart';
import '../../services/reservation_service.dart';

class ManageTablesTab extends StatefulWidget {
  const ManageTablesTab({super.key});

  @override
  State<ManageTablesTab> createState() => _ManageTablesTabState();
}

class _ManageTablesTabState extends State<ManageTablesTab> {
  int _section = 0;
  final _service = ReservationService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'จัดการโต๊ะ',
            style: TextStyle(
              fontFamily: 'FCMinimal',
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
      floatingActionButton: _section == 0
          ? FloatingActionButton.extended(
              onPressed: () => _showAddTableDialog(context),
              backgroundColor: const Color(0xFFF0321C),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text(
                'เพิ่มโต๊ะ',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            )
          : null,
      body: Column(
        children: [
          _SectionToggle(
            selected: _section,
            onChanged: (value) => setState(() => _section = value),
          ),
          Expanded(
            child: _section == 0
                ? _TablesView(
                    service: _service,
                    onEdit: _showEditTableDialog,
                    onDelete: _confirmDeleteTable,
                    onStatus: _showTableStatusDialog,
                    onViewSchedule: _showTableScheduleSheet,
                  )
                : _ReservationsView(service: _service),
          ),
        ],
      ),
    );
  }

  void _showAddTableDialog(BuildContext context) {
    final numberCtrl = TextEditingController();
    final seatCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('เพิ่มโต๊ะใหม่'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: numberCtrl,
              decoration: const InputDecoration(labelText: 'หมายเลขโต๊ะ'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: seatCtrl,
              decoration: const InputDecoration(labelText: 'จำนวนที่นั่ง'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton(
            onPressed: () async {
              final number = int.tryParse(numberCtrl.text.trim());
              final seats = int.tryParse(seatCtrl.text.trim());
              if (number == null ||
                  seats == null ||
                  number <= 0 ||
                  seats <= 0) {
                return;
              }
              await FirebaseFirestore.instance.collection('tables').add({
                'tableNumber': number,
                'seatCount': seats,
                'status': 'available',
              });
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('ยืนยัน'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditTableDialog(
    BuildContext context,
    TableModel table,
  ) async {
    await showDialog(
      context: context,
      builder: (_) => _EditTableDialog(
        table: table,
        onSave: (number, seats) => FirebaseFirestore.instance
            .collection('tables')
            .doc(table.id)
            .update({'tableNumber': number, 'seatCount': seats}),
      ),
    );
  }

  Future<void> _confirmDeleteTable(
    BuildContext context,
    TableModel table,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('ลบโต๊ะ'),
        content: Text(
          'ต้องการลบโต๊ะ ${table.tableNumber} หรือไม่?\n'
          'การดำเนินการนี้ไม่สามารถย้อนกลับได้',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF0321C),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('ลบโต๊ะ'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await FirebaseFirestore.instance
          .collection('tables')
          .doc(table.id)
          .delete();
    }
  }

  Future<void> _showTableStatusDialog(
    BuildContext context,
    TableModel table,
  ) async {
    final status = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'สถานะโต๊ะ ${table.tableNumber}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFD6F5E6),
                  child: Icon(Icons.check_circle, color: Color(0xFF13A66A)),
                ),
                title: const Text(
                  'เปิดโต๊ะ / ว่าง',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: const Text('ให้ลูกค้าออนไลน์เลือกจองได้'),
                onTap: () => Navigator.pop(sheetContext, 'available'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFE0E0),
                  child: Icon(Icons.groups, color: Color(0xFFF0321C)),
                ),
                title: const Text(
                  'กำลังใช้งานหน้าร้าน',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: const Text('ป้องกันลูกค้าออนไลน์จองโต๊ะนี้'),
                onTap: () => Navigator.pop(sheetContext, 'occupied'),
              ),
            ],
          ),
        ),
      ),
    );
    if (status == null || !context.mounted) return;
    try {
      await _service.updateTableStatus(table.id, status);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('อัปเดตสถานะโต๊ะไม่สำเร็จ: $error')),
        );
      }
    }
  }

  // แสดงตารางการจองของโต๊ะนี้ "เฉพาะวันนี้" แยกเป็นรายโต๊ะ เรียงตามเวลา
  // เพื่อให้ Admin เห็นภาพรวมว่าโต๊ะนี้มีคิวช่วงไหนบ้าง โดยไม่ต้องไปไล่หาในแท็บ
  // "การจอง" ที่รวมทุกโต๊ะและทุกวันไว้ด้วยกัน ข้อมูลในนี้เป็นแบบ real-time
  // (สตรีมจาก Firestore ตรง ๆ) จึงกดเปลี่ยนสถานะการจองจากในนี้ได้เลย
  void _showTableScheduleSheet(
    BuildContext context,
    TableModel table,
    List<ReservationModel> initialTodayReservations,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        expand: false,
        builder: (sheetContext, scrollController) {
          return SafeArea(
            child: StreamBuilder<List<ReservationModel>>(
              stream: _service.streamAllReservations(),
              initialData: initialTodayReservations,
              builder: (context, snapshot) {
                final reservations = _todayReservationsForTable(
                  snapshot.data ?? initialTodayReservations,
                  table.id,
                  table.tableNumber,
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                      child: Text(
                        'คิววันนี้ • โต๊ะ ${table.tableNumber}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: Text(
                        'รายการจองล่วงหน้าของโต๊ะนี้ในวันนี้ทั้งหมด '
                        '(สถานะโต๊ะปัจจุบันไม่เกี่ยวกับรายการเหล่านี้)',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8B7B76),
                        ),
                      ),
                    ),
                    Expanded(
                      child: reservations.isEmpty
                          ? const Center(
                              child: Text('ยังไม่มีการจองโต๊ะนี้ในวันนี้'),
                            )
                          : ListView.separated(
                              controller: scrollController,
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                              itemCount: reservations.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) =>
                                  _TableScheduleTile(
                                    reservation: reservations[index],
                                    onChangeStatus: (status) =>
                                        _changeReservationStatus(
                                          context,
                                          reservations[index],
                                          status,
                                        ),
                                  ),
                            ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _changeReservationStatus(
    BuildContext context,
    ReservationModel reservation,
    String status,
  ) async {
    try {
      await _service.updateReservationStatus(
        reservation.id,
        reservation.tableId,
        status,
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('อัปเดตสถานะไม่สำเร็จ: $error')));
      }
    }
  }
}

// กรอง + เรียงการจองของโต๊ะเดียว เฉพาะที่จองไว้สำหรับ "วันนี้" ตามเวลา
// ใช้ร่วมกันทั้งตอนแสดง badge จำนวนคิวบนการ์ดโต๊ะ และในหน้าตารางเวลาของโต๊ะ
List<ReservationModel> _todayReservationsForTable(
  List<ReservationModel> reservations,
  String tableId,
  int tableNumber,
) {
  final now = DateTime.now();

  final result = reservations.where((reservation) {
    final date = reservation.reservationDate?.toLocal();

    // รองรับรายการเก่าที่เก็บ tableId เป็นหมายเลขโต๊ะแทน document ID
    final sameTable =
        reservation.tableId == tableId ||
        reservation.tableId == tableNumber.toString();

    final today =
        date != null &&
        date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;

    final active = reservation.status != 'cancelled';

    debugPrint(
      'CHECK RESERVATION: '
      'tableId=${reservation.tableId} '
      'targetTable=$tableId '
      'date=$date '
      'today=$today '
      'status=${reservation.status} '
      'sameTable=$sameTable',
    );

    return sameTable && today && active;
  }).toList();

  debugPrint('TABLE $tableId TODAY RESERVATIONS = ${result.length}');

  return result;
}

class _SectionToggle extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;

  const _SectionToggle({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      height: 45,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _ToggleItem(
            label: 'จัดการโต๊ะ',
            selected: selected == 0,
            onTap: () => onChanged(0),
          ),
          _ToggleItem(
            label: 'การจอง',
            selected: selected == 1,
            onTap: () => onChanged(1),
          ),
        ],
      ),
    );
  }
}

class _ToggleItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFF0321C) : Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF8B7B76),
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class _TablesView extends StatelessWidget {
  final ReservationService service;
  final Future<void> Function(BuildContext context, TableModel table) onEdit;
  final Future<void> Function(BuildContext context, TableModel table) onDelete;
  final Future<void> Function(BuildContext context, TableModel table) onStatus;
  final void Function(
    BuildContext context,
    TableModel table,
    List<ReservationModel> todayReservations,
  )
  onViewSchedule;

  const _TablesView({
    required this.service,
    required this.onEdit,
    required this.onDelete,
    required this.onStatus,
    required this.onViewSchedule,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<TableModel>>(
      stream: service.streamTables(),
      builder: (context, tableSnapshot) {
        if (tableSnapshot.hasError) {
          return Center(
            child: Text('โหลดโต๊ะไม่สำเร็จ: ${tableSnapshot.error}'),
          );
        }
        if (tableSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final tables = tableSnapshot.data ?? [];
        if (tables.isEmpty) {
          return const Center(child: Text('ยังไม่มีโต๊ะ กดปุ่มเพิ่มโต๊ะ'));
        }
        // สตรีมการจองทั้งหมดมาด้วย เพื่อสรุปให้เห็นว่าแต่ละโต๊ะมีคิววันนี้กี่รายการ
        // และให้ Admin เปิดดูตารางเวลาของโต๊ะนั้น ๆ ได้จากในการ์ดโต๊ะเลย
        return StreamBuilder<List<ReservationModel>>(
          stream: service.streamAllReservations(),
          builder: (context, reservationSnapshot) {
            if (reservationSnapshot.hasError) {
              return Center(
                child: Text(
                  'โหลดการจองไม่สำเร็จ: ${reservationSnapshot.error}',
                  style: const TextStyle(color: Colors.white),
                ),
              );
            }

            if (reservationSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final allReservations = reservationSnapshot.data ?? [];

            debugPrint('จำนวนการจองทั้งหมด: ${allReservations.length}');

            for (final reservation in allReservations) {
              debugPrint(
                'reservation: '
                'id=${reservation.id}, '
                'tableId=${reservation.tableId}, '
                'date=${reservation.reservationDate}, '
                'status=${reservation.status}',
              );
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final horizontalPadding = width >= 700 ? 24.0 : 16.0;

                // ค่าคอลัมน์/ความสูงจะปรับตามความกว้างหน้าจอ
                final maxCrossAxisExtent = width < 420
                    ? 180.0
                    : width < 700
                    ? 220.0
                    : 260.0;

                final itemHeight = width < 420
                    ? 200.0
                    : width < 700
                    ? 210.0
                    : 220.0;

                return GridView.builder(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    0,
                    horizontalPadding,
                    100,
                  ),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: maxCrossAxisExtent,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: itemHeight,
                  ),
                  itemCount: tables.length,
                  itemBuilder: (context, index) {
                    final table = tables[index];
                    final todayReservations = _todayReservationsForTable(
                      allReservations,
                      table.id,
                      table.tableNumber,
                    );
                    return _TableCard(
                      table: table,
                      todayReservationCount: todayReservations.length,
                      onEdit: () => onEdit(context, table),
                      onDelete: () => onDelete(context, table),
                      onStatus: () => onStatus(context, table),
                      onViewSchedule: () =>
                          onViewSchedule(context, table, todayReservations),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

class _TableCard extends StatelessWidget {
  final TableModel table;
  final int todayReservationCount;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onStatus;
  final VoidCallback onViewSchedule;

  const _TableCard({
    required this.table,
    required this.todayReservationCount,
    required this.onEdit,
    required this.onDelete,
    required this.onStatus,
    required this.onViewSchedule,
  });

  @override
  Widget build(BuildContext context) {
    final occupied = table.status == 'occupied';
    final reserved = table.status == 'reserved';
    final unavailable = occupied || reserved;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
      decoration: BoxDecoration(
        color: unavailable ? const Color(0xFFF0321C) : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'โต๊ะ ${table.tableNumber}',
                style: TextStyle(
                  color: unavailable ? Colors.white : const Color(0xFF201D1B),
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              GestureDetector(
                onTap: onStatus,
                child: _StatusChip(
                  label: occupied
                      ? 'หน้าร้าน'
                      : reserved
                      ? 'จองแล้ว'
                      : 'ว่าง',
                  reserved: unavailable,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${table.seatCount} ที่นั่ง',
            style: TextStyle(
              color: unavailable ? Colors.white : const Color(0xFF8B7B76),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),

          GestureDetector(
            onTap: onViewSchedule,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: unavailable
                    ? Colors.white.withValues(alpha: 0.15)
                    : const Color(0xFFFFF4E8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.event_note,
                    size: 14,
                    color: unavailable ? Colors.white : const Color(0xFFF0321C),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      todayReservationCount > 0
                          ? 'คิววันนี้ $todayReservationCount รายการ'
                          : 'ไม่มีคิววันนี้',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: unavailable
                            ? Colors.white
                            : const Color(0xFFF0321C),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 14,
                    color: unavailable ? Colors.white : const Color(0xFFF0321C),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),
          Divider(color: unavailable ? Colors.white : const Color(0xFFE9DDD7)),
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _RoundAction(
                icon: Icons.edit_outlined,
                color: const Color(0xFFF0321C),
                background: unavailable
                    ? Colors.white
                    : const Color(0xFFFFF4E8),
                onTap: onEdit,
              ),
              _RoundAction(
                icon: Icons.delete_outline,
                color: const Color(0xFFFF4D55),
                background: unavailable
                    ? Colors.white
                    : const Color(0xFFFFE2E2),
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool reserved;

  const _StatusChip({required this.label, required this.reserved});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: reserved ? Colors.white : const Color(0xFFB9F4D9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: reserved ? const Color(0xFFF0321C) : const Color(0xFF13A66A),
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

// การ์ดแสดงรายการจองหนึ่งรายการในหน้าตารางเวลาของโต๊ะ (per-table schedule sheet)
// ใช้ label/สีชุดเดียวกับ _StatusAction, _ReservationStatus ที่มีอยู่แล้ว
class _TableScheduleTile extends StatelessWidget {
  final ReservationModel reservation;
  final void Function(String status) onChangeStatus;

  const _TableScheduleTile({
    required this.reservation,
    required this.onChangeStatus,
  });

  @override
  Widget build(BuildContext context) {
    final statusText = switch (reservation.status) {
      'pending' => 'รอดำเนินการ',
      'confirmed' => 'จองแล้ว',
      'completed' => 'สำเร็จ',
      'cancelled' => 'ยกเลิกแล้ว',
      _ => reservation.status,
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0DFCF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                reservation.reservationTime ?? 'ไม่ระบุเวลา',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF201D1B),
                ),
              ),
              _ReservationStatus(label: statusText, status: reservation.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'จำนวน ${reservation.partySize} คน',
            style: const TextStyle(color: Color(0xFF8B7B76), fontSize: 12),
          ),
          if (reservation.status != 'completed' &&
              reservation.status != 'cancelled') ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (reservation.status == 'pending')
                  _StatusAction(
                    label: 'ยืนยัน',
                    onPressed: () => onChangeStatus('confirmed'),
                  ),
                if (reservation.status == 'confirmed')
                  _StatusAction(
                    label: 'สำเร็จ',
                    onPressed: () => onChangeStatus('completed'),
                  ),
                _StatusAction(
                  label: 'ยกเลิก',
                  onPressed: () => onChangeStatus('cancelled'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ReservationsView extends StatelessWidget {
  final ReservationService service;

  const _ReservationsView({required this.service});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ReservationModel>>(
      stream: service.streamAllReservations(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('โหลดการจองไม่สำเร็จ: ${snapshot.error}'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final reservations = snapshot.data ?? [];
        if (reservations.isEmpty) {
          return const Center(child: Text('ยังไม่มีรายการจองโต๊ะ'));
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          itemCount: reservations.length,
          separatorBuilder: (context, index) => const SizedBox(height: 14),
          itemBuilder: (context, index) => _ReservationCard(
            reservation: reservations[index],
            service: service,
          ),
        );
      },
    );
  }
}

class _ReservationCard extends StatelessWidget {
  final ReservationModel reservation;
  final ReservationService service;

  const _ReservationCard({required this.reservation, required this.service});

  @override
  Widget build(BuildContext context) {
    final statusText = switch (reservation.status) {
      'pending' => 'รอดำเนินการ',
      'confirmed' => 'จองแล้ว',
      'completed' => 'สำเร็จ',
      'cancelled' => 'ยกเลิกแล้ว',
      _ => reservation.status,
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0321C),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'โต๊ะ ${reservation.tableNumber ?? reservation.tableId}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              _ReservationStatus(label: statusText, status: reservation.status),
            ],
          ),
          const SizedBox(height: 4),
          Text('จำนวน ${reservation.partySize} คน'),
          if (reservation.reservationDate != null ||
              reservation.reservationTime != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _reservationSchedule(reservation),
                style: const TextStyle(fontSize: 12),
              ),
            ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: Colors.white, height: 1),
          ),
          Text('สถานะ: ${reservation.status}'),
          if (reservation.status != 'completed' &&
              reservation.status != 'cancelled') ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                if (reservation.status == 'pending')
                  _StatusAction(
                    label: 'ยืนยัน',
                    onPressed: () => _changeStatus(context, 'confirmed'),
                  ),
                if (reservation.status == 'confirmed')
                  _StatusAction(
                    label: 'สำเร็จ',
                    onPressed: () => _changeStatus(context, 'completed'),
                  ),
                _StatusAction(
                  label: 'ยกเลิก',
                  onPressed: () => _changeStatus(context, 'cancelled'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _reservationSchedule(ReservationModel reservation) {
    final date = reservation.reservationDate;
    final dateText = date == null
        ? ''
        : '${date.day.toString().padLeft(2, '0')}/'
              '${date.month.toString().padLeft(2, '0')}/${date.year}';
    final timeText = reservation.reservationTime ?? '';
    if (dateText.isEmpty) return 'เวลา: $timeText';
    if (timeText.isEmpty) return 'วันที่: $dateText';
    return 'วันที่: $dateText • เวลา: $timeText';
  }

  Future<void> _changeStatus(BuildContext context, String status) async {
    try {
      await service.updateReservationStatus(
        reservation.id,
        reservation.tableId,
        status,
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('อัปเดตสถานะไม่สำเร็จ: $error')));
      }
    }
  }
}

class _StatusAction extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _StatusAction({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF201D1B),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
    );
  }
}

class _EditTableDialog extends StatefulWidget {
  final TableModel table;
  final Future<void> Function(int number, int seats) onSave;

  const _EditTableDialog({required this.table, required this.onSave});

  @override
  State<_EditTableDialog> createState() => _EditTableDialogState();
}

class _EditTableDialogState extends State<_EditTableDialog> {
  late final TextEditingController _numberController;
  late final TextEditingController _seatController;
  String? _errorMessage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _numberController = TextEditingController(
      text: '${widget.table.tableNumber}',
    );
    _seatController = TextEditingController(text: '${widget.table.seatCount}');
  }

  @override
  void dispose() {
    _numberController.dispose();
    _seatController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final number = int.tryParse(_numberController.text.trim());
    final seats = int.tryParse(_seatController.text.trim());
    if (number == null || seats == null || number <= 0 || seats <= 0) {
      setState(
        () => _errorMessage = 'กรุณากรอกหมายเลขโต๊ะและจำนวนที่นั่งให้ถูกต้อง',
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await widget.onSave(number, seats);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorMessage = 'บันทึกข้อมูลไม่สำเร็จ: $error';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('แก้ไขโต๊ะ ${widget.table.tableNumber}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _numberController,
            enabled: !_isSaving,
            decoration: const InputDecoration(labelText: 'หมายเลขโต๊ะ'),
            keyboardType: TextInputType.number,
          ),
          TextField(
            controller: _seatController,
            enabled: !_isSaving,
            decoration: const InputDecoration(labelText: 'จำนวนที่นั่ง'),
            keyboardType: TextInputType.number,
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('ยกเลิก'),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('บันทึก'),
        ),
      ],
    );
  }
}

class _ReservationStatus extends StatelessWidget {
  final String label;
  final String status;

  const _ReservationStatus({required this.label, required this.status});

  @override
  Widget build(BuildContext context) {
    final success = status == 'completed';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: success ? const Color(0xFFB9F4D9) : Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: success ? const Color(0xFF13A66A) : const Color(0xFFF0321C),
          fontWeight: FontWeight.w900,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  const _RoundAction({
    required this.icon,
    required this.color,
    required this.background,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(icon, color: color, size: 17),
        ),
      ),
    );
  }
}
