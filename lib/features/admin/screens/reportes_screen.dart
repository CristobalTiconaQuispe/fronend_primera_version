import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/screen_size.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../data/repositories/ticket_repository.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../services/reporte_pdf_service.dart';

class ReportesScreen extends ConsumerStatefulWidget {
  const ReportesScreen({super.key});

  @override
  ConsumerState<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends ConsumerState<ReportesScreen> {
  final _reporteService = ReportePdfService();
  List<UserModel> _tecnicos = [];
  UserModel? _tecnicoSeleccionado;
  DateTime _fechaInicio = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _fechaFin = DateTime.now();
  bool _cargandoTecnicos = true;
  bool _generando = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_cargarTecnicos);
  }

  Future<void> _cargarTecnicos() async {
    try {
      final tecnicos = await ref.read(userRepositoryProvider).getUsuarios(rolId: 2);
      if (mounted) {
        setState(() {
          _tecnicos = tecnicos;
          _cargandoTecnicos = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _cargandoTecnicos = false);
    }
  }

  Future<void> _seleccionarFechaInicio() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaInicio,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _fechaInicio = picked);
  }

  Future<void> _seleccionarFechaFin() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaFin,
      firstDate: _fechaInicio,
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _fechaFin = picked);
  }

  Future<void> _generarReporte() async {
    if (_tecnicoSeleccionado == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Selecciona un técnico'),
            backgroundColor: AppColors.urgenteLight,
          ),
        );
      }
      return;
    }

    setState(() => _generando = true);
    try {
      final fondo =
          await rootBundle.load('assets/images/fondo_hoja_papel.png');
      final ticketRepo = ref.read(ticketRepositoryProvider);
      final tickets = await ticketRepo.getTickets(
        tecnicoId: _tecnicoSeleccionado!.id,
        fechaInicio: DateFormat('yyyy-MM-dd').format(_fechaInicio),
        fechaFin: DateFormat('yyyy-MM-dd').format(_fechaFin.add(const Duration(days: 1))),
      );

      final pdfBytes = await _reporteService.generarReporteTecnico(
        tickets: tickets,
        tecnicoNombre: _tecnicoSeleccionado!.nombres,
        especialidad: _tecnicoSeleccionado!.especialidadNombre,
        fechaInicio: _fechaInicio,
        fechaFin: _fechaFin,
        fondoBytes: fondo.buffer.asUint8List(),
      );

      if (mounted) {
        context.push('/admin/reportes/preview', extra: pdfBytes);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al generar reporte: $e'),
            backgroundColor: AppColors.urgenteLight,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _generando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSmall = ScreenSize.isSmall(context);
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: CustomAppBar(title: 'Reportes'),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.all(ScreenSize.horizontalPadding(context)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Generar Reporte', style: AppTextStyles.titleBold(context)),
                SizedBox(height: isSmall ? 4 : 6),
                Text(
                  'Selecciona técnico y rango de fechas',
                  style: AppTextStyles.bodyRegular(
                    context,
                    color: AppColors.textSecondary(context),
                  ),
                ),
                SizedBox(height: isSmall ? 20 : 28),
                Text('Técnico', style: AppTextStyles.subtitleSemiBold(context)),
                const SizedBox(height: 8),
                DropdownButtonFormField<UserModel>(
                  initialValue: _tecnicoSeleccionado,
                  isExpanded: true,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    hintText: _cargandoTecnicos ? 'Cargando...' : 'Seleccionar técnico',
                  ),
                  items: _tecnicos.map((t) => DropdownMenuItem(
                    value: t,
                    child: Text('${t.nombres} - ${t.especialidadNombre}'),
                  )).toList(),
                  onChanged: (t) {
                    if (t != null) setState(() => _tecnicoSeleccionado = t);
                  },
                ),
                SizedBox(height: isSmall ? 16 : 20),
                Text('Rango de fechas', style: AppTextStyles.subtitleSemiBold(context)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _FechaField(
                        label: 'Desde',
                        formato: dateFormat.format(_fechaInicio),
                        onTap: _seleccionarFechaInicio,
                      ),
                    ),
                    SizedBox(width: isSmall ? 8 : 12),
                    Expanded(
                      child: _FechaField(
                        label: 'Hasta',
                        formato: dateFormat.format(_fechaFin),
                        onTap: _seleccionarFechaFin,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isSmall ? 24 : 32),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _generando ? null : _generarReporte,
                    icon: _generando
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.description),
                    label: Text(_generando ? 'Generando...' : 'Generar Reporte PDF'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryLight,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FechaField extends StatelessWidget {
  final String label;
  final String formato;
  final VoidCallback onTap;

  const _FechaField({
    required this.label,
    required this.formato,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.caption(
                context,
                color: AppColors.textSecondary(context),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(formato, style: AppTextStyles.bodyRegular(context)),
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: AppColors.primaryLight,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
