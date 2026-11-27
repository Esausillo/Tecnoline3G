import 'package:flutter/material.dart';
import '../core/tema.dart';
import '../data/app_state.dart';
import '../models/rol.dart';
import 'citas_screen.dart';
import 'cotizaciones_screen.dart';
import 'cotizador_screen.dart';
import 'diagnosticos_screen.dart';
import 'equipos_screen.dart';
import 'inicio_screen.dart';
import 'notificaciones_screen.dart';
import 'perfil_screen.dart';
import 'reparaciones_screen.dart';
import 'servicios_screen.dart';
import 'tecnicos_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _i = 0;

  // Navegación mínima según el rol.
  late final List<(String, Widget)> _tabs = switch (app.rol) {
    Rol.admin => const [
        ('Dashboard', InicioScreen()),
        ('Reparaciones', ReparacionesScreen()),
        ('Cotizaciones', CotizacionesScreen()),
        ('Servicios', ServiciosScreen()),
        ('Técnicos', TecnicosScreen()),
        ('Citas', CitasScreen()),
        ('Perfil', PerfilScreen()),
      ],
    Rol.tecnico => const [
        ('Dashboard', InicioScreen()),
        ('Reparaciones', ReparacionesScreen()),
        ('Diagnósticos', DiagnosticosScreen()),
        ('Citas', CitasScreen()),
        ('Perfil', PerfilScreen()),
      ],
    Rol.cliente => const [
        ('Inicio', InicioScreen()),
        ('Cotizador', CotizadorScreen()),
        ('Mis equipos', EquiposScreen()),
        ('Citas', CitasScreen()),
        ('Reparaciones', ReparacionesScreen()),
        ('Notificaciones', NotificacionesScreen()),
        ('Perfil', PerfilScreen()),
      ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _i, children: [for (final t in _tabs) t.$2]),
      bottomNavigationBar: Container(
        color: C.tarjeta,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (var i = 0; i < _tabs.length; i++)
                  InkWell(
                    onTap: () => setState(() => _i = i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                      child: Text(_tabs[i].$1,
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: _i == i ? C.navSel : C.tenue)),
                    ),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}