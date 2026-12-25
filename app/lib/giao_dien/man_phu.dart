import 'package:material_ui/material_ui.dart';
import 'package:tsumind_game_kit/tsumind_game_kit.dart';

import '../loi/cap_do.dart';
import 'man_choi.dart';
import 'mat_o.dart';
import 'tuy_chon.dart';

Future<void> moManChoi(BuildContext context, int cap) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ManChoi(chiSoCap: cap)));

/// Màn chính: mở đầu + chơi tiếp cấp gần nhất đã mở.
class ManChinh extends StatefulWidget {
  const ManChinh({super.key});

  @override
  State<ManChinh> createState() => _ManChinhState();
}

class _ManChinhState extends State<ManChinh> {
  @override
  Widget build(BuildContext context) {
    final dv = DichVuGame.cua(context);
    final kl = dv.kyLuc;
    final tc = TuyChon.cua(dv.noi);
    var cap = tc.capCuoi.clamp(0, dsCapDo.length - 1);
    if (!kl.daMo(cap)) cap = 0;
    final daChoi = kl.tongSao(dsCapDo.length) > 0;
    return ManMoDau(
      nutChinh: daChoi ? 'Chơi tiếp · Cấp ${cap + 1}' : 'Chơi ngay',
      khiChoi: () async {
        await moManChoi(context, cap);
        if (mounted) setState(() {});
      },
      dongTrangThai: daChoi ? 'Đã có ${kl.tongSao(dsCapDo.length)}/${dsCapDo.length * 3} sao' : null,
      nutPhu: [
        ('Chọn cấp', Icons.grid_view_rounded, () async {
          await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ManChonCap()));
          if (mounted) setState(() {});
        }),
        ('Chủ đề hình', Icons.style_outlined, () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ManChuDe()))),
        ('Kỷ lục', Icons.emoji_events_outlined, () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ManKyLuc()))),
      ],
    );
  }
}

class ManChonCap extends StatefulWidget {
  const ManChonCap({super.key});

  @override
  State<ManChonCap> createState() => _ManChonCapState();
}

class _ManChonCapState extends State<ManChonCap> {
  @override
  Widget build(BuildContext context) {
    final dv = DichVuGame.cua(context);
    final kl = dv.kyLuc;
    final tt = Theme.of(context).textTheme;
    final mau = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Chọn cấp')),
      body: SafeArea(
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.95,
          ),
          itemCount: dsCapDo.length,
          itemBuilder: (context, i) {
            final c = dsCapDo[i];
            final mo = kl.daMo(i);
            final tot = kl.tot(i);
            return Semantics(
              button: mo,
              label: 'Cấp ${i + 1}, ${c.ten}, ${c.hang} nhân ${c.cot}${mo ? ', ${kl.sao(i)} sao' : ', đang khoá'}',
              child: ExcludeSemantics(
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: mo
                        ? () async {
                            dv.phanHoi.cham();
                            await moManChoi(context, i);
                            if (mounted) setState(() {});
                          }
                        : () => ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(content: Text('Hoàn thành cấp $i để mở cấp ${i + 1}'))),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('${i + 1}',
                              style: tt.displaySmall?.copyWith(fontWeight: FontWeight.w900, color: mo ? mau.primary : mau.outline)),
                          Text(c.ten, style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                          Text('${c.hang} x ${c.cot}', style: tt.bodySmall?.copyWith(color: mau.onSurfaceVariant)),
                          const SizedBox(height: 8),
                          if (mo) HangSao(sao: kl.sao(i), co: 22) else Icon(Icons.lock_outline_rounded, color: mau.outline),
                          if (tot != null) Text('Tốt nhất: ${tot.diem} điểm', style: tt.labelSmall),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class ManChuDe extends StatefulWidget {
  const ManChuDe({super.key});

  @override
  State<ManChuDe> createState() => _ManChuDeState();
}

class _ManChuDeState extends State<ManChuDe> {
  @override
  Widget build(BuildContext context) {
    final tc = TuyChon.cua(DichVuGame.cua(context).noi);
    final ds = [(TuyChon.theoCap, 'Theo cấp (đổi dần khi lên cấp)', null), for (final c in dsChuDe) (c.id, c.ten, c)];
    return Scaffold(
      appBar: AppBar(title: const Text('Chủ đề hình')),
      body: RadioGroup<String>(
        groupValue: tc.chuDe,
        onChanged: (v) => setState(() => tc.chuDe = v ?? TuyChon.theoCap),
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            for (final (id, ten, cd) in ds)
              RadioListTile<String>(
                value: id,
                title: Text(ten),
                subtitle: cd == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(children: [
                          for (var k = 0; k < 5; k++)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: SizedBox(width: 40, height: 40, child: VeMatO(chuDe: cd, chiSo: k)),
                            ),
                        ]),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

class ManKyLuc extends StatefulWidget {
  const ManKyLuc({super.key});

  @override
  State<ManKyLuc> createState() => _ManKyLucState();
}

class _ManKyLucState extends State<ManKyLuc> {
  @override
  Widget build(BuildContext context) {
    final dv = DichVuGame.cua(context);
    final kl = dv.kyLuc;
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kỷ lục'),
        actions: [
          IconButton(
            tooltip: 'Cài đặt',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () async {
              await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ManCaiDat(khiXoaTienDo: kl.xoaHet)));
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: dsCapDo.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final c = dsCapDo[i];
          final top = kl.top(i);
          return Card(
            child: ExpansionTile(
              shape: const Border(),
              title: Text('Cấp ${i + 1} · ${c.ten}', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              subtitle: top.isEmpty ? const Text('Chưa chơi') : Text('Tốt nhất ${top.first.diem} điểm · ${dinhDangGiay(top.first.giay)}'),
              trailing: HangSao(sao: kl.sao(i), co: 20),
              children: [
                for (final (k, r) in top.indexed)
                  ListTile(
                    dense: true,
                    leading: CircleAvatar(radius: 14, child: Text('${k + 1}')),
                    title: Text('${r.diem} điểm · ${dinhDangGiay(r.giay)} · chuỗi ${r.luot}'),
                    subtitle: Text('${r.ngay.day.toString().padLeft(2, '0')}/${r.ngay.month.toString().padLeft(2, '0')}/${r.ngay.year}'),
                    trailing: HangSao(sao: r.sao, co: 16),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
