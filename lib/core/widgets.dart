import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../models/cliente.dart';
import '../models/etapa.dart';
import '../models/reparacion.dart';
import 'fechas.dart';
import 'tema.dart';

export 'fechas.dart';

// ---------- Helpers ----------
String money(double v) {
  final neg = v < 0;
  final s = v.abs().round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return '${neg ? '-' : ''}\$$b';
}

void aviso(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

// ---------- Logo ----------
class Logo extends StatelessWidget {
  final double tam;
  const Logo({super.key, this.tam = 120});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(tam * 0.18),
      child: Container(
        width: tam,
        height: tam,
        color: Colors.black,
        child: Image.asset(
          'assets/logo.png',
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) =>
              Icon(Icons.shield_outlined, color: C.primario, size: tam * 0.5),
        ),
      ),
    );
  }
}

// ---------- Estructura de pantalla ----------
class Pantalla extends StatelessWidget {
  final String? sup, titulo, sub;
  final Widget? cabecera, abajo;
  final List<Widget> hijos;
  const Pantalla({
    super.key,
    this.sup,
    this.titulo,
    this.sub,
    this.cabecera,
    this.abajo,
    this.hijos = const [],
  });

  @override
  Widget build(BuildContext context) {
    final volver = Navigator.of(context).canPop();
    return Scaffold(
      backgroundColor: C.fondo,
      appBar: volver
          ? AppBar(
              backgroundColor: C.fondo,
              elevation: 0,
              scrolledUnderElevation: 0,
              toolbarHeight: 44)
          : null,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              children: [
                ?cabecera,
                if (sup != null)
                  Text(sup!, style: const TextStyle(color: C.tenue, fontSize: 14)),
                if (titulo != null)
                  Text(titulo!,
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(sub!, style: const TextStyle(color: C.tenue)),
                  ),
                if (sup != null || titulo != null) const SizedBox(height: 18),
                ...hijos,
              ],
            ),
          ),
          if (abajo != null)
            Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), child: abajo),
        ]),
      ),
    );
  }
}

// ---------- Componentes ----------
class Tarjeta extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Gradient? gradiente;
  const Tarjeta({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.gradiente,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: gradiente == null ? C.tarjeta : null,
            gradient: gradiente,
            borderRadius: BorderRadius.circular(18),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: SizedBox(
                width: double.infinity,
                child: Padding(padding: padding, child: child)),
          ),
        ),
      ),
    );
  }
}

class Boton extends StatelessWidget {
  final String texto;
  final VoidCallback onTap;
  final bool secundario, peligro;
  const Boton(this.texto, this.onTap,
      {super.key, this.secundario = false, this.peligro = false});

  @override
  Widget build(BuildContext context) {
    final forma = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    const estilo = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: peligro
            ? OutlinedButton(
                style: OutlinedButton.styleFrom(
                    shape: forma,
                    backgroundColor: C.tarjeta,
                    foregroundColor: C.rojo,
                    side: const BorderSide(color: C.rojo)),
                onPressed: onTap,
                child: Text(texto, style: estilo))
            : secundario
                ? OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        shape: forma,
                        backgroundColor: C.tarjeta,
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: C.borde)),
                    onPressed: onTap,
                    child: Text(texto, style: estilo))
                : FilledButton(
                    style: FilledButton.styleFrom(
                        shape: forma,
                        backgroundColor: C.primario,
                        foregroundColor: Colors.white),
                    onPressed: onTap,
                    child: Text(texto, style: estilo)),
      ),
    );
  }
}

class Campo extends StatelessWidget {
  final String etiqueta;
  final TextEditingController c;
  final String? hint, error;
  final bool obscure;
  final int lineas;
  final TextInputType? tipo;
  final ValueChanged<String>? onChanged;
  const Campo(this.etiqueta, this.c,
      {super.key,
      this.hint,
      this.error,
      this.obscure = false,
      this.lineas = 1,
      this.tipo,
      this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(etiqueta, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
            controller: c,
            obscureText: obscure,
            maxLines: obscure ? 1 : lineas,
            keyboardType: tipo,
            onChanged: onChanged,
            decoration: InputDecoration(hintText: hint, errorText: error)),
      ]),
    );
  }
}

class Desplegable<T> extends StatelessWidget {
  final String etiqueta;
  final T? valor;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? error, hint;
  const Desplegable(this.etiqueta, this.valor, this.items, this.onChanged,
      {super.key, this.error, this.hint});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(etiqueta, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 8),
        InputDecorator(
          decoration: InputDecoration(
              errorText: error,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: valor,
              isExpanded: true,
              dropdownColor: C.tarjeta,
              hint: Text(hint ?? 'Elegir',
                  style: const TextStyle(color: Color(0xFF6E6788))),
              items: items,
              onChanged: onChanged,
            ),
          ),
        ),
      ]),
    );
  }
}

class CampoFecha extends StatelessWidget {
  final String etiqueta;
  final DateTime? valor;
  final ValueChanged<DateTime> onChanged;
  final DateTime primera, ultima;
  final bool Function(DateTime)? permitido;
  final String? error;
  const CampoFecha(this.etiqueta, this.valor, this.onChanged,
      {super.key,
      required this.primera,
      required this.ultima,
      this.permitido,
      this.error});

  Future<void> _elegir(BuildContext context) async {
    var ini = valor ?? primera;
    if (ini.isBefore(primera)) ini = primera;
    while (permitido != null && !permitido!(ini) && ini.isBefore(ultima)) {
      ini = ini.add(const Duration(days: 1));
    }
    final d = await showDatePicker(
      context: context,
      initialDate: ini,
      firstDate: primera,
      lastDate: ultima,
      selectableDayPredicate: permitido,
    );
    if (d != null) onChanged(d);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(etiqueta, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 8),
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _elegir(context),
          child: InputDecorator(
            decoration: InputDecoration(
                errorText: error,
                suffixIcon: const Icon(Icons.calendar_today, size: 18, color: C.tenue)),
            child: Text(valor == null ? 'Elegir fecha' : fecha(valor!),
                style: TextStyle(
                    color: valor == null ? const Color(0xFF6E6788) : Colors.white)),
          ),
        ),
      ]),
    );
  }
}

class Buscador extends StatelessWidget {
  final String hint;
  final ValueChanged<String> onChanged;
  const Buscador(this.hint, this.onChanged, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextField(onChanged: onChanged, decoration: InputDecoration(hintText: hint)),
      );
}

class Pildora extends StatelessWidget {
  final String texto;
  final bool activa;
  final VoidCallback onTap;
  const Pildora(this.texto, this.activa, this.onTap, {super.key});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: activa ? C.primario : C.tarjeta,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Text(texto,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        ),
      );
}

(Color, Color) _colores(String k) => switch (k) {
      'En reparación' || 'Reparando' || 'Media' || 'aviso' =>
        (const Color(0xFFFFF1C2), const Color(0xFF7A4A00)),
      'Listo' ||
      'Entregado' ||
      'Disponible' ||
      'Baja' ||
      'ok' ||
      'Activo' ||
      'Completada' ||
      'Atendida' =>
        (const Color(0xFFD9F7E3), const Color(0xFF14532D)),
      'Diagnóstico' => (const Color(0xFFEDE7FF), const Color(0xFF4C1D95)),
      'Bajo' || 'Alta' || 'alerta' || 'Cancelada' || 'Inactivo' =>
        (const Color(0xFFFFE0E0), const Color(0xFF7F1D1D)),
      'Recibido' => (const Color(0xFFE5E7EB), const Color(0xFF374151)),
      _ => (const Color(0xFFDCE9FF), const Color(0xFF1E3A8A)),
    };

class ChipEstado extends StatelessWidget {
  final String texto;
  final String? clave;
  const ChipEstado(this.texto, {super.key, this.clave});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colores(clave ?? texto);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(texto,
          style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 13)),
    );
  }
}

class FilaReparacion extends StatelessWidget {
  final Reparacion r;
  final bool largo, mostrarCliente;
  final VoidCallback? onTap, onQuitar;
  const FilaReparacion(this.r,
      {super.key,
      this.largo = false,
      this.mostrarCliente = true,
      this.onTap,
      this.onQuitar});

  @override
  Widget build(BuildContext context) {
    return Tarjeta(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.titulo,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 2),
            Text(mostrarCliente ? '${r.folio} · ${r.cliente.nombre}' : r.folio,
                style: const TextStyle(color: C.tenue, fontSize: 14)),
          ]),
        ),
        ChipEstado(r.etiqueta(largo: largo)),
        if (onQuitar != null)
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Desactivar orden',
            icon: const Icon(Icons.delete_outline, color: C.rojo),
            onPressed: onQuitar,
          ),
      ]),
    );
  }
}

class CajaPunteada extends StatelessWidget {
  final Widget child;
  final double alto;
  final VoidCallback? onTap;
  const CajaPunteada({super.key, required this.child, this.alto = 56, this.onTap});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: alto,
            width: double.infinity,
            decoration: BoxDecoration(
                color: C.tarjeta, borderRadius: BorderRadius.circular(16)),
            child: CustomPaint(foregroundPainter: _Punteado(), child: child),
          ),
        ),
      );
}

class _Punteado extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = const Color(0x809A93B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(16)));
    for (final m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 6), p);
        d += 11;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Estado vacío para listas sin datos.
class Vacio extends StatelessWidget {
  final String texto;
  final IconData icono;
  const Vacio(this.texto, {super.key, this.icono = Icons.inbox_outlined});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(children: [
          Icon(icono, size: 56, color: C.tenue),
          const SizedBox(height: 12),
          Text(texto,
              textAlign: TextAlign.center,
              style: const TextStyle(color: C.tenue, fontSize: 16)),
        ]),
      );
}

/// Línea de tiempo del historial de estados (solo lectura).
class LineaTiempo extends StatelessWidget {
  final Reparacion r;
  const LineaTiempo(this.r, {super.key});

  @override
  Widget build(BuildContext context) {
    final h = r.historial;
    return Column(children: [
      for (var i = 0; i < h.length; i++)
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Column(children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: (i == h.length - 1 && h[i].etapa != Etapa.entregado)
                    ? const Color(0xFFF59E0B)
                    : const Color(0xFF16A34A),
                child: Icon(
                    (i == h.length - 1 && h[i].etapa != Etapa.entregado)
                        ? Icons.more_horiz
                        : Icons.check,
                    size: 14,
                    color: Colors.white),
              ),
              if (i < h.length - 1) Expanded(child: Container(width: 2, color: C.borde)),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(h[i].etapa.nombre,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  Text('${fecha(h[i].fechaHora)} · ${horaTxt(h[i].fechaHora)}',
                      style: const TextStyle(color: C.tenue, fontSize: 12)),
                  if (h[i].comentario.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(h[i].comentario,
                          style: const TextStyle(color: C.tenue, fontSize: 13)),
                    ),
                ]),
              ),
            ),
          ]),
        ),
    ]);
  }
}

// ---------- Diálogos ----------
Future<List<String>?> dialogoCampos(
    BuildContext context, String titulo, List<String> etiquetas,
    {bool obscure = false}) {
  final ctrls = etiquetas.map((_) => TextEditingController()).toList();
  return showDialog<List<String>>(
    context: context,
    builder: (d) => AlertDialog(
      backgroundColor: C.tarjeta,
      title: Text(titulo),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < etiquetas.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextField(
                  controller: ctrls[i],
                  obscureText: obscure,
                  decoration: InputDecoration(hintText: etiquetas[i])),
            ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () => Navigator.pop(d, ctrls.map((e) => e.text.trim()).toList()),
          child: const Text('Aceptar'),
        ),
      ],
    ),
  );
}

Future<bool> confirmar(BuildContext context, String titulo, String mensaje,
    {String boton = 'Eliminar', String volver = 'Cancelar'}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (d) => AlertDialog(
      backgroundColor: C.tarjeta,
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d, false), child: Text(volver)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
          onPressed: () => Navigator.pop(d, true),
          child: Text(boton),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Las órdenes tienen historial, así que se desactivan (no se borran).
Future<bool> borrarOrden(BuildContext context, Reparacion r) async {
  final ok = await confirmar(context, 'Desactivar orden',
      'La orden ${r.folio} dejará de mostrarse en las listas. Su historial se conserva y no se elimina.',
      boton: 'Desactivar');
  if (!ok) return false;
  app.desactivarReparacion(r);
  if (context.mounted) aviso(context, 'Orden ${r.folio} desactivada');
  return true;
}

/// Si el cliente tiene historial se desactiva; si no, se elimina.
Future<bool> borrarCliente(BuildContext context, Cliente c) async {
  final tiene = app.tieneHistorial(c);
  final ok = await confirmar(
      context,
      tiene ? 'Desactivar cliente' : 'Eliminar cliente',
      tiene
          ? '${c.nombre} tiene historial, así que se desactivará (no se borra) y ya no podrá iniciar sesión.'
          : 'Se eliminará a ${c.nombre}. No se puede deshacer.',
      boton: tiene ? 'Desactivar' : 'Eliminar');
  if (!ok) return false;
  final borrado = app.retirarCliente(c);
  if (context.mounted) aviso(context, borrado ? 'Cliente eliminado' : 'Cliente desactivado');
  return true;
}