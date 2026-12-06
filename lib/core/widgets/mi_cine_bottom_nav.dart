
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MiCineBottomNav extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MiCineBottomNav({
    super.key,
    required this.navigationShell,
  });

  static const Color rojoPrincipal = Color(0xFFB3262D);
  static const Color rosaClaro = Color(0xFFFFB3B5);

  void _cambiarPantalla(int indice) {
    navigationShell.goBranch(
      indice,
      initialLocation:
          indice == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final esOscuro =
        Theme.of(context).brightness == Brightness.dark;

    final colorSeleccionado =
        esOscuro ? rosaClaro : rojoPrincipal;

    final colorNoSeleccionado =
        esOscuro
            ? const Color(0xFFBDBDBD)
            : const Color(0xFF666666);

    final colorBarra =
        esOscuro
            ? const Color(0xFF202020)
            : Colors.white;

    final colorIndicador =
        esOscuro
            ? const Color(0xFF492329)
            : const Color(0xFFF8E5E6);

    return Scaffold(
      backgroundColor:
          Theme.of(context).scaffoldBackgroundColor,

      body: navigationShell,

      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle:
              WidgetStateProperty.resolveWith<TextStyle>(
            (states) {
              final seleccionado =
                  states.contains(WidgetState.selected);

              return TextStyle(
                color: seleccionado
                    ? colorSeleccionado
                    : colorNoSeleccionado,
                fontSize: 12,
                fontWeight: seleccionado
                    ? FontWeight.w600
                    : FontWeight.normal,
              );
            },
          ),
        ),

        child: NavigationBar(
          backgroundColor: colorBarra,
          indicatorColor: colorIndicador,

          elevation: 0,
          surfaceTintColor: Colors.transparent,

          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _cambiarPantalla,

          labelBehavior:
              NavigationDestinationLabelBehavior.alwaysShow,

          destinations: [
            NavigationDestination(
              icon: Icon(
                Icons.home_outlined,
                color: colorNoSeleccionado,
              ),
              selectedIcon: Icon(
                Icons.home,
                color: colorSeleccionado,
              ),
              label: 'Inicio',
            ),

            NavigationDestination(
              icon: Icon(
                Icons.add_circle_outline,
                color: colorNoSeleccionado,
              ),
              selectedIcon: Icon(
                Icons.add_circle,
                color: colorSeleccionado,
              ),
              label: 'Agregar',
            ),

            NavigationDestination(
              icon: Icon(
                Icons.history_outlined,
                color: colorNoSeleccionado,
              ),
              selectedIcon: Icon(
                Icons.history,
                color: colorSeleccionado,
              ),
              label: 'Historial',
            ),

            NavigationDestination(
              icon: Icon(
                Icons.settings_outlined,
                color: colorNoSeleccionado,
              ),
              selectedIcon: Icon(
                Icons.settings,
                color: colorSeleccionado,
              ),
              label: 'Ajustes',
            ),
          ],
        ),
      ),
    );
  }
}
